#!/usr/bin/env bash
# ============================================================
#  My CIC — بناء نسخة Release لأندرويد / ويندوز / ماك / iOS
#  الاستخدام:
#    ./build_app.sh android   # APK
#    ./build_app.sh windows   # Windows exe (يتطلب ويندوز)
#    ./build_app.sh macos     # macOS app (يتطلب ماك + Xcode)
#    ./build_app.sh ios       # iOS build بدون توقيع (يتطلب ماك + Xcode)
#    ./build_app.sh linux     # Linux bundle (يتطلب Linux + GTK/Clang/CMake/Ninja)
#    ./build_app.sh all       # يبني كل ما هو مدعوم على النظام الحالي
# ============================================================
set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

find_flutter() {
  if command -v flutter >/dev/null 2>&1; then command -v flutter; return; fi
  for candidate in \
    "$HOME/development/flutter/bin/flutter" \
    "$HOME/flutter/bin/flutter" \
    "/opt/flutter/bin/flutter" \
    "/usr/local/flutter/bin/flutter" \
    "/snap/bin/flutter"; do
    if [ -x "$candidate" ]; then echo "$candidate"; return; fi
  done
  echo ""
}

FLUTTER="$(find_flutter)"
if [ -z "$FLUTTER" ]; then
  echo "✗ Flutter غير موجود في PATH."
  exit 1
fi

TARGET="${1:-all}"
FULL_VERSION="$(grep -E '^version:' pubspec.yaml | awk '{print $2}')"
VERSION="${FULL_VERSION%%+*}"
OS="$(uname -s)"

echo "==> Flutter: $("$FLUTTER" --version | head -1)"
echo "==> الإصدار: $VERSION"
echo "==> تحديث الحزم..."
"$FLUTTER" pub get

build_android() {
  echo "==> بناء Android APK..."
  "$FLUTTER" build apk --release
  mkdir -p "releases/android"
  cp "build/app/outputs/flutter-apk/app-release.apk" "releases/android/MyCIC-release.apk"
  cp "build/app/outputs/flutter-apk/app-release.apk" "build/app/outputs/flutter-apk/app-release-v${FULL_VERSION}.apk" 2>/dev/null || true
  echo "✓ APK: releases/android/MyCIC-release.apk (النسخة: $FULL_VERSION)"
}

build_linux() {
  if [ "$OS" != "Linux" ]; then
    echo "✗ بناء Linux يتطلب نظام Linux مع GTK/Clang/CMake/Ninja."
    return 1
  fi
  echo "==> بناء Linux bundle..."
  "$FLUTTER" build linux --release
  mkdir -p "releases/linux"
  rm -rf "releases/linux/MyCIC-linux-x64"
  cp -R "build/linux/x64/release/bundle" "releases/linux/MyCIC-linux-x64"
  tar -czf "releases/linux/MyCIC-linux-x64-v${FULL_VERSION}.tar.gz" -C "releases/linux" "MyCIC-linux-x64"
  echo "✓ Linux: releases/linux/MyCIC-linux-x64/ و releases/linux/MyCIC-linux-x64-v${FULL_VERSION}.tar.gz"
}

build_windows() {
  case "$OS" in
    MINGW*|MSYS*|CYGWIN*) ;;
    *)
      echo "✗ بناء Windows يتطلب جهاز Windows (أو استخدم run_app.bat على ويندوز)."
      return 1
      ;;
  esac
  echo "==> بناء Windows..."
  "$FLUTTER" build windows --release
  echo "✓ المجلد: build/windows/x64/runner/Release/"
}

build_macos() {
  if [ "$OS" != "Darwin" ]; then
    echo "✗ بناء macOS يتطلب جهاز Mac مع Xcode."
    return 1
  fi
  echo "==> بناء macOS..."
  "$FLUTTER" build macos --release
  mkdir -p "releases/macos"
  if [ -d "build/macos/Build/Products/Release/canadian_institute_app.app" ]; then
    rm -rf "releases/macos/MyCIC.app"
    cp -R "build/macos/Build/Products/Release/canadian_institute_app.app" "releases/macos/MyCIC.app"
    echo "✓ التطبيق: releases/macos/MyCIC.app"
  else
    echo "✓ البناء تم في: build/macos/Build/Products/Release/"
  fi
}

build_ios() {
  if [ "$OS" != "Darwin" ]; then
    echo "✗ بناء iOS يتطلب جهاز Mac مع Xcode."
    return 1
  fi
  echo "==> بناء iOS (بدون توقيع)..."
  "$FLUTTER" build ios --release --no-codesign
  echo "✓ المجلد: build/ios/iphoneos/"
}

case "$TARGET" in
  android) build_android ;;
  windows) build_windows ;;
  macos) build_macos ;;
  ios) build_ios ;;
  linux) build_linux ;;
  all)
    build_android || true
    if [ "$OS" = "Darwin" ]; then
      build_macos || true
      build_ios || true
    elif [ "$OS" = "Linux" ]; then
      build_linux || true
    fi
    ;;
  *)
    echo "الاستخدام: ./build_app.sh [android|windows|macos|ios|linux|all]"
    exit 1
    ;;
esac

echo "==> انتهى."
