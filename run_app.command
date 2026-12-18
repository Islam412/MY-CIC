#!/bin/bash
# ============================================================
#  My CIC — macOS launcher (اضغط مرتين على الملف في Finder)
# ============================================================
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT" || exit 1

echo "=============================================="
echo "   My CIC — Canadian Institute Egypt"
echo "=============================================="
echo "1) تشغيل على macOS (سطح المكتب)"
echo "2) تشغيل على Android (جهاز/محاكي)"
echo "3) تشغيل على iOS (محاكي)"
echo "4) تشغيل على المتصفح (Web)"
echo "5) بناء Android APK"
echo "6) بناء تطبيق macOS"
echo "7) عرض الأجهزة المتاحة"
echo "8) خروج"
echo "----------------------------------------------"
read -r -p "اختر رقم (1-8): " choice

case "$choice" in
  1) ./run_app.sh macos ;;
  2) ./run_app.sh android ;;
  3) ./run_app.sh ios ;;
  4) ./run_app.sh web ;;
  5) ./build_app.sh android ;;
  6) ./build_app.sh macos ;;
  7) ./run_app.sh list ;;
  *) echo "تم الإلغاء." ;;
esac

echo
read -r -p "اضغط Enter للإغلاق..."
