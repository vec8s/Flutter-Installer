import 'dart:io';

class LocalScanResult {
  final String flutterArchivePath;
  final String javaSdkPath;
  final String vsCodePath;
  final String androidCliToolsPath;
  final String gitInstallerPath;

  LocalScanResult({
    this.flutterArchivePath,
    this.javaSdkPath,
    this.vsCodePath,
    this.androidCliToolsPath,
    this.gitInstallerPath,
  });

  bool get hasAnyPackage =>
      flutterArchivePath != null ||
      javaSdkPath != null ||
      vsCodePath != null ||
      androidCliToolsPath != null ||
      gitInstallerPath != null;

  int get foundCount {
    int count = 0;
    if (flutterArchivePath != null) count++;
    if (javaSdkPath != null) count++;
    if (vsCodePath != null) count++;
    if (androidCliToolsPath != null) count++;
    if (gitInstallerPath != null) count++;
    return count;
  }
}

class LocalPackageScanner {
  /// Scans [directoryPath] (non-recursive + 1 level deep) for known
  /// Flutter development packages/installers.
  Future<LocalScanResult> scanDirectory(String directoryPath) async {
    if (directoryPath == null || directoryPath.isEmpty) {
      return LocalScanResult();
    }

    final dir = Directory(directoryPath);
    if (!await dir.exists()) {
      return LocalScanResult();
    }

    String flutterArchivePath;
    String javaSdkPath;
    String vsCodePath;
    String androidCliToolsPath;
    String gitInstallerPath;

    final List<FileSystemEntity> entities = await dir.list(followLinks: false).toList();
    for (final entity in entities) {
      if (entity is! File) continue;
      final fileName = entity.path.split(Platform.pathSeparator).last.toLowerCase();

      if (flutterArchivePath == null &&
          fileName.startsWith('flutter_') &&
          (fileName.endsWith('.zip') ||
              fileName.endsWith('.tar.xz') ||
              fileName.endsWith('.tar.gz'))) {
        flutterArchivePath = entity.path;
      } else if (androidCliToolsPath == null &&
          (fileName.contains('commandlinetools') || fileName.contains('cmdline-tools')) &&
          fileName.endsWith('.zip')) {
        androidCliToolsPath = entity.path;
      } else if (javaSdkPath == null &&
          (fileName.contains('jdk') ||
              fileName.contains('openjdk') ||
              fileName.contains('temurin')) &&
          (fileName.endsWith('.zip') ||
              fileName.endsWith('.tar.gz') ||
              fileName.endsWith('.msi') ||
              fileName.endsWith('.exe') ||
              fileName.endsWith('.dmg') ||
              fileName.endsWith('.pkg') ||
              fileName.endsWith('.deb'))) {
        javaSdkPath = entity.path;
      } else if (vsCodePath == null &&
          (fileName.contains('vscode') || fileName.startsWith('code_') || fileName.startsWith('code-')) &&
          (fileName.endsWith('.exe') ||
              fileName.endsWith('.deb') ||
              fileName.endsWith('.rpm') ||
              fileName.endsWith('.zip') ||
              fileName.endsWith('.tar.gz') ||
              fileName.endsWith('.dmg'))) {
        vsCodePath = entity.path;
      } else if (gitInstallerPath == null &&
          fileName.startsWith('git') &&
          (fileName.endsWith('.exe') ||
              fileName.endsWith('.dmg') ||
              fileName.endsWith('.pkg') ||
              fileName.endsWith('.tar.gz') ||
              fileName.endsWith('.tar.xz'))) {
        gitInstallerPath = entity.path;
      }
    }

    return LocalScanResult(
      flutterArchivePath: flutterArchivePath,
      javaSdkPath: javaSdkPath,
      vsCodePath: vsCodePath,
      androidCliToolsPath: androidCliToolsPath,
      gitInstallerPath: gitInstallerPath,
    );
  }
}
