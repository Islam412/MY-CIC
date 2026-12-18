# AGENTS — My CIC (`canadian_institute_app`)

> هذا الملف يُقرأ تلقائيًا من OpenCode (وباقي الوكلاء) عند فتح المشروع.
> **إلزامي: اقرأ `CHANGELOG.md` أولًا قبل أي عمل أو تعديل، ثم راجع `README.md`.**

## 1) خطوات البداية (قبل أي تعديل)

1. افتح `CHANGELOG.md` واقرأ **أحدث مدخل في الأعلى** (قسم «غير منشور» ثم آخر إصدار) لمعرفة آخر التحديثات وما تم تغييره ولماذا.
2. راجع `README.md` و`pubspec.yaml` لمعرفة الإصدار الحالي والمتطلبات.
3. قبل إنهاء أي مهمة **يجب** تحديث `CHANGELOG.md` (انظر قسم 8).
4. شغّل `flutter analyze` و`flutter test` قبل التسليم، وأي تغيير في الواجهة يُختبر أيضًا على المقاسات الصغيرة (320×640) ومع تكبير الخط 115%.

## 2) نظرة سريعة على المنتج

- تطبيق Flutter لـ **Canadian Institute Egypt (My CIC)** — منصة موحدة للطلاب والدكاترة والإدارة والمالية والدعم التقني، بهوية CIC (ورقة القيقب الحمراء + CIC) وأيقونة مخصصة وشاشة بداية متحركة.
- **Local-first**: البيانات محلية على الجهاز (`SharedPreferences` بمفاتيح `ci_v1_*` و`ci_*` و`appearance.*` و`ai.*`) والصور/المرفقات ملفات عبر `MediaStore` وليس base64 داخل التخزين.
- **الإصدار الحالي:** `1.9.0+14` (تحقق من `pubspec.yaml` و`lib/core/config.dart` لأن الرقم يتغير).
- **الأدوار:** `student` (طالب)، `doctor` (دكتور)، `admin` (إدارة)، `finance` (مالي)، `technical` (تقني).
- **الحسابات التجريبية:** كل الأدوار بكلمة المرور `123456` (تُهاجَر تلقائيًا إلى تخزين مُملَّح SHA-256 عبر `lib/services/auth_service.dart`؛ لا تُخزَّن كلمات المرور نصًا صريحًا).
- **حساب المالك:** `owner@ci.edu.eg` / `CIC-Admin@2026` (`AppRole.admin`، id `u_admin_owner`، الرقم الأكاديمي `CI-EMP-007`)، ويتأكد `AppController.build` من إضافته للبيانات القديمة.

## 3) المزايا الحالية المكتملة (حتى `1.9.0+14`)

### الذكاء الاصطناعي «كي» (`lib/services/ai_service.dart` و`lib/core/ai_settings.dart` و`lib/core/config.dart`)
- المزود الافتراضي `free` = **ذكاء اصطناعي مجاني فوري بدون مفتاح** (`AppConfig.defaultAiProvider = 'free'`)؛ قائمة `AppConfig.freeAiEndpoints` تشمل Wikimedia Qwen وFree AI (apiaifree) وFLM وPollinations (بدون مفتاح) مع اختيار «الموديل المجاني» في إعدادات كي. يجرّب الموديل المختار أولاً ثم يوزّع الطلب على بقية المزودات المجانية بالتوازي (`_askFree` + `Completer`)؛ لا يرجع للرد المحلي إلا عند فشل الجميع. وإعداد `aiProviderProvider` يعيد الأجهزة القديمة المحفوظة على مزود بمفتاح فارغ تلقائيًا إلى `free`.
- مزود `local` للوضع المحلي بدون إنترنت، ومزودات اختيارية بمفتاح API: `gemini` / `groq` / `openrouter` / `huggingface` / `custom` (أي API متوافق OpenAI). لا مفاتيح مكتوبة في الكود.
- `AiService.ask` بدون تمرير `provider` يبقى `local` (لتوافق الاختبارات)؛ الواجهة تمرر `provider: ref.read(aiProviderProvider)`.
- `AiReply` يحمل `text` و`mode` و`provider` و`error` و`fallback`.
- زر **اختبار الاتصال** في `_AiSettingsSheet` (`lib/ui/ai/ai_assistant_page.dart`) مع رسائل نجاح/خطأ عربية/إنجليزية، وحقول ديناميكية حسب المزود (لا تُعرض حقول المفتاح/الرابط للمجاني/المحلي)، تنظيف `thinking`/`<reasoning>`، ومرفقات وملفات صوتية/مرئية.

### الصلاحيات والمجموعات والجداول/الوحدات
- `lib/core/permissions.dart`: 22 صلاحية في 6 فئات (`PermissionCategory`) مع `defaultsForRole` و`effective` و`fromGroups` و`can`.
- `lib/core/system_tables.dart`: كتالوج `SystemTable` (28 جدول/وحدة: لوحة التحكم، الإشعارات، المساعد، الجدول، الدرجات، الملازم، الامتحانات، الحلول، المحاضرات، الميتنجات، المشاريع، التوليد الأكاديمي، تطور الطلاب، التحليلات، طلاب الدكتور، الحضور، المستخدمون، الصلاحيات، الاستيراد، المدفوعات، العمليات، الأخبار، التذاكر، الإيميلات، الملف الشخصي، المظهر، قاعدة البيانات...) مع `SystemTableSection` والأقسام والتخزين المحلي لكل وحدة.
- `Tables`: `defaultsForRole` / `effective` / `canAccess` / `groupTableIds` / `canOpen` / `normalizeIds`؛ الحقول `tableIds` (اختيار الأدمن الصريح) و`tables` (الفعلية المتزامنة) في `AppUser` وحقل `tableIds` في `PermissionGroup` مع JSON كامل.
- `AppController._syncPermissions`: الأدمن يحصل دائمًا على كل الصلاحيات وكل الجداول؛ المستخدم العادي يجمع صلاحيات مجموعاته + المباشرة ناقص الممنوعة، وجداوله = الصريحة + جداول مجموعاته، وإذا كانت فارغة يرجع لافتراضيات دوره (لتوافق البيانات القديمة).
- `Tables.canOpen`: الأدمن يفتح كل المسارات؛ `/developer` و`/appearance` و`/profile` و`/notifications` متاحة دائمًا للمسجلين؛ المسارات الأخرى تتبع الجداول الصريحة، وصلاحيات معينة تفتح صفحات إدارية فقط عند عدم وجود تحديد جداول صريح.
- شاشة `/permissions` (`lib/ui/features/permissions_page.dart`): إدارة المجموعات والمستخدمين وسجل النشاط + اختيار الجداول/الوحدات لكل مجموعة وكل مستخدم (`SystemTableSelector` و`SystemTableChips` في `lib/ui/common/table_selector.dart`).
- `lib/ui/features/admin_pages.dart`: `PeoplePage` ونافذة إنشاء مستخدم جديدة بها كلمة مرور يدوية أو مولّدة، مجموعات صلاحيات، صلاحيات مباشرة، وجداول/وحدات محددة، مع تحقق بريد/اسم وكلمة مرور.

### اللغة (عربي/إنجليزي كامل)
- `lib/core/locale_controller.dart`: `LocaleController` + `appLocale` + `localeProvider`، الحفظ في `ci_locale`، و`toggle()`.
- `lib/core/translations.dart`: `_en` (أكثر من 1260 مفتاحًا) + `_dynamicEn` (أنماط regex للجمل المتغيرة مع القيم) و`tx()` و`AppText` الذي يعيد البناء تلقائيًا عند تغيير `appLocale`. الجداول الحالية تغطي كل الشاشات والرسائل والأخطاء والبيانات التجريبية المعروضة.
- **قواعد الترجمة:** استخدم `AppText` أو `tx(...)` دائمًا لأي نص ظاهر، ولا تكتب نصًا عربيًا داخل `Text`/`labelText`/`hintText`/`tooltip`/`Tab(text:)` بدون `tx`؛ أضف مفاتيح `_en` (وأنماط `_dynamicEn` عند الحاجة) لأي نص جديد. `AppTextField` يترجم `label`/`hint` تلقائيًا.
- تسميات الـ enums (`AppRole.label`، `Branch.label`، وحالات الدفع/الامتحان/التذاكر/الحضور/المشاريع/الأصول/السكن/الإشعارات/الميتنجات/أنواع المحاضرات/أنواع المواد) تُرجع `tx(...)` تلقائيًا، والأحرف الأولى للمستخدم في الوضع الإنجليزي تُشتق من `nameEn`.
- تغيير اللغة متاح من: زر في صفحة تسجيل الدخول، قسم **اللغة** في صفحة المظهر، أيقونة اللغة في شريط التطبيق (سطح المكتب/اللوحي)، وقائمة «المزيد» في الهاتف، واتجاه الواجهة RTL/LTR يتغير تلقائيًا.
- اختبار تدقيق شامل `test/localization_pages_test.dart` يفتح 38 صفحة بالإنجليزية ويتأكد ألا يتبقى نص عربي إلا زر تبديل اللغة «العربية» المقصود.

### المظهر وتخصيص الواجهة
- `lib/core/appearance_controller.dart`: 6 خلفيات (`aurora`, `light`, `ocean`, `sunset`, `navy`, `dark`)، 6 ألوان أساسية، حجم خط 0.90–1.25، ووضع فاتح/داكن مستقل (`darkModeProvider`)؛ كلها محفوظة محليًا (`appearance.*`).
- `lib/ui/settings/appearance_page.dart`: معاينة حية، قسم اللغة (عربي/إنجليزي)، اختيار الخلفية واللون، مفتاح الوضع الداكن، شريط حجم الخط، أصوات الإشعارات والميتنجات، واختصار لصفحة المطور.
- `lib/core/theme.dart` + `lib/ui/common/widgets.dart`: ثيم موحد متجاوب (AppBar/Cards/Inputs/Buttons/Chips/Snackbars/Dialogs) بألوان متكيفة مع الوضع الداكن، وحركات انتقالية خفيفة.
- تخطيط متجاوب في `lib/ui/common/shell.dart`: شريط سفلي + «المزيد» للشاشات الصغيرة، وقائمة جانبية (NavigationRail) للشاشات ≥900px، وصفحة `AppearancePage` وشاشة المطور متجاوبتان لكل المقاسات حتى 320×640 ومع خط 115%.
- **صفحة الأشخاص (`lib/ui/features/admin_pages.dart`):** بطاقات مستخدمين جديدة متجاوبة؛ على الشاشات الضيقة (<520px) تظهر بيانات المستخدم بعرض كامل (اسم/بريد/شارات الدور والفرع والقسم والرقم الأكاديمي) وأزرار الإجراءات في صف أسفل بدل انضغاط النص عموديًا، مع الحفاظ على نسخ البريد/الرقم الأكاديمي وقائمة الدور والإيقاف/الصلاحيات.

### نظام الإشعارات الكامل واستقرار التنقل (جديد في `1.8.0+12`)
- **النماذج:** `AppNotification` في `lib/data/models.dart` يحتوي `route` و`readBy: List<String>` مع `isReadBy(userId)` و`markRead`، ودعم JSON كامل. قراءة إشعار موجّه لدور تكون مستقلة لكل مستخدم.
- **التحكم (`lib/state/app_controller.dart`):** `notify(title, body, type, {targetUserId, targetRole, route})` ينشئ الإشعار ويحفظه في `ci_v1_notifications` ثم يطلب إشعار النظام إذا كان `notifications.enabled != '0'`؛ `notificationsFor(user)` مرتّبة بالأحدث؛ `unreadCount`; `markNotificationRead(id, {userId})`; `markAllNotificationsRead({userId})`; `deleteNotification(id)`; `clearNotifications({user})` تحذف إشعارات الحساب الحالي فقط.
- **بيانات أولية:** `MockData.notifications` تحتوي 7 إشعارات نموذجية موزّعة على الأدوار مع مسارات فتح، و`_readList('notifications', ...)` بدون `seedEmpty` حتى لا تعود الإشعارات بعد مسحها.
- **الربط بالأحداث:** كل `notify(...)` في المتحكم يمرر مسارًا مناسبًا (`/exams`, `/submissions`, `/materials`, `/grades`, `/payments`, `/news`, `/tickets`, `/people`, `/meetings`, `/schedule`, `/lectures`, `/groups`, `/ai`, `/notifications`...) لفتح الصفحة عند النقر.
- **`lib/services/notification_service.dart`:** تهيئة `flutter_local_notifications` (Android/iOS/macOS/Linux)، طلب الصلاحية، قنوات Android لكل نوع/نغمة (`cic_<type>_<sound>`) بأهمية قصوى وصوت `tone_*`، إشعارات BigText، دعم badge على iOS، `getNotificationAppLaunchDetails` للفتح من إشعار عند الإقلاع، `cancelAll`، و`attachRouteHandler(route)` لربط النقر بـ `GoRouter`. `CanadianInstituteApp` (أصبح `ConsumerStatefulWidget`) يفتح المسار بعد فحص `Tables.canOpen` وإلا `/notifications`.
- **صفحة الإشعارات (`lib/ui/notifications/notifications_page.dart`):** فلاتر «الكل/غير المقروءة/التصنيفات»، عدّاد غير المقروء، زر إشعار تجريبي، «تعليم الكل كمقروء»، مسح إشعارات الحساب فقط، سحب `Dismissible` للحذف، تعليم إشعار واحد كمقروء، تمييز غير المقروء بجانب ملوّن ونقطة، وعرض الوقت، والنقر يعلّم كمقروء ويفتح `route` أو يعرض التفاصيل.
- **إعدادات الإشعارات:** `lib/core/notification_settings.dart` (`systemNotificationsProvider` + `setSystemNotifications`) مع مفتاح **إشعارات النظام** في صفحة المظهر (`appearance_page.dart`، مفتاح اختبار `system-notifications-switch`) وحفظ `notifications.enabled`؛ إيقافه يلغي إشعارات النظام الحالية، وتشغيله يطلب الصلاحية.
- **استقرار الراوتر (إصلاح إعادة التحميل/الفتح من جديد):** `routerProvider` في `lib/routing/router.dart` لم يعد `ref.watch(appProvider)` كاملًا؛ يستخدم `_AuthRefreshNotifier` و`refreshListenable` مع `ref.listen(appProvider.select((s) => s.currentUser?.id))`، والـ redirect يقرأ الحالة بـ `ref.read`. إرسال رسالة للمساعد أو تحديث/تنزيل/إشعار لا يعيد إنشاء `GoRouter` ولا يفتح الصفحة من جديد؛ `SplashPage` يتأكد أن المسار ما زال `/splash` قبل الانتقال بعد المؤقت. اختبارات `test/notifications_router_test.dart` تتحقق من ثبات نسخة الراوتر واستمرار حالة `AiAssistantPage`.

### نغمات الإشعارات وتخصيص الواجهة (جديد في `1.9.0+14`)
- **7 نغمات إشعارات/ميتنج:** `tone_chime`, `tone_soft`, `tone_bright`, `tone_pulse`, `tone_alert`, `tone_calm`, `tone_bell` في `assets/sounds/` ونسخها في `android/app/src/main/res/raw/` (ملفات WAV مولّدة بجودة 44.1kHz). تسمياتها في `lib/core/sound_controller.dart` (`soundOptions`) مع مفاتيح ترجمة إنجليزية.
- **اختيار ومعاينة:** قسم «الأصوات والنغمات» في `lib/ui/settings/appearance_page.dart` يعرض `_SoundPicker` للاختيار من كل النغمات (للإشعارات ولمكالمات الميتنج كلٌّ على حدة) والضغط على أي نغمة يحفظها فورًا ويشغّل معاينة حقيقية عبر `NotificationService.previewSound(sound, {meeting})` (يطلب الصلاحية ثم يعرض إشعار نظام بالنغمة المختارة). `AppController.notify` يقرأ `sound.notification` و`live_pages.dart` يقرأ `sound.meeting`.
- **ألوان أكثر + لون مخصص:** `accentOptions` في `lib/core/appearance_controller.dart` تحتوي 12 لونًا (أزرق/تركوازي/بنفسجي/أخضر/برتقالي/ذهبي/وردي/سماوي/نيلي/زمردي/قرمزي/رمادي)، و`accentColorProvider` يقبل أي لون محفوظ (ARGB). زر «لون مخصص» يفتح `_showCustomColorSheet` بمنزلقات Hue/Saturation/Brightness ومعاينة HEX وزر تطبيق.
- **نوع الخط:** `fontFamilyOptions` (Amiry/Amiri وAlmarai) و`fontFamilyProvider` (`appearance.font`)؛ `AppTheme.light/themed` تستقبل `fontFamily` وتطبقه على كل الـ TextTheme وعناصر الثيم. `app.dart` يمرر الخط المختار.
- **شكل البطاقات:** `cardRadiusOptions` (دائري 28 / متوازن 24 / حاد 14) و`cardRadiusProvider` (`appearance.radius`)؛ `AppTheme.themed(..., cardRadius:)` يحسب نصف القطر للبطاقات والحقول والنوافذ والقوائم والأزرار. `resetAppearance` يعيد كل شيء للافتراضي.
- **اختبارات:** في `test/localization_developer_test.dart` اختبار لتطبيق الخط وشكل البطاقة على الثيم واختبار واجهة لتغيير الخط وشكل البطاقات واللون الجاهز وفتح اللون المخصص وتطبيقه واختيار نغمة إشعار `tone_soft`.

### صفحة المطور (جديد في `1.6.0+10`)
- `lib/ui/settings/developer_page.dart` مع المسار `/developer` (يُفتح من الملف الشخصي، المظهر، القائمة الجانبية، وقائمة «المزيد»/البرغر).
- صورة المطور `assets/images/islam_hamdy.jpg` (مضافة في `pubspec.yaml`) + نبذة + بطاقات تواصل تُفتح عبر `url_launcher` مع نسخ الهاتف/البريد:
  - الاسم: **مهندس اسلام حمدى** / **Eng. Islam Hamdy**
  - الهاتف/واتساب: `01127782279` — `https://wa.me/201127782279`
  - البريد: `islam.124.hamdy@gmail.com`
  - الموقع الشخصي: `https://islam-portfolio-phi.vercel.app/`
  - GitHub: `https://github.com/Islam412`
  - LinkedIn: `https://www.linkedin.com/in/islam-hamdy-62a94826b/`
  - Facebook: `https://www.facebook.com/people/Islam-Hamdy/pfbid02FXF5z1XE1H55YmmTCX9WxEZLkw34uY44hGGp6n4fFQngG3QEWLjadRYtEBKde6SBl/`
  - Instagram: `https://www.instagram.com/islam_hamdy412`
- الثوابت العناوين موجودة كـ `DeveloperPage.phone/email/portfolio/github/...` وقابلة للاستخدام في الاختبارات.

### الهوية البصرية والأيقونة وشاشة البداية (جديد في `1.7.0+11`)
- **الأصوات:** `assets/sounds/tone_*.wav` (7 نغمات) ومنسوخة إلى `android/app/src/main/res/raw/`، ومضافة عبر `assets/sounds/` في `pubspec.yaml`.
- **الأصول:** `docs/branding/icon.svg` و`emblem.svg` و`foreground.svg` و`logo_wide.svg` (مصادر SVG)، والنسخ النقطية `assets/images/cic_icon.png` و`cic_emblem.png` و`cic_logo_wide.png` ومعاينات `docs/images/app_icon.png` و`logo_wide.png`.
- **توليد الأيقونات:** `python3 tool/generate_brand_icons.py` (يتطلب Pillow) يولّد: أيقونات Android `mipmap-*/ic_launcher.png` و`ic_launcher_foreground.png`، أيقونة تكيفية `mipmap-anydpi-v26/ic_launcher.xml` ولون `colors.xml`، شعار إطلاق Android `drawable-nodpi/launch_logo.png`، جميع مقاسات `ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-*.png`، صور `LaunchImage*.png` لـ iOS، أيقونات macOS `app_icon_*.png`، و`windows/runner/resources/app_icon.ico` متعدد المقاسات.
- **شاشة الإطلاق الأصلية:** Android `drawable/launch_background.xml` + `values/styles.xml` و`values-v31/styles.xml` بخلفية `#0A0E15` وشعار CIC في المنتصف؛ iOS `LaunchScreen.storyboard` بخلفية داكنة و`LaunchImage` جديدة.
- **أنيميشن البداية في Flutter:** `lib/ui/splash/splash_page.dart` — شعار CIC الأبيض يظهر بحركة مرنة (elastic scale + دوران خفيف)، خلفه حلقات مدارية ونبض ضوئي أحمر/ذهبي ونجوم متلألئة، ثم عنوان «My CIC» وخط ذهبي وسطر الكلية والشعار «THE FUTURE IS YOURS» وشريط تقدم، ثم الانتقال تلقائيًا إلى `/dashboard` أو `/login` بعد `SplashPage.displayDuration` (3.2 ثانية). اختبره `test/splash_test.dart` على شاشة 320×640.
- **صفحة الدخول:** `_BrandPanel` يستخدم `assets/images/cic_emblem.png` بدل الأيقونة العامة، والباقي متجاوب.
- **قواعد:** أي تعديل في الشعار يتم في `docs/branding/*.svg` أو `tool/generate_brand_icons.py` ثم إعادة التوليد، ولا تستبدل أيقونات المنصات يدويًا بنسخة منخفضة الدقة. لا تُضِف شفافية لأيقونة iOS (`AppIcon` يجب أن تكون RGB بدون alpha).

### بقية الوحدات
- لوحات تحكم لكل دور، الجدول الأسبوعي (للقراءة فقط للطالب)، الدرجات، الامتحانات والحلول، الملازم، المحاضرات المرئية، الميتنجات، المشاريع، تطور الطلاب، التحليلات، الحضور، المدفوعات، الأخبار، التذاكر، الإيميلات، الاستيراد، التوليد الأكاديمي، عمليات المعهد، الإشعارات، النسخ الاحتياطي JSON.
- `lib/ui/features/doctor_students_page.dart`: الدكتور يرى طلاب مواده فقط مع التطور ونسب الحضور/الغياب وإدارة التسجيل والحضور.
- `lib/services/academic_number_service.dart`: الرقم الأكاديمي ثابت ومحمي بختم محلي وفريد ولا يُعدَّل.

## 4) قواعد المنتج (Non-negotiables)

- **الرقم الأكاديمي ثابت ولا يُعدَّل**: يُولَّد ويُثبَّت عبر `AcademicNumberService`، ومحمي بختم `academicNumberSeal` في `AppUser`. لا تُعِد أي واجهة أو منطق لتعديله، وحافظ على الحماية في `updateUser`.
- **الصلاحيات والجداول**: تُطبَّق في `lib/core/permissions.dart` و`lib/core/system_tables.dart` و`lib/routing/router.dart` و`lib/ui/common/shell.dart`. الطالب لا يعدّل الجدول الأسبوعي أو البيانات الإدارية، وأزرار الإضافة/التعديل/الحذف مخفية عنه. أي مسار جديد يُسجَّل في `Tables.canOpen`/`router.dart` ويُضاف للـ shell.
- **لا مفاتيح أو أسرار في الكود**: `geminiApiKey` وFirebase keys تبقى فارغة، ومفاتيح API تُدخل من التطبيق وتُخزَّن محليًا فقط. لا تطبع أي مفتاح أو توكن ولا ترفعه إلى git، ولا تُضِف أسرارًا في `android/key.properties` (الملف مستثنى أصلًا من Git).
- **البيانات المحلية**: حافظ على مفاتيح `ci_v1_*` و`ci_*` و`appearance.*` و`ai.*` وعلى النسخ الاحتياطي/الاستعادة في `lib/ui/settings/database_page.dart`، ولا تفقد بيانات المستخدم عند التعديل.
- **التعريب الكامل**: أي نص واجهة جديد يجب أن يكون له ترجمة إنجليزية في `translations.dart` وأن يُلفّ بـ `AppText`/`tx`؛ شغّل `flutter test test/localization_pages_test.dart`.
- **الجودة**: `flutter analyze` بدون أخطاء أو تحذيرات، و`flutter test` ينجح بالكامل (حاليًا **63 اختبارًا** في `test/widget_test.dart` و`test/system_tables_test.dart` و`test/owner_account_test.dart` و`test/responsive_layout_test.dart` و`test/localization_developer_test.dart` و`test/localization_pages_test.dart` و`test/splash_test.dart` و`test/notifications_router_test.dart`). أي تعديل منطقي أو واجهة يضيف/يحدّث اختبارًا مناسبًا.
- **التوثيق**: حدّث `CHANGELOG.md` و`README.md` وهذا الملف عند إضافة ميزة أو تغيير سلوك أو رفع الإصدار.

## 5) بنية المشروع

```text
lib/
├── app.dart / main.dart        نقطة التشغيل، MaterialApp.router، Locale والثيم والاتجاه
├── core/                       config, enums, permissions, system_tables, theme, translations,
│                               locale_controller, appearance_controller, ai_settings, ai_persona,
│                               ai_voice_controller, sound_controller, animations
├── data/                       models.dart (AppUser, PermissionGroup, ...) و mock_data.dart
├── routing/                    router.dart (go_router + الصلاحيات/الجداول + /developer)
├── services/                   ai_service, auth_service, academic_number_service, local_store,
│                               media_store, notification_service, tts_service, pdf_export_service,
│                               document_import_service, academic_generator_service,
│                               grading_service, progress_analytics_service, student_attendance_service
├── state/                      app_controller.dart (الحالة المركزية + التخزين + التنبيهات + الصلاحيات)
└── ui/
    ├── ai/                     ai_assistant_page.dart (المساعد + إعدادات المزود واختبار الاتصال)
    ├── auth/                   login_page.dart (مع زر تبديل اللغة)
    ├── common/                 shell.dart, widgets.dart, table_selector.dart, charts, qr
    ├── features/               permissions_page, admin_pages, doctor_students_page, student/doctor/technical/operations/live/attendance/import/groups/... 
    ├── home/                   dashboard_page, profile_page (اختصارات المظهر والمطور)
    ├── notifications/          notifications_page
    ├── settings/               appearance_page, database_page, developer_page
    └── splash/                 splash_page
test/                           widget_test, system_tables_test, owner_account_test,
                                responsive_layout_test, localization_developer_test,
                                localization_pages_test, splash_test, notifications_router_test
assets/                         fonts (Amiri/Almarai)، sounds (tone_*.wav)، images/ (islam_hamdy.jpg، cic_icon.png، cic_emblem.png، cic_logo_wide.png)
docs/images/                    صور المعاينة + app_icon.png + logo_wide.png
docs/branding/                  مصادر SVG للشعار والأيقونة
tool/                           generate_brand_icons.py (توليد أيقونات المنصات)
android/ ios/ linux/ macos/ windows/   إعدادات المنصات
run_app.* + build_app.* + RUN_APP.md   سكربتات التشغيل والبناء لكل المنصات
releases/                       مخرجات release (android/MyCIC-release*.apk، linux/MyCIC-linux-x64*)
```

## 6) البناء والتشغيل

```bash
flutter pub get
flutter analyze
flutter test
./run_app.sh                 # تشغيل تلقائي حسب النظام
./run_app.sh linux           # Linux desktop
./run_app.sh android         # Android device/emulator
./build_app.sh linux         # Linux release bundle + tar.gz في releases/linux/
./build_app.sh android       # APK release في releases/android/MyCIC-release.apk
```

- **Linux release:** `flutter build linux --release` ثم الناتج `build/linux/x64/release/bundle/canadian_institute_app`.
- **Android release:** يتطلب JDK 17 وAndroid SDK `compileSdk 36` وbuild-tools `36.0.0` وNDK `28.2.13676358` (اقبل التراخيص بـ `sdkmanager --licenses` إن لزم). عند غياب `android/key.properties` يُستخدم توقيع debug تلقائيًا؛ للنشر الرسمي أنشئ keystore خارج Git وأضف `android/key.properties` (مستثنى من Git) بالحقول `storeFile`, `storePassword`, `keyAlias`, `keyPassword`.
- **ملاحظة البيئة (Flatpak):** إذا كان OpenCode يعمل داخل Flatpak sandbox بينما أدوات البناء على المضيف، شغّل أوامر Flutter/Android عبر:
  `flatpak-spawn --host bash -lc 'cd ".../canadian_institute_app" && export JAVA_HOME=/home/islam/.local/share/jdks/jdk-17.0.21.1+2 && export PATH="$JAVA_HOME/bin:/home/islam/development/flutter/bin:$PATH" && flutter build apk --release'`
  (أو مسار JDK 17 المتاح على الجهاز). لا تنسَ إيقاف أي نسخة قديمة تعمل قبل إعادة البناء/التشغيل.
- **المخرجات الحالية في `releases/` (الإصدار `1.9.0+14`):**
  - `releases/android/MyCIC-release.apk` و`releases/android/MyCIC-release-v1.9.0+14.apk` (موقّع debug تلقائيًا)
  - `releases/linux/MyCIC-linux-x64/` و`releases/linux/MyCIC-linux-x64-v1.9.0+14.tar.gz`
  - `releases/ios/MyCIC-ios-source-v1.9.0+14.zip` و`releases/ios/MyCIC-ios-source.zip` (مصدر iOS كامل مع الأيقونات وLaunchScreen؛ بناء IPA النهائي يحتاج macOS + Xcode)
  - `releases/desktop/MyCIC-Windows-desktop-source.zip` و`releases/desktop/MyCIC-macOS-desktop-source.zip` (مصدر سطح المكتب لبناء `.exe`/`.app` على Windows/macOS؛ لا يمكن بناءهما على Linux)
- **بناء iOS على macOS:** فُكّ حزمة المصدر ثم `flutter pub get` و`flutter build ios --release --no-codesign`، ثم افتح `ios/Runner.xcworkspace` واضبط Team/Bundle ID وأنشئ Archive/IPA.

## 7) حسابات تجريبية وبيانات حساسة

- كلمة مرور كل الأدوار التجريبية: `123456`.
- حساب الإدارة: `admin@ci.edu.eg` / `123456`، حساب المالك: `owner@ci.edu.eg` / `CIC-Admin@2026`.
- لا تُضِف أي مفتاح API حقيقي أو كلمة مرور إنتاجية إلى المستودع أو إلى `AGENTS.md` أو `CHANGELOG.md`؛ الحسابات أعلاه بيانات تجريبية موثقة في التطبيق نفسه.

## 8) تحديث `CHANGELOG.md` (إلزامي مع كل تغيير)

1. أضف مدخلًا جديدًا في **أعلى** `CHANGELOG.md` تحت `## [غير منشور] — YYYY-MM-DD` (استخدم التاريخ الحالي).
2. اكتب تحت الأقسام المناسبة: `### أُضيف` / `### تغيّر` / `### أُصلح` / `### حُذف` / `### ملاحظات`، واذكر أسماء الملفات المتأثرة والسبب.
3. لا تحذف أو تعدّل مدخلات قديمة — الإضافة فقط.
4. عند إصدار نسخة جديدة: انقل مدخل «غير منشور» إلى قسم `## [الإصدار الجديد] — التاريخ`، وارفع `version` في `pubspec.yaml` و`AppConfig.appVersion` في `lib/core/config.dart` (زيد رقم البناء `+N` على الأقل)، وحدّث الإصدار في `README.md` وهذا الملف وجدول الحالة أعلى `CHANGELOG.md`.
5. عند وجود Commit اذكر رقمه المختصر في عنوان المدخل إن أمكن.

## 9) طريقة العمل

- اقرأ الملفات المتصلة بالمهمة قبل التعديل، وحافظ على نمط الكود والتسمية المحيطة.
- لا تعِد كتابة ملفات كاملة بلا داعٍ؛ استخدم تعديلات محددة.
- بعد التعديل شغّل: `flutter analyze` ثم `flutter test` (وإن أمكن `flutter build linux --release`/APK عند تغيير الإعدادات).
- حدّث `CHANGELOG.md` و`README.md` وهذا الملف قبل إنهاء المهمة، ثم أخبر المستخدم بما تغيّر.
