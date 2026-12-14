package com.webreader.web_reader_client

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.security.PrivateKey
import java.security.SecureRandom
import java.security.Signature
import java.security.spec.ECGenParameterSpec
import java.util.concurrent.Executors
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

class DeviceKeys(context: Context) {
    private val preferences = context.getSharedPreferences("offline_keys", Context.MODE_PRIVATE)
    private val store by lazy { KeyStore.getInstance("AndroidKeyStore").apply { load(null) } }
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()

    private fun encode(bytes: ByteArray) = Base64.encodeToString(bytes, Base64.NO_WRAP)

    fun attach(messenger: BinaryMessenger) {
        MethodChannel(messenger, "akashic.records/keys").setMethodCallHandler { call, result ->
            worker.execute {
                try {
                    val alias = "reader.sign." + call.argument<String>("origin")
                    val value: Any = when (call.method) {
                        "offlineKey" -> offlineKey()
                        "identity" -> {
                            if (call.argument<Boolean>("reenroll") == true) store.deleteEntry(alias)
                            if (!store.containsAlias(alias)) {
                                val challenge = Base64.decode(call.argument<String>("challenge")!!, Base64.DEFAULT)
                                val generator = KeyPairGenerator.getInstance("EC", "AndroidKeyStore")
                                generator.initialize(KeyGenParameterSpec.Builder(alias, KeyProperties.PURPOSE_SIGN)
                                    .setAlgorithmParameterSpec(ECGenParameterSpec("secp256r1"))
                                    .setDigests(KeyProperties.DIGEST_SHA256)
                                    .setAttestationChallenge(challenge)
                                    .build())
                                generator.generateKeyPair()
                            }
                            store.getCertificateChain(alias).map { encode(it.encoded) }
                        }
                        "sign" -> {
                            val signer = Signature.getInstance("SHA256withECDSA")
                            signer.initSign(store.getKey(alias, null) as PrivateKey)
                            signer.update(call.argument<String>("message")!!.toByteArray())
                            encode(signer.sign())
                        }
                        else -> error("Unknown operation")
                    }
                    main.post { result.success(value) }
                } catch (e: Exception) {
                    main.post { result.error("DEVICE_KEY", "Android Keystore operation failed", null) }
                }
            }
        }
    }

    // Only the wrapped, installation-specific data key is persisted outside Keystore.
    private fun offlineKey(): ByteArray {
        val alias = "reader.offline.v1"
        val wrapped = preferences.getString(alias, null)
        val cipher = Cipher.getInstance("AES/GCM/NoPadding")
        if (wrapped != null) {
            val bytes = Base64.decode(wrapped, Base64.DEFAULT)
            cipher.init(Cipher.DECRYPT_MODE, store.getKey(alias, null) as SecretKey,
                GCMParameterSpec(128, bytes.copyOfRange(0, 12)))
            return cipher.doFinal(bytes.copyOfRange(12, bytes.size))
        }
        val generator = KeyGenerator.getInstance("AES", "AndroidKeyStore")
        generator.init(KeyGenParameterSpec.Builder(alias,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT)
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256).build())
        cipher.init(Cipher.ENCRYPT_MODE, generator.generateKey())
        val key = ByteArray(32).also { SecureRandom().nextBytes(it) }
        val encoded = encode(cipher.iv + cipher.doFinal(key))
        check(preferences.edit().putString(alias, encoded).commit())
        return key
    }
}
