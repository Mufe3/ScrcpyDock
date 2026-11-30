<div align="center">

  <img src="assets/icon.png" alt="Logo ScrcpyDock" width="96" />

  # ScrcpyDock

  **Panel Kontrol Desktop Ringan & Studio Auto-Docking untuk Scrcpy & Android ADB**

  [![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20macOS%20%7C%20Linux-0078D6?style=for-the-badge&logo=windows&logoColor=white)](https://github.com/Mufe3/ScrcpyDock/releases)
  [![Framework](https://img.shields.io/badge/Flutter-3.x%20Desktop-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Engine](https://img.shields.io/badge/Powered%20By-Scrcpy%203.1+-2ECC71?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Genymobile/scrcpy)
  [![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)

  <br />

  [English](README.md) • [Bahasa Indonesia](README_ID.md) • [Unduh Rilis](https://github.com/Mufe3/ScrcpyDock/releases) • [Laporkan Masalah](https://github.com/Mufe3/ScrcpyDock/issues)

  <br />

  <img src="docs/preview.jpg" alt="Tampilan Antarmuka ScrcpyDock" width="760" />

</div>

---

## ⚡ Mengenal ScrcpyDock

**ScrcpyDock** adalah aplikasi pengendali grafis (GUI) desktop modern untuk [Genymobile/scrcpy](https://github.com/Genymobile/scrcpy). Dibangun secara native menggunakan **Flutter Desktop**, ScrcpyDock terbuka instan, sangat ringkas (paket portabel Windows ~20 MB dengan penggunaan RAM ~70–90 MB), dan secara otomatis menempel rapi (*auto-docking*) di samping jendela layar Android kamu.

Kamu bisa mengatur kualitas tampilan, audio, mikrofon PC, mode webcam HD, kontrol hardware OTG, mirroring multi-perangkat, koneksi Wi-Fi nirkabel, hingga perekam makro otomatis langsung dari satu panel bersih tanpa mengetik satu pun perintah terminal.

---

## ✨ Fitur Unggulan

### 🎯 1. Sistem Auto-Docking Fleksibel & Kontrol Jendela
- **Auto-Docking Magnetik**: Jendela layar HP otomatis sejajar rapi di sebelah panel kontrol.
- **Lepas / Tempel Dock (1-Klik `🔗`)**: Lepas dock kapan saja untuk menggeser layar HP secara bebas (termasuk ke monitor kedua), lalu tempel kembali dengan satu klik.
- **Auto-Detach Fullscreen & Maximize**: Saat menekan **`Alt + F`** atau maximize layar HP, dock otomatis berhenti menarik posisi jendela dan menyingkir dari atas layar; saat keluar fullscreen, layar HP otomatis menempel kembali.
- **Kontrol Ukuran Proporsional (`Perkecil` / `Pas Panel` / `Perbesar`)**: Ubah tinggi & lebar layar bersamaan sesuai rasio asli tiap perangkat — HP dan tablet menjaga bentuk proporsionalnya masing-masing secara independen.
- **Mode Lipat Mini-Dock (48px)**: Lipat panel menjadi bilah vertikal ramping hanya dengan satu klik.

### 🎛️ 2. Pengendali Ponsel Lengkap & Mode Operasi 1-Klik
- **Navigasi & Aksi Cepat**: Kembali (Back), Beranda (Home), App Switcher, Kunci Layar, Volume Naik/Turun, Mute, Panel Notifikasi, Menu Power, Install APK, Kirim File, Sinkronisasi Clipboard, Screenshot, dan Rekam Layar MP4 langsung ke PC.
- **Kontrol Layar & Rotasi**: Matikan layar fisik HP saat mirroring tetap aktif di PC (hemat baterai & suhu HP tetap dingin), serta ganti cepat antara **Auto-Rotate**, **Tegak (0°)**, dan **Mendatar (90°)**.
- **4 Mode Operasi Instan**:
  - **Layar (Screen)**: Mirroring standar berlatensi sangat rendah.
  - **Webcam**: Ubah kamera depan/belakang HP Android menjadi webcam PC berkualitas tajam.
  - **Mic**: Teruskan audio sistem Android ke PC atau gunakan mikrofon PC sebagai mic HP lengkap dengan visualizer gelombang suara.
  - **OTG**: Kontrol mouse & keyboard hardware HID dengan mode **Mouse Bebas** dan **Mouse Kunci (Game FPS)**.

### 📐 3. Kualitas Tampilan & Preset Cepat 1-Klik
- **Preset Cepat (1-Klik)**: Pilih instan antara **Gaming** (`1080p • 120fps • 24Mbps • H.265`), **Seimbang** (`1080p • 60fps • 16Mbps • H.264`), dan **Hemat Wi-Fi** (`720p • 30fps • 4Mbps • H.265`).
- **Pengaturan Detail**: Resolusi (`Original`, `1080p`, `720p`, `480p`), Framerate (`30 / 60 / 90 / 120 FPS`), Bitrate (`4 / 8 / 16 / 24 Mbps`), dan Codec Video (`H.264` / `H.265 HEVC`).
- **Opsi Perilaku Otomatis**: Matikan layar HP, Always on top, Audio ke PC, Stay awake, Tampilkan sentuhan, Matikan daya saat tutup, Rekam layar otomatis, dan Kunci rasio layar.

### 🤖 4. Studio Otomatisasi Makro & Multi-Device Runner
- Rekam sentuhan, usapan (*swipe*), klik, dan jeda waktu langsung dari layar HP.
- Edit urutan langkah, atur kecepatan putar dan jumlah pengulangan (*loop*), serta simpan/muat file makro JSON.
- **Multi-Device Runner**: Jalankan makro secara bersamaan di banyak perangkat Android sekaligus.

### 📡 5. Pusat ADB Nirkabel & Personalisasi
- **5 Metode Sambungan Wi-Fi**: Kode QR Pairing (Android 11+), Auto USB ke Wi-Fi 1-Klik, Pair Android 11+, Manual IP/Port, dan Pemindai Jaringan Lokal (mDNS & port `5555`).
- **Simpan Pengaturan Otomatis**: Otomatis mengingat kualitas tampilan, toggle perilaku, status dock, bahasa (**ID / EN**), dan posisi terakhir panel.
- **Tema Mengikuti Sistem**: Otomatis mengikuti tema Gelap/Terang sistem OS secara default, dengan tombol ganti tema manual 1-klik di header.

---

## 🚀 Panduan Memulai Cepat

### Windows (Sudah Termasuk Binari — Langsung Pakai)
ScrcpyDock versi Windows sudah dilengkapi binari resmi `scrcpy`, `adb`, SDL2, dan codec FFmpeg.

1. Unduh **`ScrcpyDock-v1.0.0-windows-setup-x64.exe`** (Installer) atau **`ScrcpyDock-v1.0.0-windows-portable-x64.zip`** (Portabel) dari halaman [Releases](https://github.com/Mufe3/ScrcpyDock/releases).
2. Aktifkan **USB Debugging** di perangkat Android kamu:
   - Buka `Pengaturan > Tentang Ponsel` lalu ketuk **Nomor Bentukan (Build Number)** sebanyak 7 kali.
   - Buka `Opsi Pengembang (Developer Options)` dan aktifkan **USB Debugging**.
3. Jalankan **`ScrcpyDock.exe`**, sambungkan perangkat lewat kabel USB (atau Wi-Fi), lalu klik **Mulai Mirroring**.

### macOS & Linux
1. Pasang `scrcpy` dan `adb` melalui package manager:
   - **macOS**: `brew install scrcpy android-platform-tools`
   - **Linux (Ubuntu/Debian)**: `sudo apt install scrcpy adb`
2. Unduh dan ekstrak paket macOS `.zip` atau Linux `.tar.gz` dari halaman [Releases](https://github.com/Mufe3/ScrcpyDock/releases), lalu jalankan **ScrcpyDock**.

---

## ⌨️ Tombol Pintas (*Hotkeys* pada Jendela Layar HP)

| Tombol | Aksi |
| :--- | :--- |
| **`Alt + F`** | Buka/Tutup Fullscreen *(otomatis lepas & tempel balik dock)* |
| **`Alt + W`** | Rapikan jendela & hapus area hitam di tepi |
| **`Alt + O`** | Matikan layar fisik HP *(mirroring di PC tetap berjalan)* |
| **`Shift + Alt + O`** | Nyalakan kembali layar fisik HP |
| **`Alt + P`** | Tombol Power (Kunci / Nyalakan layar) |
| **`Alt + B`** | Tombol Kembali (Back) |
| **`Alt + H`** | Tombol Beranda (Home) |
| **`Alt + S`** | Buka Recent Apps / App Switcher |
| **`Alt + N`** | Buka Panel Notifikasi |
| **`Alt + V`** | Tempel teks Clipboard PC ke input HP |

---

## 🛠️ Build dari Source Code

### Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Flutter 3.x dengan Dart SDK 3.13+)
- **Windows**: Visual Studio 2022 dengan workload **Desktop development with C++**.
- **Linux**: `clang`, `cmake`, `ninja-build`, `pkg-config`, `libgtk-3-dev`.
- **macOS**: Xcode Command Line Tools.

### Langkah Build
```bash
# 1. Clone repositori
git clone https://github.com/Mufe3/ScrcpyDock.git
cd ScrcpyDock

# 2. Pasang dependensi
flutter pub get

# 3. Jalankan mode pengembangan
flutter run -d windows

# 4. Build paket Release mandiri
flutter build windows --release
```
File executable Windows akan dibuat di `build\windows\x64\runner\Release\`.

---

## 💖 Dukung Pengembang

Jika ScrcpyDock mempermudah aktivitas harian, pekerjaan, atau streaming kamu, dukung pengembangannya melalui:

<div align="center">

  [![Saweria](https://img.shields.io/badge/Saweria-Dukung%20Kreator-059669?style=for-the-badge&logo=google-pay&logoColor=white)](https://saweria.co/Mufe3)
  &nbsp;&nbsp;
  [![Ko-fi](https://img.shields.io/badge/Ko--fi-Buy%20Me%20A%20Coffee-FF5E5B?style=for-the-badge&logo=ko-fi&logoColor=white)](https://ko-fi.com/mufe3)
  &nbsp;&nbsp;
  [![PayPal](https://img.shields.io/badge/PayPal-Send%20Tip-00457C?style=for-the-badge&logo=paypal&logoColor=white)](https://www.paypal.me/Mykulo)

</div>

---

## 📜 Lisensi & Penghargaan

- **Scrcpy**: Didukung oleh mesin [Genymobile/scrcpy](https://github.com/Genymobile/scrcpy) karya Romain Vimont.
- **Framework**: Dibangun menggunakan [Flutter Desktop](https://flutter.dev).
- **Lisensi**: Dirilis di bawah lisensi resmi [MIT License](LICENSE).
