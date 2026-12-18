# تشغيل وبناء تطبيق My CIC

هذا الدليل يشرح كيفية تشغيل التطبيق أو بناء نسخة Release على **Windows / macOS / Android** (وأيضًا Linux / iOS / Web).

> **المتطلب الأساسي:** تثبيت Flutter SDK (الإصدار `3.47.1` أو أحدث) وإضافته إلى `PATH`.
> إذا لم يكن Flutter في `PATH` فالسكربتات ستبحث تلقائيًا في الأماكن الشائعة مثل `~/development/flutter/bin/flutter`.

---

## 1) التشغيل السريع

### Windows — اضغط مرتين على
```text
run_app.bat
```
ستظهر قائمة:
1. تشغيل على Windows Desktop
2. تشغيل على Android (جهاز/محاكي)
3. تشغيل على Web (Chrome/Edge)
4. بناء Android APK (Release)
5. بناء تطبيق Windows (Release)
6. عرض الأجهزة المتاحة

أو من CMD مباشرة:
```bat
run_app.bat windows
run_app.bat android
run_app.bat apk
```

### macOS — اضغط مرتين على
```text
run_app.command
```
> إن ظهرت رسالة صلاحية: من Terminal نفّذ `chmod +x run_app.command run_app.sh build_app.sh` ثم أعد المحاولة.

### Android / Linux / أي نظام — من Terminal
```bash
./run_app.sh                 # يختار المنصة تلقائيًا حسب النظام الحالي
./run_app.sh android         # يشغّل على أول جهاز/محاكي أندرويد
./run_app.sh android <ID>    # يشغّل على جهاز محدد (اعرف الـ ID من: ./run_app.sh list)
./run_app.sh windows         # Windows desktop (يتطلب ويندوز)
./run_app.sh macos           # macOS desktop (يتطلب ماك)
./run_app.sh ios             # iOS simulator (يتطلب ماك + Xcode)
./run_app.sh web             # المتصفح
./run_app.sh apk             # بناء APK
./run_app.sh list            # عرض الأجهزة المتاحة
```

---

## 2) بناء نسخة Release

### على Windows
```bat
build_app.bat android     :: بناء APK ونسخه إلى releases\android\MyCIC-release.apk
build_app.bat windows     :: بناء build\windows\x64\runner\Release\
build_app.bat             :: الاثنان معًا
```

### على macOS / Linux
```bash
./build_app.sh android    # APK  -> releases/android/MyCIC-release.apk
./build_app.sh macos      # app  -> releases/macos/MyCIC.app  (يتطلب ماك)
./build_app.sh ios        # iOS build بدون توقيع (يتطلب ماك)
./build_app.sh windows    # يتطلب ويندوز
./build_app.sh linux      # Linux bundle + tar.gz -> releases/linux/
./build_app.sh all        # كل ما هو مدعوم على النظام الحالي
```

### مخرجات البناء
| المنصة | المسار |
|---|---|
| Android APK | `releases/android/MyCIC-release.apk` (والنسخة الأصلية في `build/app/outputs/flutter-apk/app-release.apk`) |
| Linux | `releases/linux/MyCIC-linux-x64/` و`releases/linux/MyCIC-linux-x64-v1.9.0+14.tar.gz` |
| Windows | `build/windows/x64/runner/Release/` |
| macOS | `releases/macos/MyCIC.app` |
| iOS | `build/ios/iphoneos/` |
| Windows desktop source | `releases/desktop/MyCIC-Windows-desktop-source.zip` (بناء `.exe` على Windows) |
| macOS desktop source | `releases/desktop/MyCIC-macOS-desktop-source.zip` (بناء `.app` على macOS) |

---

## 3) متطلبات كل منصة

### Android
- Android SDK + Java 17 (متوفر مع Android Studio).
- جهاز حقيقي مفعّل عليه **USB Debugging** أو محاكي (Emulator).
- أول مرة: `flutter doctor --android-licenses` لقبول التراخيص.
- **ملاحظة:** على Windows/Linux/macOS يمكن بناء APK لأندرويد، لكن تشغيله يحتاج جهازًا/محاكيًا متصلًا.
- **التوقيع الاختياري للإصدار:** أنشئ ملف `android/key.properties` (مستثنى تلقائيًا من Git) بالحقول `storeFile` و`storePassword` و`keyAlias` و`keyPassword` وأشر إلى keystore خارج المستودع. عند غياب الملف يُبنى الـ APK بتوقيع debug تلقائيًا بدون أي أسرار محفوظة في المشروع.

### Linux Desktop
- يحتاج حزم البناء المعتادة لـ Flutter Linux (Clang، CMake، Ninja، GTK 3).
- البناء: `flutter build linux --release` ثم التشغيل من `build/linux/x64/release/bundle/canadian_institute_app`.

### Windows Desktop
- Windows 10/11 + Visual Studio 2022 مع حزمة **Desktop development with C++**.
- تفعيل Developer Mode من إعدادات Windows (لبناء المشروع).
- التشغيل: `flutter doctor` للتأكد من ظهور "Visual Studio ✔".

### macOS Desktop
- macOS + Xcode (من App Store) وتشغيله مرة واحدة لقبول التراخيص.
- `sudo xcodebuild -runFirstLaunch` عند الحاجة.

### iOS
- macOS + Xcode + CocoaPods (أو Swift Package Manager كما هو مهيأ في المشروع).
- البناء بدون توقيع عبر `./build_app.sh ios` للنشر التجريبي يحتاج إعداد Signing في Xcode.
- **حزمة مصدر iOS الجاهزة للنقل إلى Mac:** `releases/ios/MyCIC-ios-source-v1.9.0+14.zip` (وتحديث `releases/ios/MyCIC-ios-source.zip`) وتشمل `ios/` بأيقونات CIC الجديدة و`LaunchScreen` الداكن، و`lib/` و`assets/` و`pubspec.*`.
- على macOS: فُكّ الضغط ثم `flutter pub get` ثم `flutter build ios --release --no-codesign`، وبعدها افتح `ios/Runner.xcworkspace` واضبط Team وBundle ID ثم Archive/Export IPA. لا يمكن إنشاء IPA على Linux لأن Xcode يعمل على macOS فقط.

### Web (اختياري)
- Chrome أو Edge. بعض المزايا الأصلية (الكاميرا/الميكروفون/الإشعارات/تخزين الملفات) تعمل بشكل محدود على الويب.

---

## 4) خطوات التشغيل اليدوي (بدون سكربتات)

```bash
flutter pub get
flutter analyze
flutter test
flutter run -d <device>
```

- عرض الأجهزة: `flutter devices`
- تحديث الاعتماديات: `flutter pub get`
- تنظيف البناء عند وجود مشاكل: `flutter clean && flutter pub get`

---

## 4.1) مخرجات الإصدار الحالي `1.9.0+14`

| المنصة | الملف |
|---|---|
| Android APK | `releases/android/MyCIC-release.apk` و`releases/android/MyCIC-release-v1.9.0+14.apk` |
| Linux | `releases/linux/MyCIC-linux-x64/` و`releases/linux/MyCIC-linux-x64-v1.9.0+14.tar.gz` |
| iOS (source للأرشيف على Mac) | `releases/ios/MyCIC-ios-source-v1.9.0+14.zip` |
| أيقونات التطبيق | مولّدة عبر `python3 tool/generate_brand_icons.py` من أصول `docs/branding/*.svg` |

---

## 5) حل المشاكل الشائعة

| المشكلة | الحل |
|---|---|
| `Flutter not found` | ثبّت Flutter وأضف `flutter/bin` إلى `PATH` أو استخدم المسار الافتراضي `~/development/flutter/bin/flutter`. |
| لا يظهر جهاز أندرويد | شغّل `flutter devices` وتأكد من USB Debugging أو تشغيل المحاكي. |
| فشل بناء Windows | ثبّت "Desktop development with C++" في Visual Studio وفعّل Developer Mode. |
| فشل بناء macOS/iOS | افتح Xcode مرة واحدة واقبل التراخيص ثم `sudo xcodebuild -runFirstLaunch`. |
| مشاكل بعد تحديث الحزم | `flutter clean` ثم `flutter pub get` ثم أعد التشغيل. |
| البناء يستغرق وقتًا طويلًا أول مرة | طبيعي — Gradle/CMake ينزّلون الملفات المطلوبة أول مرة فقط. |
