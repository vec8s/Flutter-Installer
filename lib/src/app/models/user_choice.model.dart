import 'dart:convert';

import 'package:flutter/foundation.dart';

enum InstallMode {
  online,
  localFolder,
}

String convertInstallModeEnumToString(InstallMode mode) {
  switch (mode) {
    case InstallMode.localFolder:
      return "localFolder";
    case InstallMode.online:
    default:
      return "online";
  }
}

InstallMode convertStringToInstallModeEnum(String modeString) {
  switch (modeString) {
    case "localFolder":
      return InstallMode.localFolder;
    case "online":
    default:
      return InstallMode.online;
  }
}

enum FlutterChannel {
  dev,
  beta,
  stable,
}

String convertFlutterChannelEnumToString(FlutterChannel flutterChannel) {
  switch (flutterChannel) {
    case FlutterChannel.dev:
      return "dev";
    case FlutterChannel.beta:
      return "beta";
    case FlutterChannel.stable:
      return "stable";
    default:
      return "stable";
  }
}

FlutterChannel convertStringToFlutterChannelEnum(String flutterChannelString) {
  switch (flutterChannelString) {
    case "dev":
      return FlutterChannel.dev;
    case "beta":
      return FlutterChannel.beta;
    case "stable":
      return FlutterChannel.stable;
    default:
      return FlutterChannel.stable;
  }
}

class UserChoice {
  final String installationPath;
  final bool installVisualStudioCode;
  final bool installAndroidStudio;
  final bool installIntelliJIDEA;
  final bool installGit;
  final bool installJavaSdk;
  final bool installAndroidSdk;
  final InstallMode installMode;
  final String localPackagesPath;
  final FlutterChannel flutterChannel;

  UserChoice({
    @required this.installationPath,
    @required this.installVisualStudioCode,
    @required this.installAndroidStudio,
    @required this.installIntelliJIDEA,
    @required this.installGit,
    this.installJavaSdk = true,
    this.installAndroidSdk = true,
    this.installMode = InstallMode.online,
    this.localPackagesPath,
    @required this.flutterChannel,
  });

  UserChoice.defaultChoice({
    this.installAndroidStudio = false,
    this.installationPath,
    this.installVisualStudioCode = true,
    this.installIntelliJIDEA = false,
    this.installGit = true,
    this.installJavaSdk = true,
    this.installAndroidSdk = true,
    this.installMode = InstallMode.online,
    this.localPackagesPath,
    this.flutterChannel = FlutterChannel.stable,
  });

  UserChoice copyWith({
    String installationPath,
    bool installVisualStudioCode,
    bool installAndroidStudio,
    bool installIntelliJIDEA,
    bool installGit,
    bool installJavaSdk,
    bool installAndroidSdk,
    InstallMode installMode,
    String localPackagesPath,
    FlutterChannel flutterChannel,
  }) {
    return UserChoice(
      installationPath: installationPath ?? this.installationPath,
      installVisualStudioCode:
          installVisualStudioCode ?? this.installVisualStudioCode,
      installAndroidStudio: installAndroidStudio ?? this.installAndroidStudio,
      installIntelliJIDEA: installIntelliJIDEA ?? this.installIntelliJIDEA,
      installGit: installGit ?? this.installGit,
      installJavaSdk: installJavaSdk ?? this.installJavaSdk,
      installAndroidSdk: installAndroidSdk ?? this.installAndroidSdk,
      installMode: installMode ?? this.installMode,
      localPackagesPath: localPackagesPath ?? this.localPackagesPath,
      flutterChannel: flutterChannel ?? this.flutterChannel,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'installationPath': installationPath,
      'installVisualStudioCode': installVisualStudioCode,
      'installAndroidStudio': installAndroidStudio,
      'installIntelliJIDEA': installIntelliJIDEA,
      'installGit': installGit,
      'installJavaSdk': installJavaSdk,
      'installAndroidSdk': installAndroidSdk,
      'installMode': convertInstallModeEnumToString(installMode),
      'localPackagesPath': localPackagesPath,
      'flutterChannel': convertFlutterChannelEnumToString(flutterChannel),
    };
  }

  factory UserChoice.fromMap(Map<String, dynamic> map) {
    return UserChoice(
      installationPath: map['installationPath'],
      installVisualStudioCode: map['installVisualStudioCode'] ?? true,
      installAndroidStudio: map['installAndroidStudio'] ?? false,
      installIntelliJIDEA: map['installIntelliJIDEA'] ?? false,
      installGit: map['installGit'] ?? true,
      installJavaSdk: map['installJavaSdk'] ?? true,
      installAndroidSdk: map['installAndroidSdk'] ?? true,
      installMode: convertStringToInstallModeEnum(map['installMode']),
      localPackagesPath: map['localPackagesPath'],
      flutterChannel: convertStringToFlutterChannelEnum(map['flutterChannel']),
    );
  }

  String toJson() => json.encode(toMap());

  factory UserChoice.fromJson(String source) =>
      UserChoice.fromMap(json.decode(source));

  @override
  String toString() {
    return 'UserChoice(installationPath: $installationPath, installVisualStudioCode: $installVisualStudioCode, installAndroidStudio: $installAndroidStudio, installIntelliJIDEA: $installIntelliJIDEA, installGit: $installGit, flutterChannel: $flutterChannel)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is UserChoice &&
        other.installationPath == installationPath &&
        other.installVisualStudioCode == installVisualStudioCode &&
        other.installAndroidStudio == installAndroidStudio &&
        other.installIntelliJIDEA == installIntelliJIDEA &&
        other.installGit == installGit &&
        other.flutterChannel == flutterChannel;
  }

  @override
  int get hashCode {
    return installationPath.hashCode ^
        installVisualStudioCode.hashCode ^
        installAndroidStudio.hashCode ^
        installIntelliJIDEA.hashCode ^
        installGit.hashCode ^
        flutterChannel.hashCode;
  }
}
