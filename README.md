<div align="center">

# Akashic Records

**An offline-first, true-AMOLED web novel client built for continuous reading.**

[![Flutter](https://img.shields.io/badge/Flutter-3.24+-02569B?style=flat-square&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5+-0175C2?style=flat-square&logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android&logoColor=white)](../../releases)
[![Release](https://img.shields.io/badge/Release-APK-brightgreen?style=flat-square)](../../releases/latest)
[![License](https://img.shields.io/badge/License-Non--Commercial-red?style=flat-square)](LICENSE)

[Download APK](../../releases/latest) · [Capabilities](#capabilities) · [Preview](#preview) · [Quickstart](#quickstart) · [Building from Source](#building-from-source)

</div>

---

**Akashic Records** is a lightweight, high-refresh-rate novel reader for Android. It is designed around a pure `#000000` AMOLED canvas, seamless infinite chapter scrolling, and encrypted local storage—connecting directly to your own self-hosted content gateway rather than ad-laden aggregator webviews.

---

## Preview

<div align="center">
  <table>
    <tr>
      <td align="center"><b>Bookshelf & History</b></td>
      <td align="center"><b>Infinite Reader</b></td>
      <td align="center"><b>Chapter Index</b></
    </tr>
    <tr>
      <td><img src="docs/screenshots/01_library.png" width="200" alt="Bookshelf Screen"/></td>
      <td><img src="docs/screenshots/02_reader_hud.png" width="200" alt="Reader Screen"/></td>
      <td><img src="docs/screenshots/03_toc_sheet.png" width="200" alt="Chapter Index"/></td>
    </tr>
  </table>
</div>

---

## Capabilities

* **Seamless Infinite Scroll.** Chapters prefetch and append automatically as you read, providing a continuous vertical stream across hundreds of chapters without manual page breaks or loading screens.
* **True AMOLED Pitch-Black (`#000000`).** Built natively for OLED displays to reduce eye strain in dark environments and minimize display power draw during long sessions.
* **Hardware Volume Navigation.** Scroll or jump across text using physical Volume Up and Volume Down buttons. Intercepts key events at the hardware level—functioning reliably even when device media volume is at `0%` (muted) while suppressing the system volume overlay.
* **Strict Offline Mode.** Downloaded novels open and render strictly from local storage with zero outbound network requests.
* **Ongoing Reading Shelf.** Tracks your exact scroll offset and active chapter across up to 10 recently read titles for instant one-tap resumption.
* **Background Isolate Pipeline.** Chapter decompression and authenticated decryption execute off the main thread inside dedicated Dart isolates, keeping scrolling locked at 120Hz.
* **Bring-Your-Own-Server (BYOS).** Ships with zero hardcoded endpoints, trackers, or telemetry. Point the client to your private gateway URL on first launch and switch endpoints anytime.

---

## Quickstart

1. **Install the Client**
   Download the latest Akashic Records APK from the [Releases](../../releases/latest) page and install it on your Android device.

2. **Connect Your Gateway**
   Launch **Akashic Records**. In the initial **Server Configuration** prompt, enter your self-hosted gateway URL (e.g., `https://your-service.onrender.com`).

3. **Verify & Read**
   Select **Test** to validate connectivity against the gateway health check, then select **Save & Apply**.

---

## Quick Reference

| Area | Details |
| :--- | :--- |
| **Reading Mode** | Continuous vertical infinite scroll with automatic next-chapter stitching |
| **Typography Controls** | Adjustable font size, line height, paragraph spacing, and horizontal margins |
| **Chapter Navigation** | Quick-jump Table of Contents bottom sheet synced to the active chapter index |
| **Offline Storage** | Drift (SQLite v3) binary storage with background isolate decompression |
| **Hardware Controls** | Native Android `KeyEvent` interception for Volume Up / Down navigation |
| **Server Management** | Runtime configurable via Bookshelf top bar with automated `/health` verification |

---

## Building from Source

### Prerequisites
* Flutter SDK `>= 3.24.0` (Dart `>= 3.5.0`)
* Android SDK Platform-Tools (API 34+)

### Setup & Compile

```bash
# Clone the repository
git clone https://github.com/Mysterious-Wizard/Akashic-Records.git
cd Akashic-Records

# Copy local configuration templates
cp android/key.properties.example android/key.properties
# Fill in your private keystore settings before building.

# Fetch dependencies and generate database bindings
flutter pub get
dart run build_runner build --delete-conflicting-outputs

# Compile release APK
flutter build apk --release
```

Online reading requires an HTTPS backend configured with your APK signing certificate SHA-256 fingerprint and a phone with Google-trusted hardware key attestation and locked verified boot. The backend stores an installation identifier for access control. No shared key is required in the app.

The signed binary is output to `build/app/outputs/flutter-apk/app-release.apk`.

### Verification

```bash
flutter analyze
flutter test
```

---

## License

Copyright © 2026 Manav Kohli. Distributed under a **Non-Commercial License**.

Personal, educational, and non-commercial use is permitted. Commercial redistribution, monetization, or resale of this software or derivative works is strictly prohibited. See [LICENSE](LICENSE) for full terms.