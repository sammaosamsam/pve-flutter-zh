#!/usr/bin/env bash
# 依次构建三个 ABI 并归档到 dist/（逐个构建，避免小内存机器被并行任务撑爆）
# 用法：./scripts/build-all-abi.sh
set -euo pipefail

APP="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST="$APP/dist"
mkdir -p "$DIST"

for abi in android-arm64 android-arm android-x64; do
  echo "==================== $abi ===================="
  "$APP/scripts/build.sh" "$abi"
  case "$abi" in
    android-arm64) name=arm64-v8a ;;
    android-arm)   name=armeabi-v7a ;;
    android-x64)   name=x86_64 ;;
  esac
  cp "$APP/build/app/outputs/flutter-apk/app-release.apk" \
     "$DIST/PVE-zh-1.9.5-$name.apk"
  echo "已归档：$DIST/PVE-zh-1.9.5-$name.apk"
done

echo
ls -lh "$DIST"
