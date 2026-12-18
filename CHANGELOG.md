# سجل التغييرات — My CIC (`canadian_institute_app`)

> **اقرأ هذا الملف أولاً قبل أي تعديل.** أحدث تغيير دائمًا في الأعلى.
> أي تعديل جديد (كود، تصميم، إعدادات، توثيق) يُضاف أولًا تحت قسم **«غير منشور»** أعلى الملف،
> وعند إصدار نسخة جديدة يُنقل المدخل إلى قسم الإصدار الجديد ويُحدَّث رقم الإصدار في `pubspec.yaml` و`README.md`.

| الحقل | القيمة |
|---|---|
| آخر تحديث | `2026-12-19` |
| الإصدار الحالي | `1.9.0+14` |
| الفرع | `main` |
| آخر Commit | `fd88e61` — feat: release 1.7.0+11 with CIC branding, bilingual UI and release exports (تحديثات 1.8.0+12 في working tree) |
| الحالة | جاهز للنشر — نغمات إشعارات متعددة قابلة للتغيير والمعاينة، تخصيص كامل للواجهة (ألوان جاهزة/مخصصة، نوع الخط، شكل البطاقات، الخلفيات، الوضع الداكن، حجم الخط، اللغة)، نظام إشعارات كامل، استقرار التنقل، مساعد كي بموديلات مجانية موثوقة، وإصدارات محدثة لكل المنصات |

## اتفاقية كتابة السجل

- التاريخ بصيغة `YYYY-MM-DD`.
- الترقيم: `MAJOR.MINOR.PATCH+BUILD` (رقم البناء `+N` يزيد مع كل إصدار).
- الأقسام المستخدمة: **أُضيف** / **تغيّر** / **أُصلح** / **حُذف** / **ملاحظات**.
- اذكر الملفات المتأثرة ورقم الـ Commit إن وُجد.
- **لا تحذف أو تعدّل مدخلًا قديمًا**؛ التعديل يكون بالإضافة فقط.

---

## [غير منشور]
- لا توجد تغييرات غير منشورة حاليًا.

---

## [1.9.0+14] — 2026-12-19 — working tree

### أُضيف
- **نغمات إشعارات متعددة:** 7 نغمات WAV جديدة/موجودة في `assets/sounds/` ومنسوخة إلى `android/app/src/main/res/raw/`: `tone_chime`, `tone_soft`, `tone_bright`, `tone_pulse`, `tone_alert`, `tone_calm`, `tone_bell`.
- **اختيار النغمة مع المعاينة:** في `appearance_page.dart` ويدجت `_SoundPicker` لكل من نغمة الإشعارات ونغمة مكالمات الميتنج؛ الضغط على أي نغمة يحفظها ويشغّل معاينة حقيقية عبر `NotificationService.previewSound` (إشعار نظام حقيقي بالنغمة المختارة). تُحفظ الاختيارات في `sound.notification` و`sound.meeting` وتُستخدم تلقائيًا في إشعارات الأحداث والميتنجات.
- **ألوان مخصصة:** 6 ألوان أساسية إضافية (وردي، سماوي، نيلي، زمردي، قرمزي، رمادي) + نافذة **لون مخصص** بمنزلقات درجة اللون/التشبع/السطوع مع معاينة HEX وتطبيق فوري (`_showCustomColorSheet`).
- **نوع الخط:** اختيار بين Amiri (أميري) وAlmarai (المراعي) مع معاينة مباشرة، وتطبيق الخط على كامل الثيم عبر `fontFamilyProvider` و`AppTheme.themed(fontFamily:)`.
- **شكل البطاقات:** اختيار انحناء الزوايا (دائري/متوازن/حاد) عبر `cardRadiusProvider` (`appearance.radius`) ويُطبق على البطاقات والحقول والنوافذ والقوائم والأزرار في الثيم.
- **اختبارات جديدة:** في `test/localization_developer_test.dart` اختبار تطبيق الخط وشكل البطاقة على `AppTheme.themed` واختبار واجهة لتغيير الخط وشكل البطاقات واللون الجاهز وفتح اللون المخصص وتطبيقه واختيار نغمة الإشعارات؛ الإجمالي الآن **63 اختبارًا**.

### تغيّر
- `pubspec.yaml`: رفع الإصدار إلى `1.9.0+14` وإضافة `assets/sounds/` كمجلد أصول كامل.
- `lib/core/theme.dart`: `light()` و`themed()` يقبلان `fontFamily` و`cardRadius`، وإزالة `const` من أنماط النصوص التي تستخدم الخط الديناميكي.
- `lib/app.dart`: تمرير الخط المختار ونصف قطر البطاقات إلى الثيم.
- `lib/core/appearance_controller.dart`: إضافة `fontFamilyOptions`/`fontFamilyProvider`/`setFontFamily` و`cardRadiusOptions`/`cardRadiusProvider`/`setCardRadius` وتوسيع `accentOptions` إلى 12 لونًا وقبول أي لون مخزن في `accentColorProvider` وإعادة تعيين الخط والشكل في `resetAppearance`.
- `lib/core/sound_controller.dart`: إضافة النغمات الجديدة إلى `soundOptions`.
- `lib/services/notification_service.dart`: إضافة `previewSound`.
- `README.md` و`AGENTS.md` و`RUN_APP.md`: تحديث الإصدار 1.9.0+14 والتوثيق بمزايا النغمات والتخصيص وحزم سطح المكتب.
- تحديث نسخ Android/Linux وiOS source وحزم Windows/macOS desktop source في `releases/` وحذف الإصدارات القديمة وتحديث `releases/latest/`.

### ملاحظات
- `flutter analyze`: لا أخطاء أو تحذيرات (ملاحظات إهمال SDK فقط).
- `flutter test`: **63 اختبارًا ناجحًا**.
- **المنصات:** Android APK مبني، Linux bundle مبني، iOS source zip محدث (IPA يحتاج macOS/Xcode)، وWindows/macOS desktop source zips جاهزة للبناء على أنظمتها (لا يمكن بناء `.exe`/`.app` على Linux).
- **التنظيف:** حُذفت الإصدارات القديمة من `releases/android` و`releases/ios` و`releases/linux` و`releases/latest` و`build/app/outputs/flutter-apk`، وأبقي فقط إصدار `1.9.0+14`.

---

## [1.8.0+12] — 2026-12-19 — working tree

### أُضيف
- **نظام إشعارات كامل:** `AppNotification` يدعم `route` و`readBy` وإشعارات لكل مستخدم على حدة، و`MockData.notifications` بسبعة إشعارات أولية موزعة على الأدوار.
- **إشعارات النظام:** `NotificationService` يعيد كتابته ليهيئ `flutter_local_notifications` على Android/iOS/macOS/Linux، يطلب الصلاحيات، ينشئ قنوات Android لكل نوع/نغمة مع صوت `tone_*`، يدعم فتح التطبيق من إشعار عند الإقلاع (`getNotificationAppLaunchDetails`)، ويربط النقر بمسار الصفحة.
- **مركز الإشعارات:** صفحة `/notifications` جديدة بفلاتر (الكل/غير المقروءة/التصنيفات)، عدّاد غير المقروء، زر إرسال إشعار تجريبي، تعليم الكل كمقروء، مسح إشعارات الحساب فقط، سحب `Dismissible` للحذف، تعليم إشعار واحد كمقروء، وفتح الصفحة المرتبطة عند النقر.
- **إعدادات الإشعارات:** `lib/core/notification_settings.dart` ومفتاح **إشعارات النظام** في صفحة المظهر مع حفظ `notifications.enabled` وإلغاء الإشعارات عند الإيقاف.
- **مسارات الإشعارات:** كل أحداث `notify` في `AppController` (امتحانات، حلول، درجات، ملازم، مدفوعات، أخبار، تذاكر، مستخدمون، ميتنجات، جدول، محاضرات، مشاريع، كويزات) تحمل مسار الصفحة المناسبة.
- **اختيار الموديل المجاني في إعدادات كي:** قائمة «الموديل المجاني» تعرض Wikimedia Qwen وFree AI (apiaifree) وFLM وPollinations، مع حفظ الرابط/الموديل المختار.
- **اختبارات جديدة `test/notifications_router_test.dart`:** ثبات نسخة `GoRouter` مع تغير حالة التطبيق، حفظ `route`/`readBy` في JSON، قراءة الإشعارات لكل مستخدم، استهداف الأدوار، الحذف/المسح لحساب واحد دون الآخر، والإشعارات الأولية لكل دور، وبقاء `AiAssistantPage` حيًا أثناء تحديث الرسائل/الإشعارات.

### تغيّر
- `lib/routing/router.dart`: إصلاح جذري لمشكلة «إعادة التحميل/الفتح من جديد»؛ `routerProvider` لم يعد يراقب كامل `appProvider` بل `_AuthRefreshNotifier` + `refreshListenable` مع الاستماع لتغير هوية المستخدم فقط، والـ redirect يقرأ الحالة الحالية بـ `ref.read`. إرسال رسالة/إشعار/تنزيل لم يعد يعيد إنشاء الراوتر أو الصفحة.
- `lib/ui/splash/splash_page.dart`: لا ينتقل المؤقت إذا غيّر إشعارٌ أو مسارٌ الصفحة الحالية عن `/splash` (يمنع إشعار الفتح من إعادة التوجيه للداشبورد).
- `lib/ui/features/admin_pages.dart`: إعادة تصميم بطاقات صفحة الأشخاص لتكون متجاوبة؛ على الموبايل (<520px) بيانات المستخدم بعرض كامل (اسم/بريد/شارات الدور والفرع والقسم والرقم الأكاديمي) وصف أزرار الإجراءات أسفلها بدل انضغاط النص عموديًا، مع الحفاظ على نسخ البريد/الرقم وقائمة الدور والإيقاف والصلاحيات.
- `lib/services/ai_service.dart` و`lib/core/config.dart` و`lib/ui/ai/ai_assistant_page.dart`: الموديلات المجانية المرتبة Wikimedia Qwen ثم Free AI ثم FLM ثم Pollinations (مع `chatUrl` لـ Pollinations)، هيدرز `User-Agent`/`Accept`، تجربة الموديل المختار أولاً ثم سباق بقية المزودات بالتوازي عبر `Completer`، وحفظ رابط/موديل الموديل المجاني عند الحفظ.
- `lib/core/ai_settings.dart`: الأجهزة القديمة المحفوظة على مزود يحتاج مفتاحًا بدون مفتاح تتحول تلقائيًا إلى المزود المجاني `free`.
- `lib/services/notification_service.dart` و`lib/app.dart` و`lib/main.dart`: جسر فتح مسارات الإشعارات (`attachRouteHandler` + فحص `Tables.canOpen`) وتهيئة الإشعارات وطلب الصلاحية عند بدء التشغيل.
- `lib/core/translations.dart`: إضافة ترجمات إنجليزية لكل نصوص الإشعارات الجديدة والرسائل التجريبية ومفتاح الإشعارات وموديل كي المجاني.
- `pubspec.yaml` و`lib/core/config.dart` و`README.md` و`AGENTS.md` و`RUN_APP.md`: رفع الإصدار إلى `1.8.0+12` وتحديث التوثيق والمخرجات.

### أُصلح
- صفحة الأشخاص على الموبايل: اختفاء انضغاط الاسم/البريد إلى حروف عمودية وتكدس الأزرار بجانب النص.
- إعادة تحميل/فتح الصفحة من جديد عند إرسال رسالة للمساعد أو تحديث حالة/تنزيل: `GoRouter` يبقى ثابتًا والصفحة تحتفظ بحالتها (اختبار `assistant stays mounted...`).
- المساعد كي: رد حقيقي من موديل مجاني دون مفتاح (تم التحقق الحي برد عربي من Wikimedia Qwen في ~2 ثانية)، مع Fallback متوازٍ عند تعطل المزود المفضل، وعدم بقاء الجهاز عالقًا على مزود بدون مفتاح.
- ظهور الإشعارات الأولية بالإنجليزية في الوضع الإنجليزي، وعدم عودة الإشعارات المحذوفة بعد المسح (`seedEmpty: false` لقراءة الإشعارات).

### ملاحظات
- **الاختبارات:** `flutter test` → **61 اختبارًا ناجحًا**. `flutter analyze`: لا أخطاء ولا تحذيرات (ملاحظات إهمال SDK فقط).
- **نسخة APK وLinux وiOS:** يُعاد بناؤها وتحديث `releases/latest/` بالنسخة `1.8.0+12`.
- **التوقيع:** APK موقّع debug تلقائيًا؛ iOS يحتاج macOS + Xcode لعمل Archive/IPA.

---

## [1.7.0+11] — 2026-12-19 — working tree

### أُضيف
- **هوية CIC والأيقونة:** مصادر SVG في `docs/branding/` (`icon.svg`, `emblem.svg`, `foreground.svg`, `logo_wide.svg`) ونسخ PNG في `assets/images/` (`cic_icon.png`, `cic_emblem.png`, `cic_logo_wide.png`) ومعاينات `docs/images/app_icon.png` و`docs/images/logo_wide.png`: دائرة بيضاء بداخلها ورقة قيقب حمراء وحروف CIC سوداء على خلفية داكنة.
- **أيقونات كل المنصات:** `tool/generate_brand_icons.py` (Pillow) يولّد أيقونات Android لكل الكثافات + `mipmap-anydpi-v26/ic_launcher.xml` الأيقونة التكيفية + `ic_launcher_foreground.png`، أيقونات iOS `AppIcon.appiconset` بكل المقاسات، صور `LaunchImage*.png`، أيقونات macOS، و`windows/runner/resources/app_icon.ico` متعدد المقاسات.
- **شاشات إطلاق أصلية:** Android `values/colors.xml` + `drawable/launch_background.xml` + `drawable-nodpi/launch_logo.png` + تحديث `values/styles.xml` و`values-night/styles.xml` وإضافة `values-v31/styles.xml` لخلفية `#0A0E15` وشعار CIC في المنتصف؛ iOS `LaunchScreen.storyboard` بخلفية داكنة وصورة LaunchImage جديدة.
- **شاشة بداية Flutter جديدة كليًا:** `lib/ui/splash/splash_page.dart` — شعار CIC يظهر بحركة elastic scale ودوران خفيف مع حلقات مدارية متحركة ونبض ضوئي أحمر/ذهبي ونجوم متلألئة، ثم عنوان «My CIC» وخط ذهبي وسطر الكلية و«THE FUTURE IS YOURS» وشريط تقدم، ومدة العرض `3.2s` قبل الانتقال إلى `/dashboard` أو `/login`. يدعم الوضع العربي والإنجليزي ويتجاوب مع الشاشات الصغيرة.
- **شعار في صفحة الدخول:** `lib/ui/auth/login_page.dart` يستخدم `cic_emblem.png` بدل الأيقونة العامة.
- **اختبار `test/splash_test.dart`:** يتحقق من ظهور الشعار والعنوان والنصوص وشريط التقدم وعدم وجود أخطاء تخطيط/تسريب مؤقت على شاشة 320×640.
- **حزمة مصدر iOS:** `releases/ios/MyCIC-ios-source-v1.7.0+11.zip` ونسخة `MyCIC-ios-source.zip` تشمل `ios/` (بالأيقونات وLaunchScreen الجديدة) و`lib/` و`assets/` و`pubspec.*` وخطوات بناء iOS في README/RUN_APP.

### تغيّر
- `README.md`: إعادة كتابة الملف بالكامل باللغة الإنجليزية (Markdown) مع صور حقيقية محدثة للمشروع (`docs/images/splash.png`, `login.png`, `dashboard.png`, `schedule.png`, `ai-assistant.png`, `appearance.png`, `developer.png`) وجدول الأدوار والأدوات والتقنيات وطريقة التثبيت والبناء ومخرجات الإصدار.
- `docs/images/`: استبدال الصور القديمة (التي كانت تعرض مربعات خطوط) بلقطات حقيقية من شجرة واجهات Flutter بالوضع الإنجليزي وبخطوط Amiri/Almarai وأيقونات Material وفهرس `docs/images/app_icon.png` و`logo_wide.png`.
- `lib/ui/ai/ai_assistant_page.dart`: استخدام أيقونات Material في عنوان المساعد وشرائح الشخصيات بدلاً من رموز الإيموجي لضمان ظهور موحد على كل المنصات.
- `lib/ui/settings/appearance_page.dart`: تحسين شرائح اختيار اللغة (إزالة تداخل علامة الاختيار مع الحرف/الأيقونة).
- `lib/ui/home/dashboard_page.dart`: السماح لسطر الترحيب بالالتفاف على سطرين بدلاً من اقتطاع اسم المستخدم.
- `lib/core/translations.dart`: تصحيح صياغة «Ki» في الترجمات الإنجليزية (`كي`, `كي ✨`, `تحدث إلى كي`, ورسائل الصوت).
- `pubspec.yaml`: رفع الإصدار إلى `1.7.0+11` وإضافة مجلد `assets/images/` كأصول.
- `lib/core/config.dart`: `AppVersion = '1.7.0+11'`.
- `lib/ui/features/student_pages.dart`: نقل شريحة الفرع إلى صف الشرائح وإتاحة التفاف/اختصار نص الوقت داخل بطاقة الجدول لمنع التجاوز على شاشات 320px ومع تكبير الخط.
- `README.md` و`RUN_APP.md` و`AGENTS.md`: تحديث الإصدار ومزايا الهوية والأيقونة وشاشة البداية وتعليمات بناء iOS وحزمة المصدر والمخرجات النهائية.

### أُصلح
- تجاوز RenderFlex في بطاقة الجدول الأسبوعي على الهواتف (320×640 و360×800) ومع خط 115% بعد إعادة تنظيم الشرائح.
- تجاوز اختبارات التجاوب الناتج عن اختلاف بيانات الجدول حسب اليوم/التاريخ.

### ملاحظات
- **الاختبارات:** `flutter test` → **57 اختبارًا ناجحًا** (منها `splash_test.dart` وتدقيق 38 صفحة بالإنجليزية). `flutter analyze`: لا أخطاء ولا تحذيرات (53 ملاحظة إهمال SDK فقط).
- **البناء النهائي:** `flutter build apk --release` ناجح (**76.3MB**) بعد إعادة بناء splash والأيقونات، و`./build_app.sh linux` ناجح، وتم تحديث `releases/android/` و`releases/linux/`.
- **iOS:** لا يمكن إنشاء IPA على Linux؛ الحزمة الجاهزة للنقل إلى macOS/Xcode هي `releases/ios/MyCIC-ios-source-v1.7.0+11.zip`. المطلوب على Mac: `flutter pub get` ثم `flutter build ios --release --no-codesign` ثم فتح `ios/Runner.xcworkspace` وضبط Team والتوقيع لعمل Archive/IPA.
- **التوقيع:** APK موقّع debug تلقائيًا لعدم وجود `android/key.properties`؛ للنشر الرسمي أضف keystore خاصًا بك.
- **بيئة البناء:** استُخدم JDK 17 في `/home/islam/.local/share/jdks/jdk-17.0.21.1+2` وAndroid SDK 36/build-tools 36.0.0/NDK 28.2.13676358 على المضيف عبر `flatpak-spawn --host`.

---

## [1.6.0+10] — 2026-12-19 — working tree

### أُضيف
- **صفحة المطور `/developer`** في `lib/ui/settings/developer_page.dart`: بطاقة تعريفية بصور المطور `assets/images/islam_hamdy.jpg` (مضافة إلى `pubspec.yaml`) واسم **مهندس اسلام حمدى / Eng. Islam Hamdy**، نبذة، وأزرار/بطاقات تواصل تفتح الروابط خارجيًا عبر `url_launcher` مع نسخ الهاتف والبريد: الهاتف/واتساب `01127782279`، البريد `islam.124.hamdy@gmail.com`، الموقع الشخصي، GitHub، LinkedIn، Facebook، Instagram. الصفحة متاحة من الملف الشخصي، صفحة المظهر، القائمة الجانبية، وقائمة «المزيد».
- **تعريب كامل للواجهة**: إضافة أكثر من 1260 مفتاح ترجمة إنجليزية في `lib/core/translations.dart` مع `_dynamicEn` (أنماط regex للجمل ذات القيم المتغيرة)، وترجمة تلقائية لتسميات الـ enums في `lib/core/enums.dart` و`lib/data/models.dart` (`AppRole`, `Branch`, حالات الدفع/الامتحان/التذاكر/الحضور/المشاريع/الأصول/السكن/الإشعارات/الميتنجات/أنواع المحاضرات/أنواع المواد).
- **مبدّل اللغة**: زر في صفحة تسجيل الدخول (`lib/ui/auth/login_page.dart`)، قسم «اللغة» في صفحة المظهر (`lib/ui/settings/appearance_page.dart`)، وأيقونة/عنصر في شريط التطبيق وقائمة «المزيد»؛ الاختيار يُحفظ في `ci_locale` ويتغير اتجاه RTL/LTR فورًا.
- **اختبارات جديدة**: `test/localization_developer_test.dart` (تبديل اللغة، تغطية الترجمة والأنماط الديناميكية، ترجمة `AppTextField`، صفحة المطور بالصور والروابط، تبديل اللغة والوضع الداكن من صفحة المظهر) و`test/localization_pages_test.dart` (تدقيق 38 صفحة بالإنجليزية للتأكد من عدم وجود نصوص غير مترجمة).
- **بناء Linux للنشر**: دعم هدف `linux` في `build_app.sh` لنسخ `bundle` إلى `releases/linux/MyCIC-linux-x64/` وضغطه في `MyCIC-linux-x64-v1.6.0+10.tar.gz`.
- تحديث Gradle wrapper إلى `9.5.0` وAndroid Gradle Plugin إلى `9.1.1` في `android/gradle/wrapper/gradle-wrapper.properties` و`android/settings.gradle.kts`.

### تغيّر
- `lib/ui/common/widgets.dart`: `AppTextField` يترجم `label` و`hint` عبر `tx`؛ شريط التنقل و`AppText` يترجمان النصوص الديناميكية.
- `lib/ui/common/shell.dart` و`lib/ui/home/profile_page.dart`: إضافة مسار `/developer` وروابط سريعة «المظهر واللغة» و«مهندس اسلام حمدى» في الملف الشخصي، وعناصر قائمة المطور واللغة.
- `lib/core/config.dart`: `AppConfig.currency` و`money()` يعرضان `EGP` في الوضع الإنجليزي و`ج.م` في العربي؛ تحديث `appVersion` إلى `1.6.0+10`.
- `lib/core/system_tables.dart`: المسارات `/developer` و`/appearance` و`/profile` و`/notifications` متاحة دائمًا للمستخدمين المسجلين.
- `lib/routing/router.dart`: تسجيل مسار `/developer`.
- `lib/ui/common/attendance_charts.dart` و`lib/ui/common/finance_charts.dart` و`lib/ui/features/progress_page.dart` و`lib/ui/features/attendance_page.dart` و`lib/services/progress_analytics_service.dart`: ترجمة تسميات الرسوم والوحدات والتصنيفات وعناوين الإنجاز.
- `lib/ui/features/student_pages.dart` و`lib/ui/features/live_pages.dart` و`lib/ui/features/groups_page.dart` و`lib/ui/features/progress_analytics_page.dart` و`lib/ui/features/technical_pages.dart`: ترجمة أسماء المواد/المشاريع ووصف المحاضرات ورسائل التذاكر عبر `tx`.
- `lib/data/models.dart`: `AppUser.initials` تستخدم `nameEn` في الوضع الإنجليزي.
- `lib/ui/features/academic_generator_page.dart` و`lib/ui/features/groups_page.dart` و`lib/ui/features/operations_page.dart` و`lib/ui/features/technical_pages.dart` وملفات صفحات أخرى: ترجمة عناوين تبويبات `Tab` وأي `labelText`/`hintText`/`tooltip` عربي عبر `tx`.
- `lib/ui/features/operations_page.dart` و`lib/ui/home/dashboard_page.dart`: استخدام `tx('ج.م')` و`tx('من')` و`AppConfig.currency` لتفادي خلط العربية والإنجليزية داخل الجمل.
- `README.md` و`RUN_APP.md` و`AGENTS.md`: تحديث الإصدار والمزايا وخطوات البناء للنشر والتوقيع الاختياري ودليل المطور.
- `pubspec.yaml`: رفع الإصدار إلى `1.6.0+10` وإضافة `assets/images/islam_hamdy.jpg`.

### أُصلح
- إزالة أنماط ترجمة ديناميكية خاطئة (مثل نمط حرف «د» المنفرد ونمط «من») كانت تُفسد كلمات عربية داخل الجمل الإنجليزية، وفصل خرائط الترجمة `_en` و`_dynamicEn` بشكل صحيح.
- ترجمة الرسائل الديناميكية المتضمنة تسميات حالات/فروع/أدوار كانت تظهر مختلطة (مثل «منشور · 3 Question») عبر تعريب getters الخاصة بـ enums.
- إظهار عناوين `Tab` و`tooltip` ونصوص `InputDecoration` بالإنجليزية بدل بقائها عربية.
- إصلاح `AppConfig.money` الذي كان يطبع «ج.م» داخل الواجهة الإنجليزية.
- تحديث إعدادات Android لتتوافق مع Flutter 3.50.3 (Gradle 9.5.0 وAGP 9.1.1) وبناء APK بنجاح.

### ملاحظات
- **الاختبارات:** `flutter test` → **56 اختبارًا ناجحًا** (منها تدقيق 38 صفحة إنجليزية وتجاوب 320×640 حتى 1440×900 مع خط 115%). `flutter analyze`: لا أخطاء ولا تحذيرات (فقط ملاحظات إهمال SDK).
- **البناء:** `flutter build linux --release` ناجح، و`flutter build apk --release` ناجح (حوالي 75.7MB) بعد تثبيت Android SDK 36 وbuild-tools 36.0.0 وNDK 28.2.13676358 وJDK 17 على المضيف.
- **التوقيع:** APK الحالي موقّع بمفتاح debug تلقائيًا؛ للنشر على Google Play أنشئ keystore خاصًا وأضف `android/key.properties` (مستثنى من Git).
- **بيئة Flatpak:** أدوات Flutter/Android تعمل على المضيف عبر `flatpak-spawn --host` وJDK 17 في `/home/islam/.local/share/jdks/jdk-17.0.21.1+2`؛ لا تُضف مسارات أو أسرار خاصة بالجهاز إلى الكود.
- **المخرجات:** `releases/android/MyCIC-release.apk` و`releases/android/MyCIC-release-v1.6.0+10.apk` و`releases/linux/MyCIC-linux-x64/` و`releases/linux/MyCIC-linux-x64-v1.6.0+10.tar.gz`.

---

## [1.5.0+9] — 2026-12-18 — working tree

### أُضيف
- `lib/core/system_tables.dart`: كتالوج `SystemTable` / `SystemTableSection` (28 جدولاً/وحدة نظام مع التسمية والأيقونة والمسار وجداول التخزين المحلية)، و`Tables` لدوال التطبيع والافتراضيات (`defaultsForRole` / `effective` / `canAccess` / `groupTableIds` / `canOpen`) وترجمة الأسماء لإنجليزية.
- `lib/data/models.dart`: حقول `tableIds` و`tables` في `AppUser` وحقل `tableIds` في `PermissionGroup` مع دعم كامل في `toJson`/`fromJson`/`copyWith`.
- `lib/ui/common/table_selector.dart`: `SystemTableSelector` اختيار مجمّع للجداول والوحدات حسب الأقسام (تحديد/إلغاء قسم، تحديد الكل/مسح) و`SystemTableChips` لعرض ملخص الجداول الممنوحة.
- `lib/ui/features/admin_pages.dart`: نافذة إضافة مستخدم جديدة تشمل كلمة المرور (إدخال يدوي أو توليد آمن) والمجموعات والصلاحيات المباشرة والجداول/الوحدات.
- `test/system_tables_test.dart`: 8 اختبارات لكتالوج الجداول، تخزين JSON، فتح الأدمن لكل الوحدات، تقييد الجداول الصريحة، جداول المجموعات، الوضع المجاني للمساعد والرجوع المحلي، واختيار الجداول من واجهة إنشاء الحسابات.
- مزود ذكاء اصطناعي مجاني افتراضي بدون مفتاح (`free`) مع نقاط مجانية متعددة واستدعاء تلقائي، مزود `local` للوضع المحلي، وزر **اختبار الاتصال** ورسائل أخطاء عربية واضحة.
- توقيع Android اختياري عبر `android/key.properties` (مستثنى من Git) مع الرجوع لتوقيع debug عند غيابه.

### تغيّر
- `lib/services/ai_service.dart`: إضافة `provider`/`error`/`fallback` إلى `AiReply`، و`testConnection`، و`_askFree` لتجربة عدة نقاط مجانية بالترتيب، وتنظيف `thinking` من الردود، وتمرير المزود من الواجهة.
- `lib/ui/ai/ai_assistant_page.dart`: شاشة `_AiSettingsSheet` ديناميكية حسب المزود (إخفاء الحقول غير المطلوبة للمجاني/المحلي، وإظهارها لمزودات المفاتيح)، شريط حالة ديناميكي، ورسائل تنبيه عند غياب المفتاح أو الرجوع للرد المحلي.
- `lib/state/app_controller.dart` و`lib/routing/router.dart` و`lib/ui/common/shell.dart`: دمج الجداول/الوحدات في الحسابات والمجموعات، وتحديث الصلاحيات الفعلية والتنقل بناءً على الجداول المختصرة.
- `lib/ui/features/permissions_page.dart`: اختيار الجداول/الوحدات عند إنشاء أو تعديل مجموعة صلاحيات وعند تخصيص مستخدم، وملخص إحصائي للجداول.
- `lib/core/theme.dart` وواجهات الصفحات المشتركة: تحديث الألوان والبطاقات والواجهة والوضع الداكن والتجاوب لكل المقاسات (320×640 حتى 1440×900) بتخطيط متجاوب في الشِل والصفحات.
- `pubspec.yaml` و`lib/core/config.dart` و`README.md`: ترقية الإصدار من `1.4.0+8` إلى `1.5.0+9` وتحديث التوثيق.
- `RUN_APP.md` و`build_app.sh`/`run_app.*`: توضيح سكربتات البناء والتشغيل والتوقيع الاختياري.

### أُصلح
- الرجوع إلى الرد المحلي دائماً عند فشل الاتصال أو انتهاء المهلة أو تجاوز الحد المجاني بدلاً من ترك واجهة المساعد صامتة.
- تحديث `ai.base_url` و`ai.model` بعد تغيير المزود ثم حفظ المفاتيح بدون فقدان قيم المزود الجديد.
- منع فتح صفحات إدارية/أكاديمية عبر صلاحيات مباشرة عندما يكون الأدمن قد حدد للحساب جداول صريحة.

### ملاحظات
- لا تُخزَّن مفاتيح API أو أسرار داخل المستودع؛ كلمات المرور تُحفظ بملح عشوائي وSHA-256 فقط.
- جميع الاختبارات (50 اختبارًا) و`flutter analyze` بدون أخطاء أو تحذيرات.

---

## [1.4.0+8] — 2026-12-18 — working tree

### أُضيف
- `lib/services/auth_service.dart`: خدمة مصادقة محلية — تخزين كلمات المرور كبصمة SHA-256 مع ملح عشوائي (`dart:math` + `crypto`)، التحقق الثابت الزمن، ترحيل الحسابات القديمة تلقائيًا إلى كلمات مرور مُجزَّأة، إنشاء كلمة مرور مؤقتة عند إضافة الحسابات، والتحقق من قوة كلمة المرور.
- `lib/services/student_attendance_service.dart`: `StudentAttendanceSummary` و`StudentAttendanceAnalytics` لحساب نسبة الحضور (يشمل المتأخر) ونسبة الغياب من سجلات حضور الطالب.
- `lib/data/models.dart`:
  - حقول جديدة في `AppUser`: `passwordHash`، `passwordSalt`، `passwordUpdatedAt`، `mustChangePassword`، `permissionGroupIds`، `permissions`، `directPermissions`، `deniedPermissions` مع دعم كامل في `toJson`/`fromJson`/`copyWith`.
  - نماذج جديدة: `PermissionGroup` (مجموعة صلاحيات قابلة لإعادة الاستخدام)، `Enrollment` (تسجيل طالب في مادة)، `StudentAttendance` (سجل حضور طالب في مادة)، و`AuditLogEntry` (سجل نشاط).
- `lib/data/mock_data.dart`: 5 مجموعات صلاحيات جاهزة، 14 تسجيلًا في المواد، سجلات حضور للطلاب، وسجل نشاط ابتدائي.
- `lib/core/permissions.dart`: توسيع `Permission` إلى 22 صلاحية مصنفة في 6 فئات (`PermissionCategory`) مع تسميات ووصف عربي، ودوال `defaultsForRole` و`effective` و`fromGroups` و`names`.
- `lib/ui/features/permissions_page.dart` (مسار `/permissions`): صفحة الأدوار والصلاحيات للأدمن بثلاثة تبويبات — مجموعات الصلاحيات (إنشاء/تعديل/حذف مع تحديد الصلاحيات حسب الفئة)، المستخدمون (بحث، عرض المجموعات والصلاحيات المباشرة والممنوعة، فتح لوحة تخصيص الصلاحيات بالمنح المباشر والمنع الصريح، وإعادة تعيين كلمة المرور)، وسجل النشاط.
- `lib/ui/features/doctor_students_page.dart` (مسار `/doctor-students`): صفحة «طلابي» للدكتور — تعرض الطلاب المسجلين في مواده فقط مع تصفية بالمادة وبحث، بطاقات ملخصة لنسب التطور والحضور والغياب وتنبيه الطلاب الذين يحتاجون متابعة، ولوحة تفاصيل للطالب تضم مؤشرات التطور والرسوم البيانية وأحدث الدرجات والكويزات وتوزيع الحضور وسجل الحضور. تدعم تسجيل/إلغاء تسجيل الطلاب وتسجيل/تعديل/حذف سجلات الحضور لمن يملك الصلاحية.
- `lib/ui/home/profile_page.dart`: بطاقة «كلمة المرور والأمان» لتغيير كلمة المرور مع عرض تاريخ آخر تحديث وتنبيه عند وجود كلمة مرور مؤقتة.
- `lib/ui/auth/login_page.dart`: عرض حساب الإدارة `admin@ci.edu.eg` وكلمة المرور الافتراضية `123456` في تلميح صفحة الدخول.
- `pubspec.yaml`: إضافة الاعتماد المباشر `crypto: ^3.0.6`.
- `test/widget_test.dart`: 9 اختبارات جديدة (إجمالي 32) تغطي تجزئة كلمات المرور والتحقق، ترحيل الحسابات القديمة، إنشاء حسابات بكلمات مرور مجزأة، تغيير كلمة المرور، مجموعات الصلاحيات والمنح والمنع، منع الطلاب من تعديل الصلاحيات، حسابات تحليلات حضور الطلاب، وصفحتي الصلاحيات وطلابي.

### تغيّر
- `lib/state/app_controller.dart`:
  - إضافة `permissionGroups` و`enrollments` و`studentAttendance` و`auditLog` إلى `AppState` مع التخزين المحلي والتحميل والترحيل.
  - `login` يتحقق عبر `AuthService.verify` بدل مقارنة نصية، ويرحّل الحسابات القديمة عند أول دخول.
  - `changePassword` و`resetPassword` مع التحقق من الصلاحية وتسجيل الحدث.
  - `setUserPermissions` و`savePermissionGroup` و`deletePermissionGroup` مع إعادة حساب الصلاحيات الفعلية لكل المستخدمين (`_syncPermissions`) وحماية دور الأدمن بامتلاكه كل الصلاحيات.
  - `addUser` و`addUsers`: إنشاء كلمة مرور افتراضية مجزأة وإلزام المستخدم بتغييرها (`mustChangePassword`)، ومزامنة الصلاحيات.
  - `updateUser`: الحفاظ على بيانات الاعتماد والصلاحيات والرقم الأكاديمي.
  - إضافة/إلغاء التسجيل في المواد، وإضافة/تعديل/حذف حضور الطلاب، وتسجيل الأحداث الإدارية في `auditLog`.
- `lib/routing/router.dart`: إضافة المسارين `/permissions` و`/doctor-students`، وتحديث `_allowed` ليقبل `AppUser` ويفتح المسارات الإضافية عند منح الصلاحية المناسبة.
- `lib/ui/common/shell.dart`: إضافة عناصر تنقل «الصلاحيات» للأدمن و«طلابي» للدكتور و«متابعة الطلاب» للأدمن، مع إظهار العناصر المشروطة بالصلاحيات فقط.
- `lib/ui/features/admin_pages.dart`: زر للانتقال إلى صفحة الصلاحيات في رأس قائمة المستخدمين، وخيار «الصلاحيات وكلمة المرور» في قائمة كل مستخدم.
- `pubspec.yaml` و`README.md` و`AGENTS.md` و`lib/core/config.dart`: رفع الإصدار إلى `1.4.0+8` وتحديث التوثيق وعدد الاختبارات.

### ملاحظات
- `flutter analyze`: لا توجد أخطاء أو تحذيرات جديدة (بقيت ملاحظات `deprecated_member_use` القديمة الخاصة بـ `package:flutter/material.dart`).
- `flutter test`: 32 اختبارًا ناجحًا بالكامل.
- الرقم الأكاديمي ما زال ثابتًا وغير قابل للتعديل، والطلاب لا يستطيعون تعديل الجدول أو الصلاحيات أو البيانات الإدارية.
- لا مفاتيح API مكتوبة في الكود؛ كلمات المرور تُخزَّن محليًا كبصمات مجزأة فقط.

---

## [1.3.0+7] — 2026-12-18

### أُضيف
- `run_app.sh` — سكربت تشغيل موحّد لأي منصة (Android / Windows / macOS / Linux / iOS / Web) مع اكتشاف Flutter تلقائيًا وتحديث الحزم قبل التشغيل.
- `run_app.command` — قائمة تشغيل بنقرة مزدوجة على macOS (macOS / Android / iOS / Web / بناء APK / بناء macOS).
- `run_app.bat` — قائمة تشغيل بنقرة مزدوجة على Windows (Windows / Android / Web / بناء APK / بناء Windows).
- `build_app.sh` و`build_app.bat` — بناء نسخ Release لأندرويد وويندوز وماك وiOS ونسخ الناتج إلى مجلد `releases/`.
- `RUN_APP.md` — دليل عربي كامل للتشغيل والبناء ومتطلبات كل منصة وحل المشاكل الشائعة.
- أيقونة/شعار محسّن في الواجهة: شريط ترويسة جديد للأقسام (`PageHeader` بأيقونة)، رأس لوحة تحكم محسّن مع التاريخ والأدوار، وبطاقة مساعد ذكي جديدة.
- إعدادات ترجمة إنجليزية جديدة للنصوص المضافة (`المزيد`، `جميع الأقسام`، `اختر الدور`، إظهار/إخفاء كلمة المرور).
- `AppConfig.appVersion` لعرض رقم الإصدار في الملف الشخصي.
- `CHANGELOG.md` (سجل التغييرات) و`AGENTS.md` (تعليمات OpenCode لقراءة السجل وتحديثه مع كل تغيير) — أُضيفا ضمن توثيق المشروع.

### تغيّر
- **الألوان والثيم (`lib/core/theme.dart`)**: لوحة ألوان محدّثة (كحلي/أزرق/تركوازي/ذهبي) مع خلفيات أفتح وأنقى، بطاقات بحدود ناعمة بدون ظلال ثقيلة، أزرار وحقول إدخال وقوائم منبثقة وشرائح حالة وأشرطة تنقل وتنبيهات (SnackBar) بتصميم موحّد، ودعم كامل ومتناسق للوضع الداكن.
- **الهيكل والتنقل (`lib/ui/common/shell.dart`)**:
  - شريط سفلي ذكي على الموبايل: أول 4 أقسام + زر «المزيد» يفتح قائمة سفلية بكل الأقسام (بدل حشر 9-12 قسمًا في شريط واحد).
  - تجميع أزرار الشريط العلوي على الشاشات الضغيرة داخل قائمة منسدلة (الملف الشخصي، قاعدة البيانات، المظهر، اللغة، تسجيل الخروج).
  - تحسين شريط التنقل الجانبي على الشاشات الكبيرة (حاوية بحواف دائرية وحد ناعم ومؤشر أوضح).
- **لوحة التحكم (`lib/ui/home/dashboard_page.dart`)**:
  - شبكة الإحصائيات أصبحت متجاوبة: عمودان على الموبايل و4 أعمدة على الشاشات الكبيرة (بدل 4 أعمدة مضغوطة دائمًا).
  - إعادة تصميم البطاقة الترحيبية والاختصارات السريعة وبطاقات القوائم والألوان المتوافقة مع الوضع الداكن.
  - إزالة الألوان الفاتحة الثابتة (`0xFFF3EDFF` و`0xFFFDECEC`) واستبدالها بألوان مشتقة من الثيم.
- **العناصر المشتركة (`lib/ui/common/widgets.dart`)**: تصميم جديد لـ `PageHeader` و`SectionTitle` و`StatCard` و`StatusChip` و`InfoRow` و`EmptyView` و`AppTextField` (يدعم أيقونة أمامية و`onSubmitted`)، وتأكيدات أوسع (`confirmAction`) مع خيار خطر ورسائل SnackBar بأيقونة.
- **تسجيل الدخول (`lib/ui/auth/login_page.dart`)**: خلفية متدرجة محدّثة بطبقة شبكة خفيفة، لوحة علامة تجارية أوضح، بطاقة دخول أنيقة مع اختيار الدور، أيقونات للحقول، إظهار/إخفاء كلمة المرور، إرسال بلوحة المفاتيح، وتنبيه خطأ أوضح.
- **الشاشات الداكنة**: إصلاح خلفيات بيضاء ثابتة في شرائح أيام الجدول ولوحات الجداول السفلية (`student_pages.dart`، `progress_analytics_page.dart`، `groups_page.dart`) لتعمل مع الوضع الداكن.
- **`lib/core/appearance_controller.dart`**: تحسين درجات تدرجات الخلفيات والأسطح والألوان الأساسية.
- **الملف الشخصي**: عرض الإصدار الصحيح من `AppConfig.appVersion`.
- **ويندوز**: تغيير عنوان نافذة سطح المكتب إلى `My CIC`.
- رفع الإصدار إلى `1.3.0+7` في `pubspec.yaml` و`README.md`.

### ملاحظات
- `flutter analyze`: لا توجد أخطاء أو تحذيرات جديدة (بقيت 42 ملاحظة info قديمة خاصة بتغيير `package:flutter/material.dart` في إصدار Flutter الأحدث فقط).
- `flutter test`: 23 اختبارًا ناجحًا بالكامل.
- سكربتات التشغيل والبناء لا تحتاج أي حزم إضافية؛ تحتاج فقط Flutter SDK.

---

## [1.2.0+6] — 2026-11-21 — Commit `be02182`
**رسالة الـ Commit:** `remove edite the number acadmy off student`

### أُضيف
- `lib/ui/home/profile_page.dart`: أزرار نسخ (Copy) للحساب الجامعي (البريد)، الهاتف، الرقم الأكاديمي، والكود مع رسالة تأكيد عند النسخ.
- `lib/ui/features/admin_pages.dart`: زرّان لنسخ الحساب الجامعي والرقم الأكاديمي بجوار بيانات كل مستخدم في قائمة المستخدمين.
- `ios/Runner/Info.plist`: أوصاف استخدام معرض الصور (`NSPhotoLibraryUsageDescription` و`NSPhotoLibraryAddUsageDescription`) لتوضيح إرفاق الصور والفيديو في محادثة «كي»، وتحديث وصف الميكروفون ليشمل التسجيل الصوتي.

### تغيّر
- رفع الإصدار من `1.2.0+4` إلى `1.2.0+6` في `pubspec.yaml` و`README.md`.
- `README.md`: توضيح أنه يمكن نسخ الرقم الأكاديمي والحساب الجامعي من ملف الطالب وقائمة الإدارة، مع بقاء الرقم الأكاديمي غير قابل للتعديل.

### ملاحظات
- الرقم الأكاديمي ما زال ثابتًا ومحميًا؛ التغيير هنا فقط إضافة إمكانية النسخ.

---

## [1.2.0+4] — 2026-11-21 — Commit `98e1c71`
**رسالة الـ Commit:** `create readme file`

### تغيّر
- رفع الإصدار من `1.2.0+3` إلى `1.2.0+4` في `pubspec.yaml` و`README.md`.
- `README.md`: إضافة فقرة توضح أن الرقم الأكاديمي الصادر من الجامعة غير قابل للتعديل: يُولَّد مرة واحدة عند إنشاء الحساب، ومحمي بختم سلامة محلي، وفريد بين كل المستخدمين، ويُستعاد تلقائيًا عند التلاعب بالبيانات المخزنة. وأُزيلت إمكانية تعديله من ملف الطالب، وإدارة المستخدمين، وحسابات الطلاب المستوردة.

### ملاحظات
- لا تغيير في منطق الكود في هذا الـ Commit.

---

## [1.2.0+3] — 2026-11-21 — Commit `262426a`
**رسالة الـ Commit:** `create readme file`

### أُضيف
- `README.md`: إعادة كتابة شاملة (نظرة عامة، المزايا، التقنيات والحِزم، بنية المشروع، التشغيل والبناء، الحسابات التجريبية، إعداد الذكاء الاصطناعي، صلاحيات أندرويد، التخزين والنسخ الاحتياطي، حالة الجودة).
- `docs/images/`: صور معاينة للتطبيق (`dashboard.png`، `schedule.png`، `ai-assistant.png`).
- `lib/services/academic_number_service.dart`: خدمة تثبيت الرقم الأكاديمي:
  - `lock` / `lockAll`: توليد الرقم الأكاديمي وتثبيته لكل مستخدم.
  - `numbers`: استخراج الأرقام الأكاديمية المستخدمة لضمان التفرد.
  - توليد أرقام طلاب بصيغة `CI-YYYY-NNNN`، وغير الطلاب بصيغة `CI-<كود الدور>-<المعرّف>`، مع معالجة التكرار بإضافة لاحقة أو زيادة العداد.
- `lib/data/models.dart`:
  - حقل `academicNumberSeal` في `AppUser`.
  - `AppUser.academicSeal(id, number)`: ختم سلامة محلي (FNV-1a) لحماية الرقم الأكاديمي من التعديل.
  - `AppUser.fallbackAcademicNumber(...)`: رقم بديل يُستعاد تلقائيًا عند غياب الرقم أو عدم تطابق الختم.
  - التحقق من الختم داخل `fromJson` واستعادة الرقم الأصلي عند التلاعب.
- `test/widget_test.dart`: إضافة اختبارات شاملة (الرقم الأكاديمي للمستخدمين القدامى، استعادة الرقم عند التلاعب، تفرد الأرقام، الجدول ومكوناته، الصلاحيات، الإعدادات، تحليلات التقدم، الحضور، واجهات الذكاء الاصطناعي والرسوم) — إجمالي 21 اختبارًا.

### تغيّر
- `lib/state/app_controller.dart`:
  - تثبيت أرقام كل المستخدمين والمستخدم الحالي عند تحميل الحالة (`build`).
  - `addUser` / `addUsers`: توليد الرقم الأكاديمي وتثبيته تلقائيًا عند الإضافة.
  - `updateUser`: الحفاظ على `studentCode` و`academicNumber` و`academicNumberSeal` من البيانات الأصلية حتى لا يُستبدل الرقم عبر أي تحديث للحساب.
- `lib/ui/features/admin_pages.dart`: إزالة خيار «تعديل الرقم الأكاديمي» ونافذة التعديل، وإزالة حقل إدخال الرقم من نافذة إضافة مستخدم، وعرض ملاحظة أن الرقم سيُولَّد تلقائيًا.
- `lib/ui/home/profile_page.dart`: إزالة إمكانية تعديل الرقم الأكاديمي من الملف الشخصي، وإظهار عبارة «رقم ثابت من الجامعة ولا يمكن تعديله».
- `lib/services/document_import_service.dart`: لم يعد يستورد `academicNumber` مباشرة؛ يُترك التوليد والتثبيت لخدمة الأرقام الأكاديمية.

### ملاحظات
- الرقم الأكاديمي أصبح مصدر حقيقة واحدًا غير قابل للتعديل، وأي محاولة تعديل مخزنة تُستعاد تلقائيًا.

---

## [1.2.0+3] — 2026-11-21 — Commit `8ba72b0`
**رسالة الـ Commit:** `desing my cic app verssion one`

### أُضيف
- النسخة الأولى الكاملة من تطبيق **My CIC — Canadian Institute Egypt** (Flutter) لجميع أدوار المعهد: طالب، دكتور، إدارة، مالي، تقني.
- `lib/core/`: الإعدادات (`config.dart`)، الأدوار والتصنيفات (`enums.dart`)، الصلاحيات (`permissions.dart`)، الثيم والألوان (`theme.dart`)، الترجمة العربية/الإنجليزية (`translations.dart`)، التحكم في المظهر والصوت واللغة (`appearance_controller.dart`، `sound_controller.dart`، `locale_controller.dart`)، والأنيميشن (`animations.dart`)، وإعدادات وهوية المساعد الذكي «كي» (`ai_settings.dart`، `ai_persona.dart`، `ai_voice_controller.dart`).
- `lib/data/`: النماذج (`models.dart`) والبيانات التجريبية (`mock_data.dart`).
- `lib/services/`: خدمة الذكاء الاصطناعي المحلية/المتاحة عبر مزودات متعددة (`ai_service.dart` — Gemini / Groq / OpenRouter / Hugging Face / API متوافق)، التخزين المحلي (`local_store.dart`)، تخزين الوسائط (`media_store.dart`)، الإشعارات (`notification_service.dart`)، تحويل النص لصوت (`tts_service.dart`)، تصدير PDF (`pdf_export_service.dart`)، الاستيراد من المستندات (`document_import_service.dart`)، التوليد الأكاديمي (`academic_generator_service.dart`)، التقييم (`grading_service.dart`)، وتحليلات التقدم (`progress_analytics_service.dart`).
- `lib/state/app_controller.dart`: الحالة المركزية والتخزين والتنبيهات وإدارة المستخدمين والمواد والجدول والدرجات والامتحانات والمدفوعات والاجتماعات والمحاضرات والتذاكر.
- `lib/routing/router.dart`: التوجيه عبر `go_router` مع حماية المسارات لكل دور.
- `lib/ui/`: صفحات تسجيل الدخول والبداية، لوحات التحكم، الجدول الأسبوعي (للطلاب للقراءة فقط)، الدرجات، المواد، الامتحانات والتسليمات، المدفوعات، الأخبار، المستخدمون، الاستيراد، المجموعات، المظهر، قاعدة البيانات، المولد الأكاديمي، التقدم والتحليلات، الحضور، العمليات، التذاكر، البريد، محادثة «كي»، الملف الشخصي، والإشعارات، مع عناصر مشتركة (Shell، Widgets، رسوم بيانية، QR).
- الأصول: خطوط `Amiry` و`Almarai`، نغمات الإشعارات (`tone_chime.wav`، `tone_pulse.wav`، `tone_bell.wav`).
- إعدادات منصات أندرويد وiOS (بما فيها صلاحيات الكاميرا والميكروفون والإشعارات والوسائط والبلوتوث).
- الحسابات التجريبية لجميع الأدوار بكلمة المرور `123456`.

### ملاحظات
- المشروع Local-first بالكامل: البيانات في `SharedPreferences` بمفاتيح `ci_v1_*` (بالإضافة إلى `ci_*` و`appearance.*` و`ai.*`)، والوسائط كملفات عبر `MediaStore`.
- لا توجد مفاتيح API مكتوبة داخل الكود؛ يُستخدَم المساعد «كي» محليًا بدون إنترنت، ويتحول للمزود المختار عند إدخال المفتاح من إعدادات التطبيق.

---

## سجل الإصدارات المختصر

| الإصدار | التاريخ | Commit | أبرز تغيير |
|---|---|---|---|
| 1.4.0+8 | 2026-12-18 | working tree | مجموعات صلاحيات قابلة للتخصيص + حسابات محمية بكلمات مرور مجزأة + صفحة «طلابي» للدكتور بنسب الحضور والغياب |
| 1.3.0+7 | 2026-12-18 | working tree | تحسين الألوان والواجهة وتجربة المستخدم + سكربتات تشغيل وبناء Windows/macOS/Android + دليل `RUN_APP.md` |
| 1.2.0+6 | 2026-12-18 | working tree | إضافة `CHANGELOG.md` و`AGENTS.md` |
| 1.2.0+6 | 2026-11-21 | `be02182` | أزرار نسخ البيانات في الملف الشخصي والإدارة + صلاحيات iOS |
| 1.2.0+4 | 2026-11-21 | `98e1c71` | توثيق ثبات الرقم الأكاديمي + رفع الإصدار |
| 1.2.0+3 | 2026-11-21 | `262426a` | README شامل + خدمة تثبيت الرقم الأكاديمي والختم + 21 اختبارًا |
| 1.2.0+3 | 2026-11-21 | `8ba72b0` | النسخة الأولى من تطبيق My CIC |
