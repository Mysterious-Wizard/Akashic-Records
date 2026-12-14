package com.webreader.web_reader_client

import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val VOLUME_CHANNEL = "akashic.records/volume_buttons"
    private var methodChannel: MethodChannel? = null
    private var interceptVolumeKeys = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        DeviceKeys(applicationContext).attach(flutterEngine.dartExecutor.binaryMessenger)
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOLUME_CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "setVolumeInterception" -> {
                        interceptVolumeKeys = call.argument<Boolean>("enabled") ?: false
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (interceptVolumeKeys) {
            when (event.keyCode) {
                KeyEvent.KEYCODE_VOLUME_UP -> {
                    if (event.action == KeyEvent.ACTION_DOWN) {
                        methodChannel?.invokeMethod("onVolumeButton", "up")
                    }
                    return true
                }
                KeyEvent.KEYCODE_VOLUME_DOWN -> {
                    if (event.action == KeyEvent.ACTION_DOWN) {
                        methodChannel?.invokeMethod("onVolumeButton", "down")
                    }
                    return true
                }
            }
        }
        return super.dispatchKeyEvent(event)
    }
}
