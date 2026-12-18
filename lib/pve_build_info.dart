/// 构建期注入的版本与项目信息。
///
/// build.sh 通过 --dart-define=APP_VERSION=… --dart-define=APP_BUILD=… 传入，
/// 未传入时使用下面的默认值，保证本地直接 flutter run 也能编译。
library;

const String kAppVersionName = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '1.9.6',
);

const int kAppVersionCode = int.fromEnvironment(
  'APP_BUILD',
  defaultValue: 54,
);

/// 应用显示名（与 AndroidManifest 的 android:label 保持一致）
const String kAppDisplayName = 'VE 中文控制台';

/// 项目仓库与发布页
const String kProjectRepoUrl = 'https://github.com/sammaosamsam/pve-flutter-zh';
const String kProjectReleasesUrl =
    'https://github.com/sammaosamsam/pve-flutter-zh/releases';
const String kProjectLicenseUrl =
    'https://github.com/sammaosamsam/pve-flutter-zh/blob/main/LICENSE';

/// 上游项目（用于致谢与说明来源）
const String kUpstreamUrl = 'https://git.proxmox.com/?p=flutter/pve_flutter_frontend.git';
