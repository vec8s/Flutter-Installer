import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:process_run/shell.dart';

import 'package:flutter_installer/src/app/models/user_choice.model.dart';
import 'package:flutter_installer/src/app/services/local_package_scanner.dart';

/// Handles lightweight, automated installation of Flutter dev dependencies
/// (Flutter SDK, Java JDK, Android CLI Tools, VS Code, Git) in both
/// Online and Local Folder (Offline) modes across Windows, Linux, and macOS.
class DevEnvironmentInstaller {
  final LocalPackageScanner _scanner = LocalPackageScanner();

  Future<void> install({
    @required Logger logger,
    @required UserChoice userChoice,
    @required Shell shell,
    @required Function(String taskText) setCurrentTaskText,
    @required Function(double newPercentage) setPercentage,
  }) async {
    final bool isLocal = userChoice.installMode == InstallMode.localFolder;
    LocalScanResult scanResult;

    if (isLocal) {
      setCurrentTaskText('Scanning local packages folder...');
      setPercentage(0.05);
      scanResult = await _scanner.scanDirectory(userChoice.localPackagesPath);
      logger.i('Local scan found ${scanResult.foundCount} package(s).');
    }

    if (Platform.isWindows) {
      await _installWindows(
        logger: logger,
        userChoice: userChoice,
        shell: shell,
        scanResult: scanResult,
        setCurrentTaskText: setCurrentTaskText,
        setPercentage: setPercentage,
      );
    } else if (Platform.isLinux) {
      await _installLinux(
        logger: logger,
        userChoice: userChoice,
        shell: shell,
        scanResult: scanResult,
        setCurrentTaskText: setCurrentTaskText,
        setPercentage: setPercentage,
      );
    } else if (Platform.isMacOS) {
      await _installMacOS(
        logger: logger,
        userChoice: userChoice,
        shell: shell,
        scanResult: scanResult,
        setCurrentTaskText: setCurrentTaskText,
        setPercentage: setPercentage,
      );
    }
  }

  Future<void> _installWindows({
    @required Logger logger,
    @required UserChoice userChoice,
    @required Shell shell,
    @required LocalScanResult scanResult,
    @required Function(String) setCurrentTaskText,
    @required Function(double) setPercentage,
  }) async {
    final installDir = userChoice.installationPath;

    // 1. Flutter SDK (Local archive if provided)
    if (scanResult?.flutterArchivePath != null) {
      setCurrentTaskText('Extracting local Flutter SDK...');
      setPercentage(0.2);
      await shell.run(
        'powershell -Command "Expand-Archive -Path \'${scanResult.flutterArchivePath}\' -DestinationPath \'$installDir\' -Force"',
      );
    }

    // 2. Git
    if (userChoice.installGit) {
      setCurrentTaskText('Installing Git...');
      setPercentage(0.35);
      if (scanResult?.gitInstallerPath != null) {
        await shell.run('"${scanResult.gitInstallerPath}" /VERYSILENT /NORESTART');
      } else {
        await shell.run('winget install --id Git.Git -e --silent --accept-package-agreements --accept-source-agreements');
      }
    }

    // 3. Java JDK (LTS)
    if (userChoice.installJavaSdk) {
      setCurrentTaskText('Installing Java JDK (LTS)...');
      setPercentage(0.5);
      if (scanResult?.javaSdkPath != null) {
        final path = scanResult.javaSdkPath;
        if (path.toLowerCase().endsWith('.zip')) {
          await shell.run(
            'powershell -Command "Expand-Archive -Path \'$path\' -DestinationPath \'$installDir\\jdk\' -Force"',
          );
        } else if (path.toLowerCase().endsWith('.msi')) {
          await shell.run('msiexec /i "$path" /quiet /norestart');
        } else {
          await shell.run('"$path" /s');
        }
      } else {
        await shell.run('winget install --id EclipseAdoptium.Temurin.17.JDK -e --silent --accept-package-agreements --accept-source-agreements');
      }
    }

    // 4. Lightweight Android SDK (Command-Line Tools)
    if (userChoice.installAndroidSdk) {
      setCurrentTaskText('Setting up lightweight Android SDK...');
      setPercentage(0.7);
      final androidHome = '$installDir\\Android\\Sdk';
      final cmdlineDir = '$androidHome\\cmdline-tools\\latest';
      await Directory(cmdlineDir).create(recursive: true);

      if (scanResult?.androidCliToolsPath != null) {
        await shell.run(
          'powershell -Command "Expand-Archive -Path \'${scanResult.androidCliToolsPath}\' -DestinationPath \'$androidHome\\cmdline-tools\\tmp\' -Force"',
        );
      } else {
        // Download latest Windows command-line tools
        await shell.run(
          'powershell -Command "Invoke-WebRequest -Uri \'https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip\' -OutFile \'$env:TEMP\\cmdline-tools.zip\'; Expand-Archive -Path \'$env:TEMP\\cmdline-tools.zip\' -DestinationPath \'$androidHome\\cmdline-tools\\tmp\' -Force"',
        );
      }

      // Install minimal required Android packages & accept licenses automatically
      final sdkManager = '$androidHome\\cmdline-tools\\tmp\\cmdline-tools\\bin\\sdkmanager.bat';
      if (await File(sdkManager).exists()) {
        await shell.run(
          'cmd /c "echo y | "$sdkManager" --sdk_root="$androidHome" "platform-tools" "platforms;android-35" "build-tools;35.0.0""',
        );
      }
    }

    // 5. VS Code
    if (userChoice.installVisualStudioCode) {
      setCurrentTaskText('Installing VS Code...');
      setPercentage(0.85);
      if (scanResult?.vsCodePath != null) {
        await shell.run('"${scanResult.vsCodePath}" /VERYSILENT /NORESTART /MERGETASKS=!runcode');
      } else {
        await shell.run('winget install --id Microsoft.VisualStudioCode -e --silent --accept-package-agreements --accept-source-agreements');
      }
    }

    setCurrentTaskText('Finalizing Windows environment...');
    setPercentage(1.0);
  }

  Future<void> _installLinux({
    @required Logger logger,
    @required UserChoice userChoice,
    @required Shell shell,
    @required LocalScanResult scanResult,
    @required Function(String) setCurrentTaskText,
    @required Function(double) setPercentage,
  }) async {
    final installDir = userChoice.installationPath;

    // 1. Minimal Linux dev dependencies
    setCurrentTaskText('Installing minimal Linux build dependencies...');
    setPercentage(0.15);
    await shell.run(
      'bash -c "if command -v apt-get >/dev/null; then sudo apt-get update && sudo apt-get install -y curl git unzip xz-utils zip libglu1-mesa clang cmake ninja-build pkg-config libgtk-3-dev; fi"',
    );

    // 2. Flutter SDK (Local archive if provided)
    if (scanResult?.flutterArchivePath != null) {
      setCurrentTaskText('Extracting local Flutter SDK...');
      setPercentage(0.3);
      final archive = scanResult.flutterArchivePath;
      if (archive.endsWith('.tar.xz')) {
        await shell.run('tar -xf "$archive" -C "$installDir"');
      } else if (archive.endsWith('.tar.gz')) {
        await shell.run('tar -xzf "$archive" -C "$installDir"');
      } else if (archive.endsWith('.zip')) {
        await shell.run('unzip -o "$archive" -d "$installDir"');
      }
    }

    // 3. Java JDK (LTS)
    if (userChoice.installJavaSdk) {
      setCurrentTaskText('Installing Java JDK (LTS)...');
      setPercentage(0.5);
      if (scanResult?.javaSdkPath != null) {
        final path = scanResult.javaSdkPath;
        if (path.endsWith('.tar.gz')) {
          await Directory('$installDir/jdk').create(recursive: true);
          await shell.run('tar -xzf "$path" -C "$installDir/jdk" --strip-components=1');
        } else if (path.endsWith('.deb')) {
          await shell.run('sudo dpkg -i "$path" || sudo apt-get install -f -y');
        }
      } else {
        await shell.run(
          'bash -c "if command -v apt-get >/dev/null; then sudo apt-get install -y openjdk-17-jdk; elif command -v dnf >/dev/null; then sudo dnf install -y java-17-openjdk-devel; elif command -v pacman >/dev/null; then sudo pacman -S --noconfirm jdk17-openjdk; fi"',
        );
      }
    }

    // 4. Lightweight Android SDK (Command-Line Tools)
    if (userChoice.installAndroidSdk) {
      setCurrentTaskText('Setting up lightweight Android SDK...');
      setPercentage(0.7);
      final androidHome = '$installDir/Android/Sdk';
      await Directory('$androidHome/cmdline-tools').create(recursive: true);

      if (scanResult?.androidCliToolsPath != null) {
        await shell.run('unzip -o "${scanResult.androidCliToolsPath}" -d "$androidHome/cmdline-tools"');
      } else {
        await shell.run(
          'bash -c "curl -fsSL https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -o /tmp/cmdline-tools.zip && unzip -o /tmp/cmdline-tools.zip -d $androidHome/cmdline-tools && rm -f /tmp/cmdline-tools.zip"',
        );
      }

      final sdkManager = '$androidHome/cmdline-tools/cmdline-tools/bin/sdkmanager';
      if (await File(sdkManager).exists()) {
        await shell.run(
          'bash -c "yes | $sdkManager --sdk_root=$androidHome \'platform-tools\' \'platforms;android-35\' \'build-tools;35.0.0\'"',
        );
      }
    }

    // 5. VS Code
    if (userChoice.installVisualStudioCode) {
      setCurrentTaskText('Installing VS Code...');
      setPercentage(0.85);
      if (scanResult?.vsCodePath != null) {
        final path = scanResult.vsCodePath;
        if (path.endsWith('.deb')) {
          await shell.run('sudo dpkg -i "$path" || sudo apt-get install -f -y');
        } else if (path.endsWith('.rpm')) {
          await shell.run('sudo rpm -i "$path"');
        } else if (path.endsWith('.tar.gz')) {
          await Directory('$installDir/vscode').create(recursive: true);
          await shell.run('tar -xzf "$path" -C "$installDir/vscode" --strip-components=1');
        }
      } else {
        await shell.run(
          'bash -c "if command -v snap >/dev/null; then sudo snap install code --classic; elif command -v apt-get >/dev/null; then curl -fsSL https://update.code.visualstudio.com/latest/linux-deb-x64/stable -o /tmp/vscode.deb && sudo dpkg -i /tmp/vscode.deb && rm -f /tmp/vscode.deb; fi"',
        );
      }
    }

    setCurrentTaskText('Finalizing Linux environment...');
    setPercentage(1.0);
  }

  Future<void> _installMacOS({
    @required Logger logger,
    @required UserChoice userChoice,
    @required Shell shell,
    @required LocalScanResult scanResult,
    @required Function(String) setCurrentTaskText,
    @required Function(double) setPercentage,
  }) async {
    final installDir = userChoice.installationPath;

    // 1. Flutter SDK (Local archive if provided)
    if (scanResult?.flutterArchivePath != null) {
      setCurrentTaskText('Extracting local Flutter SDK...');
      setPercentage(0.25);
      await shell.run('unzip -o "${scanResult.flutterArchivePath}" -d "$installDir"');
    }

    // 2. Git
    if (userChoice.installGit) {
      setCurrentTaskText('Ensuring Git is installed...');
      setPercentage(0.35);
      await shell.run('bash -c "command -v git >/dev/null || brew install git"');
    }

    // 3. Java JDK (LTS)
    if (userChoice.installJavaSdk) {
      setCurrentTaskText('Installing Java JDK (LTS)...');
      setPercentage(0.5);
      if (scanResult?.javaSdkPath != null && scanResult.javaSdkPath.endsWith('.pkg')) {
        await shell.run('sudo installer -pkg "${scanResult.javaSdkPath}" -target /');
      } else {
        await shell.run('brew install --cask temurin@17');
      }
    }

    // 4. Lightweight Android SDK (Command-Line Tools)
    if (userChoice.installAndroidSdk) {
      setCurrentTaskText('Setting up lightweight Android SDK...');
      setPercentage(0.7);
      final androidHome = '$installDir/Android/Sdk';
      await Directory('$androidHome/cmdline-tools').create(recursive: true);

      if (scanResult?.androidCliToolsPath != null) {
        await shell.run('unzip -o "${scanResult.androidCliToolsPath}" -d "$androidHome/cmdline-tools"');
      } else {
        await shell.run(
          'bash -c "curl -fsSL https://dl.google.com/android/repository/commandlinetools-mac-11076708_latest.zip -o /tmp/cmdline-tools.zip && unzip -o /tmp/cmdline-tools.zip -d $androidHome/cmdline-tools && rm -f /tmp/cmdline-tools.zip"',
        );
      }

      final sdkManager = '$androidHome/cmdline-tools/cmdline-tools/bin/sdkmanager';
      if (await File(sdkManager).exists()) {
        await shell.run(
          'bash -c "yes | $sdkManager --sdk_root=$androidHome \'platform-tools\' \'platforms;android-35\' \'build-tools;35.0.0\'"',
        );
      }
    }

    // 5. VS Code
    if (userChoice.installVisualStudioCode) {
      setCurrentTaskText('Installing VS Code...');
      setPercentage(0.85);
      if (scanResult?.vsCodePath != null && scanResult.vsCodePath.endsWith('.zip')) {
        await shell.run('unzip -o "${scanResult.vsCodePath}" -d /Applications');
      } else {
        await shell.run('brew install --cask visual-studio-code');
      }
    }

    setCurrentTaskText('Finalizing macOS environment...');
    setPercentage(1.0);
  }
}
