#!/usr/bin/env bash
# ===========================================================================
# PVE 汉化版 一键构建脚本（自签名 release APK）
#
# 用法：
#   ./scripts/build.sh                 # 默认 arm64-v8a
#   ./scripts/build.sh android-arm     # armeabi-v7a
#   ./scripts/build.sh android-x64     # x86_64
#
# 目录约定：本仓库的父目录下必须有 proxmox_login_manager 与
#           proxmox_dart_api_client 两个仓库（相对路径依赖）。
#
# 环境变量（不设则自动探测）：
#   JAVA_HOME / ANDROID_HOME / FLUTTER_ROOT / GRADLE_USER_HOME
#   签名材料默认放在 $HOME/.pve-hanhua/，口令随机生成后写入 $HOME/.pve-hanhua/pass
#   （都不在仓库内，绝不会被提交）
# ===========================================================================
set -euo pipefail

ABI=${1:-android-arm64}
APP="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO="$(cd "$APP/.." && pwd)"
BUILD_NAME=${BUILD_NAME:-1.9.6}
BUILD_NUMBER=${BUILD_NUMBER:-54}

# ---------- 工具链 ----------
: "${JAVA_HOME:?请先设置 JAVA_HOME 指向 JDK 17}"
: "${ANDROID_HOME:?请先设置 ANDROID_HOME}"
: "${FLUTTER_ROOT:?请先设置 FLUTTER_ROOT}"
export GRADLE_USER_HOME=${GRADLE_USER_HOME:-$HOME/.gradle}
export PATH="$JAVA_HOME/bin:$FLUTTER_ROOT/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
# 未赋值的代理变量会被 sdkmanager / gradle 当成空地址，先清掉
for v in HTTP_PROXY HTTPS_PROXY http_proxy https_proxy ALL_PROXY all_proxy; do
  [ -z "${!v:-}" ] && unset "$v"
done

echo "== 环境自检 =="
java -version 2>&1 | head -1
flutter --version 2>&1 | head -1
ls "$ANDROID_HOME/platforms" | tr '\n' ' '; echo

for m in proxmox_dart_api_client proxmox_login_manager pve_flutter_frontend; do
  [ -d "$REPO/$m" ] || { echo "缺少同目录仓库：$REPO/$m" >&2; exit 1; }
done

# ---------- 依赖解析 ----------
for m in proxmox_dart_api_client proxmox_login_manager pve_flutter_frontend; do
  echo "== pub get: $m =="
  ( cd "$REPO/$m" && flutter pub get >/dev/null )
done

# ---------- 代码生成（*.g.dart 不在上游仓库里） ----------
for m in proxmox_dart_api_client proxmox_login_manager pve_flutter_frontend; do
  echo "== codegen: $m =="
  ( cd "$REPO/$m" && dart run build_runner build --delete-conflicting-outputs >/dev/null 2>&1 || true )
done

# ---------- 补齐 gradle wrapper（上游 gitignore 掉了） ----------
if [ ! -f "$APP/android/gradle/wrapper/gradle-wrapper.jar" ]; then
  cp -r "$FLUTTER_ROOT/bin/cache/artifacts/gradle_wrapper/gradle" "$APP/android/"
  cp "$FLUTTER_ROOT/bin/cache/artifacts/gradle_wrapper/gradlew" "$APP/android/"
  cp "$FLUTTER_ROOT/bin/cache/artifacts/gradle_wrapper/gradlew.bat" "$APP/android/"
  chmod +x "$APP/android/gradlew"
fi

# ---------- 本地 SDK 路径 ----------
cat > "$APP/android/local.properties" <<EOF
sdk.dir=$ANDROID_HOME
flutter.sdk=$FLUTTER_ROOT
flutter.versionName=$BUILD_NAME
flutter.versionCode=$BUILD_NUMBER
EOF

# ---------- 自签名材料（仓库不提供，也绝不入库） ----------
KS_DIR=${KS_DIR:-$HOME/.pve-hanhua}
KS_FILE=$KS_DIR/pve-release.jks
KS_PASS_FILE=$KS_DIR/pass
KS_ALIAS=${KS_ALIAS:-pve}
mkdir -p "$KS_DIR"
if [ ! -f "$KS_PASS_FILE" ]; then
  # 随机口令：只落在本机 $HOME，任何人拿到 APK 也无法复现同样的签名
  head -c 24 /dev/urandom | base64 | tr -d '/+=' > "$KS_PASS_FILE"
  chmod 600 "$KS_PASS_FILE"
fi
KS_PASS=$(cat "$KS_PASS_FILE")
if [ ! -f "$KS_FILE" ]; then
  keytool -genkeypair -v -keystore "$KS_FILE" -storetype PKCS12 -keyalg RSA -keysize 2048 \
    -validity 10000 -alias "$KS_ALIAS" -storepass "$KS_PASS" -keypass "$KS_PASS" \
    -dname "CN=PVE ZH Unofficial, OU=Community, O=UnofficialBuild, C=CN" >/dev/null 2>&1
fi
cat > "$APP/android/key.properties" <<EOF
storePassword=$KS_PASS
keyPassword=$KS_PASS
keyAlias=$KS_ALIAS
storeFile=$KS_FILE
EOF

# ---------- 构建 ----------
cd "$APP"
flutter build apk --release --target-platform "$ABI" \
  --build-name="$BUILD_NAME" --build-number="$BUILD_NUMBER" \
  --dart-define=APP_VERSION="$BUILD_NAME" \
  --dart-define=APP_BUILD="$BUILD_NUMBER"

APK="$APP/build/app/outputs/flutter-apk/app-release.apk"
[ -f "$APK" ] || { echo "构建失败：未找到 $APK" >&2; exit 1; }
echo "构建成功：$APK"
ls -lh "$APK"
"$ANDROID_HOME"/build-tools/*/apksigner verify --print-certs "$APK" 2>/dev/null | head -6 || true
