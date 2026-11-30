<div align="center">

  <img src="assets/icon.png" alt="ScrcpyDock Logo" width="96" />

  # ScrcpyDock

  **Lightweight, Native Desktop Control Panel & Auto-Docking Studio for Scrcpy & Android ADB**

  [![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/Mufe3/ScrcpyDock/releases)
  [![Framework](https://img.shields.io/badge/Flutter-3.x%20Desktop-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Engine](https://img.shields.io/badge/Powered%20By-Scrcpy%203.1+-2ECC71?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Genymobile/scrcpy)
  [![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

  <br />

  [English](README.md) • [Bahasa Indonesia](README_ID.md) • [Download Releases](https://github.com/Mufe3/ScrcpyDock/releases) • [Report Bug](https://github.com/Mufe3/ScrcpyDock/issues)

  <br />

  <img src="docs/preview.jpg" alt="ScrcpyDock Interface Preview" width="760" />

</div>

---

## ⚡ About ScrcpyDock

**ScrcpyDock** is a native desktop graphical controller and companion studio for [Genymobile/scrcpy](https://github.com/Genymobile/scrcpy). Built with **Flutter Desktop**, ScrcpyDock launches instantaneously, stays lightweight in system memory (~70–90 MB RAM, ~20 MB portable bundle on Windows), and snaps neatly right next to your active Android mirror window.

Control screen quality, audio routing, PC microphone injection, HD webcam mode, hardware OTG input, multi-device mirroring, wireless ADB pairing, and touch macro automation — all from one compact, distraction-free dock without typing a single terminal command.

---

## ✨ Key Features

### 🎯 1. Flexible Magnetic Docking & Window Controls
- **Auto-Docking**: Automatically aligns your Android mirror window right next to the control panel.
- **1-Click Detach / Re-attach (`🔗`)**: Freely detach the mirror window to drag anywhere (including secondary monitors) and re-attach with a single click.
- **Smart Fullscreen & Maximize Auto-Detach**: Pressing **`Alt + F`** or maximizing the phone window automatically pauses docking and steps the panel aside; exiting fullscreen smoothly re-docks the window.
- **Proportional Screen Resize (`Smaller` / `Fit Panel` / `Larger`)**: Resize width and height together proportionally per device — phones and tablets keep their own true aspect ratios independently.
- **Foldable Mini-Dock (48px)**: Collapse the panel into a slim vertical toolstrip with one click.

### 🎛️ 2. Complete Device Controller & 1-Click Operation Modes
- **Quick Navigation & Actions**: Back, Home, App Switcher, Lock Screen, Volume Up/Down, Mute, Notification Shade, Power Menu, APK Installer, File Push, Clipboard Sync, Screenshot, and on-demand MP4 Screen Recording.
- **Screen Power & Orientation**: Turn off the physical phone screen while mirroring stays active, and switch between **Auto-Rotate**, **Portrait (0°)**, and **Landscape (90°)**.
- **4 Instant Operation Modes**:
  - **Screen**: Standard ultra-low-latency mirroring.
  - **Webcam**: Use your Android front/back camera as a sharp PC webcam.
  - **Mic**: Route Android audio to PC or inject your PC microphone with a live audio waveform visualizer.
  - **OTG**: Hardware HID keyboard & mouse control with **Free Mouse** and **FPS Game Mouse Lock** modes.

### 📐 3. Display Quality & 1-Click Presets
- **Quick Presets (1-Click)**: Instantly switch between **Gaming** (`1080p • 120fps • 24Mbps • H.265`), **Balanced** (`1080p • 60fps • 16Mbps • H.264`), and **Wi-Fi Lite** (`720p • 30fps • 4Mbps • H.265`).
- **Fine-Grained Controls**: Resolution (`Original`, `1080p`, `720p`, `480p`), Framerate (`30 / 60 / 90 / 120 FPS`), Bitrate (`4 / 8 / 16 / 24 Mbps`), and Video Codec (`H.264` / `H.265 HEVC`).
- **Automatic Behavior Toggles**: Turn screen off, Always on top, Audio to PC, Stay awake, Show touches, Power off on close, Auto Screen Recording, and Lock Aspect Ratio.

### 🤖 4. Built-in Macro Studio & Multi-Device Runner
- Record real touch, tap, swipe, and delay sequences directly from the mirrored phone screen.
- Edit steps, customize playback speed and loop counts, and save/load reusable JSON macro files.
- **Multi-Device Runner**: Assign and run macros across multiple connected Android devices simultaneously.

### 📡 5. Wireless ADB Hub & Personalization
- **5 Wireless Connection Modes**: QR Code Pairing (Android 11+), 1-Click Auto USB-to-Wi-Fi, Manual Pair Android 11+, Manual IP/Port, and Local Network Scanner (mDNS & port `5555`).
- **Auto-Saved Preferences**: Automatically remembers your quality settings, toggles, dock state, language (**EN / ID**), and last panel position.
- **System-Aware Theme**: Follows your OS Dark/Light theme by default, with a 1-click manual theme toggle in the header.

---

## 🚀 Quick Start

### Windows (Bundled — Ready to Run)
ScrcpyDock for Windows comes pre-bundled with official `scrcpy`, `adb`, SDL2, and FFmpeg libraries.

1. Download **`ScrcpyDock-v1.1.0-windows-setup-x64.exe`** (Installer) or **`ScrcpyDock-v1.1.0-windows-portable-x64.zip`** (Portable) from [Releases](https://github.com/Mufe3/ScrcpyDock/releases).
2. Enable **USB Debugging** on your Android device:
   - Open `Settings > About Phone` and tap **Build Number** 7 times.
   - Open `Developer Options` and enable **USB Debugging**.
3. Launch **`ScrcpyDock.exe`**, connect your device via USB (or pair via Wi-Fi), and click **Start Mirroring**.

### macOS & Linux
1. Install `scrcpy` and `adb` via your package manager:
   - **macOS**: `brew install scrcpy android-platform-tools`
   - **Linux (Ubuntu/Debian)**: `sudo apt install scrcpy adb`
2. Download and extract the macOS `.zip` or Linux `.tar.gz` package from [Releases](https://github.com/Mufe3/ScrcpyDock/releases) and launch **ScrcpyDock**.

---

## ⌨️ Keyboard Shortcuts (Active Mirror Window)

| Shortcut | Action |
| :--- | :--- |
| **`Alt + F`** | Toggle Fullscreen *(automatically detaches/re-attaches dock)* |
| **`Alt + W`** | Fit window & remove black borders |
| **`Alt + O`** | Turn physical phone screen off *(PC mirror stays active)* |
| **`Shift + Alt + O`** | Turn physical phone screen back on |
| **`Alt + P`** | Power button (Lock / Wake screen) |
| **`Alt + B`** | Back button |
| **`Alt + H`** | Home button |
| **`Alt + S`** | App Switcher / Recent Apps |
| **`Alt + N`** | Expand Notification Shade |
| **`Alt + V`** | Paste PC clipboard text to phone |

---

## 🛠️ Building from Source

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Flutter 3.x with Dart SDK 3.13+)
- **Windows**: Visual Studio 2022 with **Desktop development with C++** workload.
- **Linux**: `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`.
- **macOS**: Xcode Command Line Tools.

### Build Steps
```bash
# 1. Clone repository
git clone https://github.com/Mufe3/ScrcpyDock.git
cd ScrcpyDock

# 2. Install dependencies
flutter pub get

# 3. Run in development mode
flutter run -d windows

# 4. Build standalone Release bundle
flutter build windows --release
```
The compiled Windows executable will be generated in `build\windows\x64\runner\Release\`.

---

## 💖 Support the Developer

If ScrcpyDock helps your daily workflow, gaming, or streaming, consider supporting ongoing development:

<div align="center">

  [![Saweria](https://img.shields.io/badge/Saweria-Dukung%20Kreator-059669?style=for-the-badge&logo=google-pay&logoColor=white)](https://saweria.co/Mufe3)
  &nbsp;&nbsp;
  [![Ko-fi](https://img.shields.io/badge/Ko--fi-Buy%20Me%20A%20Coffee-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/mufe3)
  &nbsp;&nbsp;
  [![PayPal](https://img.shields.io/badge/PayPal-Send%20Tip-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://www.paypal.me/Mykulo)

</div>

---

## 📜 Credits & License

- **Scrcpy**: Powered by [Genymobile/scrcpy](https://github.com/Genymobile/scrcpy) by Romain Vimont.
- **Framework**: Built with [Flutter Desktop](https://flutter.dev).
- **License**: Released under the [MIT License](LICENSE).
