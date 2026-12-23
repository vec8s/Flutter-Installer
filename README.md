<div align="center">
  <img src="assets/images/flutter_installer_logo.png" width="130px" alt="Flutter Installer Logo" />
  <h1>Flutter Installer</h1>
  <p>A lightweight, cross-platform GUI installer for setting up a complete Flutter development environment on <strong>Windows</strong>, <strong>Linux</strong>, and <strong>macOS</strong>.</p>
</div>

---

## Features

- **Two Installation Modes:**
  - **Online Mode:** Automatically fetches and installs the latest **Flutter Stable** release along with essential development tools.
  - **Local Folder (Offline) Mode:** Browse and select a local folder containing pre-downloaded SDKs/installers (Flutter archive, JDK, Android CLI Tools, VS Code, Git) and install them silently without internet access.
- **Lightweight Dev Setup:**
  - Installs **Android SDK Command-Line Tools** (`platform-tools`, `platforms;android-35`, `build-tools;35.0.0`) with automatic license acceptance instead of requiring a heavy full IDE download.
  - Installs **Java JDK (LTS)**, **VS Code**, and **Git** automatically.
  - Optional full **Android Studio** and **IntelliJ IDEA** support.
- **Cross-Platform Support:**
  - **Windows** (10/11)
  - **Linux** (Ubuntu/Debian, Fedora, Arch)
  - **macOS** (Apple Silicon & Intel)
- **Clean UI & Dark Mode:** Built with Flutter.

---

## Building from Source

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`stable` channel)
- Platform build tools (Visual Studio on Windows, `clang`/`cmake`/`ninja`/`libgtk-3-dev` on Linux, Xcode on macOS)

### Steps
```bash
git clone https://github.com/vec8s/Flutter-Installer.git
cd Flutter-Installer
flutter pub get
flutter run
```

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

> Flutter and the related logo are trademarks of Google LLC. This project is not endorsed by or affiliated with Google LLC.
