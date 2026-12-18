#!/usr/bin/env bash
# ============================================================
#  My CIC — تشغيل التطبيق (Android / Windows / macOS / Linux / iOS / Web)
#  الاستخدام:
#    ./run_app.sh                 # يشغّل تلقائياً حسب نظام التشغيل الحالي
#    ./run_app.sh android         # تشغيل على أول جهاز/محاكي أندرويد
#    ./run_app.sh android <id>    # تشغيل على جهاز أندرويد محدد
#    ./run_app.sh windows|macos|linux|ios|web
#    ./run_app.sh list            # عرض الأجهزة المتاحة
#    ./run_app.sh apk             # بناء APK للإصدار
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
  echo "  ثبّته من: https://docs.flutter.dev/get-started/install"
  exit 1
fi

TARGET="${1:-auto}"
DEVICE="${2:-}"

if [ "$TARGET" = "auto" ]; then
  case "$(uname -s)" in
    Darwin) TARGET="macos" ;;
    Linux) TARGET="linux" ;;
    MINGW*|MSYS*|CYGWIN*) TARGET="windows" ;;
    *) TARGET="android" ;;
  esac
fi

echo "==> Flutter: $("$FLUTTER" --version | head -1)"
echo "==> تحديث الحزم..."
"$FLUTTER" pub get

case "$TARGET" in
  android)
    if [ -n "$DEVICE" ]; then
      echo "==> تشغيل على الجهاز: $DEVICE"
      exec "$FLUTTER" run -d "$DEVICE"
    else
      echo "==> الأجهزة المتاحة:"
      "$FLUTTER" devices || true
      echo "==> تشغيل على Android..."
      exec "$FLUTTER" run -d android
    fi
    ;;
  windows|macos|linux|ios|web)
    echo "==> تشغيل على $TARGET..."
    exec "$FLUTTER" run -d "$TARGET"
    ;;
  apk)
    echo "==> بناء APK..."
    "$FLUTTER" build apk --release
    echo "✓ تم البناء: build/app/outputs/flutter-apk/app-release.apk"
    ;;
  list)
    "$FLUTTER" devices
    ;;
  *)
    echo "الاستخدام: ./run_app.sh [auto|android|windows|macos|linux|ios|web|apk|list] [deviceId]"
    exit 1
    ;;
esac
