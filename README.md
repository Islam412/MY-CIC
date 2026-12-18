<div align="center">

<img src="docs/images/logo_wide.png" alt="Canadian International College logo" width="560" />

# My CIC — Canadian Institute Egypt

**One platform for every member of the Canadian Institute — students, doctors, administration, finance and technical support.**

<img src="docs/images/app_icon.png" alt="My CIC app icon" width="112" />

<br/><br/>

![Version](https://img.shields.io/badge/version-1.9.0%2B14-1D5FA8?style=flat-square)
![Flutter](https://img.shields.io/badge/Flutter-3.50.3-02569B?style=flat-square&logo=flutter)
![Dart](https://img.shields.io/badge/Dart-%5E3.13.1-0175C2?style=flat-square&logo=dart)
![Platforms](https://img.shields.io/badge/platforms-Android%20%7C%20iOS%20%7C%20Linux%20%7C%20Windows%20%7C%20macOS-0E9F9F?style=flat-square)
![Languages](https://img.shields.io/badge/languages-English%20%2F%20Arabic-D41C24?style=flat-square)
![Tests](https://img.shields.io/badge/tests-63%20passing-17946A?style=flat-square)
![License](https://img.shields.io/badge/license-Internal%20project-68788F?style=flat-square)

</div>

---

## Table of Contents

- [Overview](#overview)
- [Screenshots](#screenshots)
- [Branding, App Icon and Splash Animation](#branding-app-icon-and-splash-animation)
- [Roles and Demo Accounts](#roles-and-demo-accounts)
- [Permissions and System Tables](#permissions-and-system-tables)
- [Key Features](#key-features)
  - [Ki AI Assistant](#ki-ai-assistant)
  - [Complete Notification System](#complete-notification-system)
  - [Bilingual Arabic / English Experience](#bilingual-arabic--english-experience)
  - [Appearance and UI Customization](#appearance-and-ui-customization)
  - [Academic Management](#academic-management)
  - [Doctor Student Tracking](#doctor-student-tracking)
  - [Developer Page](#developer-page)
- [Tech Stack and Tools](#tech-stack-and-tools)
  - [Environment](#environment)
  - [Packages and Libraries](#packages-and-libraries)
  - [Fonts and Assets](#fonts-and-assets)
  - [Build and Release Tools](#build-and-release-tools)
- [Project Structure](#project-structure)
- [Installation and Setup](#installation-and-setup)
  - [Prerequisites](#prerequisites)
  - [Get Started](#get-started)
  - [Run the App](#run-the-app)
  - [Build Android Release APK](#build-android-release-apk)
  - [Build iOS Release (macOS + Xcode)](#build-ios-release-macos--xcode)
  - [Build Linux Release](#build-linux-release)
  - [Build Windows and macOS](#build-windows-and-macos)
  - [Current Release Artifacts](#current-release-artifacts)
- [Configuration and Local Data](#configuration-and-local-data)
  - [AI Setup](#ai-setup)
  - [Storage and Backup](#storage-and-backup)
  - [Android Permissions](#android-permissions)
- [Testing and Quality](#testing-and-quality)
- [Developer](#developer)
- [Documentation](#documentation)

---

## Overview

**My CIC** is a complete, local-first Flutter application built for the Canadian Institute Egypt. It brings student services, academic management, finance, administration, technical support and an intelligent AI assistant into one polished bilingual product.

The app is designed around five core ideas:

- **Complete Arabic and English support** with a one-tap language switch, automatic RTL/LTR direction, and full translation coverage across every page, form, chart, tooltip and notification.
- **A real smart assistant, “Ki”** that works immediately with free keyless AI providers, supports optional API keys for other providers, and falls back gracefully to local responses when offline.
- **Fine-grained security and permissions** with salted SHA-256 password hashing, reusable permission groups, direct grants/denials, and a catalog of selectable system tables/modules.
- **Full visual personalization** with light/dark mode, six backgrounds, six accent colors, adjustable font size and responsive layouts from 320×640 phones to 1440×900 desktops.
- **A local-first data model** stored on the device through `SharedPreferences` and file storage, with JSON backup/restore through the database screen.

**Current version:** `1.9.0+14`  
**Android package:** `com.canadianinstitute.canadian_institute_app`  
**iOS bundle:** `com.canadianinstitute.canadian_institute_app`  
**Status:** Ready for distribution — Android APK, Linux release bundle, and iOS source archive are included in `releases/`. Version `1.9.0+14` fixes mobile People layout, adds a complete notification center + system notifications, stabilizes routing/navigation during chat/downloads, makes the free AI assistant reliably answer with verified free models, and adds 7 previewable notification/meeting tones plus expanded appearance customization (custom color picker, font family, card shape).

---

## Screenshots

<p align="center">
  <img src="docs/images/splash.png" alt="Animated CIC splash screen" width="220" />
  &nbsp;
  <img src="docs/images/login.png" alt="Sign in screen" width="220" />
  &nbsp;
  <img src="docs/images/dashboard.png" alt="Student dashboard" width="220" />
</p>
<p align="center">
  <em>Animated splash screen · Sign in with CIC emblem · Role-aware dashboard</em>
</p>

<p align="center">
  <img src="docs/images/schedule.png" alt="Weekly schedule" width="220" />
  &nbsp;
  <img src="docs/images/ai-assistant.png" alt="Ki AI Assistant" width="220" />
  &nbsp;
  <img src="docs/images/appearance.png" alt="Appearance and language settings" width="220" />
</p>
<p align="center">
  <em>Weekly schedule · Ki AI Assistant · Appearance and language settings</em>
</p>

<p align="center">
  <img src="docs/images/developer.png" alt="Developer page" width="220" />
</p>
<p align="center">
  <em>Developer page with photo and one-tap contact links</em>
</p>

> Preview images in `docs/images/` are rendered from the actual Flutter widget tree in English mode.

---

## Branding, App Icon and Splash Animation

The new CIC identity consists of a white circular badge containing the red maple leaf and bold black **CIC** letters, placed on a deep navy/black gradient.

<p align="center">
  <img src="docs/images/app_icon.png" alt="My CIC app icon" width="130" />
  &nbsp;&nbsp;&nbsp;
  <img src="docs/images/logo_wide.png" alt="Canadian International College logo" width="420" />
</p>

- **Vector sources:** `docs/branding/icon.svg`, `emblem.svg`, `foreground.svg`, and `logo_wide.svg`.
- **App assets:** `assets/images/cic_icon.png`, `cic_emblem.png`, `cic_logo_wide.png`, and `islam_hamdy.jpg`.
- **Platform icon sets:** generated for Android (legacy + adaptive), iOS (iPhone, iPad and marketing sizes), macOS, and Windows (multi-size `.ico`).
- **Native launch screens:** Android `values/colors.xml`, `drawable/launch_background.xml`, `drawable-nodpi/launch_logo.png`, `values/styles.xml`, `values-night/styles.xml`, and `values-v31/styles.xml`; iOS `LaunchScreen.storyboard` and `LaunchImage.imageset`.
- **Animated Flutter splash:** `lib/ui/splash/splash_page.dart` — the CIC emblem enters with an elastic scale and subtle rotation, surrounded by orbiting red/gold rings, a breathing glow and twinkling stars. The title, gold divider, college line, tagline and progress bar enter in sequence before routing to `/login` or `/dashboard`.
- **Regenerate icons** after changing the SVG sources:

```bash
python3 tool/generate_brand_icons.py
```

> Requires Python 3 with Pillow (`pip install pillow`). Rasterize the SVG files to PNG first with `rsvg-convert` or any SVG tool if the PNG sources change.

---

## Roles and Demo Accounts

All demo accounts use the password **`123456`**. Legacy accounts are migrated automatically to salted SHA-256 hashes on first launch; passwords are never stored in clear text.

| Role | Enum | Demo Email | Password | Primary Area |
|---|---|---|---|---|
| Student | `AppRole.student` | `student@ci.edu.eg` | `123456` | Dashboard, schedule, grades, materials, exams, payments, meetings, projects, Ki |
| Doctor | `AppRole.doctor` | `doctor@ci.edu.eg` | `123456` | Exams, submissions, materials, lectures, student progress, attendance, Ki |
| Admin | `AppRole.admin` | `admin@ci.edu.eg` | `123456` | People, permissions, imports, news, operations, meetings, tickets, Ki |
| Finance | `AppRole.finance` | `finance@ci.edu.eg` | `123456` | Payments, institute operations, unified emails, attendance, news, Ki |
| Technical | `AppRole.technical` | `technical@ci.edu.eg` | `123456` | Support tickets, unified emails, users, imports, lectures, meetings, Ki |

**Protected owner account:**

- Email: `owner@ci.edu.eg`
- Password: `CIC-Admin@2026`
- Role: `AppRole.admin`
- User ID: `u_admin_owner`
- Academic number: `CI-EMP-007`

The owner account is verified and recreated automatically by `AppController.build` on devices with older stored data.

---

## Permissions and System Tables

- `lib/core/permissions.dart` defines **22 permissions** grouped into **6 categories** (`PermissionCategory`) with Arabic/English labels and descriptions.
- `lib/core/system_tables.dart` defines **28 system tables/modules** in `SystemTable` and groups them into sections (`SystemTableSection`): general, academic, follow-up and analytics, administration and security, finance and operations, content and media, support, and system/personal modules.
- **Permission groups (`PermissionGroup`)** can be created and edited from the Roles & Permissions page (`/permissions`). Each group stores permissions and selected table/module IDs.
- **Per-user access** combines role defaults, permission-group grants, direct grants, explicit denials, and explicit table/module selections.
- **Admin accounts** always keep every permission and every table/module.
- **Route protection** is enforced in `lib/routing/router.dart` and `lib/ui/common/shell.dart` through `Tables.canOpen`.
- `SystemTableSelector` and `SystemTableChips` (`lib/ui/common/table_selector.dart`) provide a reusable grouped picker with section-level select/clear actions.
- Sensitive operations are recorded in an append-only audit log visible on `/permissions`.

### Example System Modules

Dashboard, notifications, Ki AI assistant, weekly schedule, grades, materials, exams, submissions, lecture videos, meetings, project groups, academic generator, student progress, student analytics, doctor students, attendance, users, roles & permissions, data import, payments, institute operations, news, support tickets, unified emails, profile, appearance, database and backup.

---

## Key Features

### Ki AI Assistant

- **Works out of the box with a free keyless AI provider** (`free`): includes verified free OpenAI-compatible endpoints (Wikimedia Qwen, Free AI, FLM, Pollinations) with a preferred **Free model** selector. The preferred endpoint is tried first, then the remaining endpoints race in parallel so the fastest healthy model answers. Local replies are used only if every provider fails.
- **Provider options:** `free` (default), `local`, `Google Gemini`, `Groq`, `OpenRouter`, `Hugging Face`, and `custom` (any OpenAI-compatible API).
- **Automatic recovery:** existing devices saved on a keyed provider without an API key automatically fall back to the keyless free provider so the assistant can answer immediately.
- **Test connection** button in the assistant settings sheet verifies a provider and shows a clear success/error message before saving.
- **Dynamic settings form:** key, base URL and model fields are shown only for providers that need them; the free and local modes work with zero configuration.
- **Structured replies:** `AiReply` carries `text`, `mode`, `provider`, `error` and `fallback`.
- **Rich attachments:** files, images, video, recorded audio and microphone input.
- **Voice:** text-to-speech replies, auto-speak control, speech rate, voice preview, notification and meeting ringtones.
- **Personas:** configurable assistant personas (`Ki`, `Doctor Assistant`, `Study Buddy`, `Career Coach`, `Strict Reviewer`).
- **Privacy:** API keys are stored only on the device and are sent only to the selected provider. No keys are hardcoded in the repository.

### Complete Notification System

- **In-app notification center** (`/notifications`) with seeded notifications per role, unread badges in the app bar, per-role/per-user targeting, category filters (academic, finance, support, system, users) and an unread-only filter.
- **Per-user read receipts:** role-wide notifications are marked read independently by each account (`readBy`), so one student reading an announcement does not clear it for others.
- **Actions:** mark one as read, mark all as read, swipe to delete a single notification, clear only the current account's notifications, and a **Send test notification** button to verify delivery.
- **Deep links:** every notification stores a `route` (for example `/exams`, `/payments`, `/tickets`, `/submissions`, `/materials`, `/meetings`, `/schedule`, `/lectures`, `/groups`, `/people`, `/grades`, `/news`, `/ai`); tapping marks it read and opens the relevant page when the user has access.
- **System notifications (Android / iOS / macOS / Linux):** `NotificationService` initializes local notifications, requests permission, uses high-priority channels with the chosen ringtone (7 available tones, separate for notifications and meetings), supports grouped per-type channels, handles notification taps (including cold-start launch payloads) and cancels notifications when disabled.
- **Notification settings:** a **System notifications** switch in the Appearance page persists under `notifications.enabled`; event notifications are generated automatically for exams, submissions, grades, materials, payments, news, tickets, users, meetings, schedules, lectures, projects, group updates and quizzes.
- **Router stability:** a dedicated auth refresh notifier keeps the `GoRouter` instance stable while app state changes, so sending messages, receiving notifications or downloading materials never restarts or reloads the current page.

### Bilingual Arabic / English Experience

- Complete Arabic and English interface with automatic **RTL/LTR** direction switching.
- Language can be changed from the login screen, the **Language** section of the appearance page, the app bar language icon, and the mobile menu.
- The choice is saved in `SharedPreferences` under `ci_locale`.
- Translation engine in `lib/core/translations.dart`: an English dictionary with 1,260+ entries plus dynamic regex patterns (`_dynamicEn`) for messages containing values.
- All enum labels (`AppRole`, `Branch`, statuses, categories, lecture types, material types, notification types, meeting states) are localized automatically.
- `AppTextField` translates labels and hints; tooltips, tabs, input decorations, chart labels and form errors are localized.
- An automated test opens **38 pages in English** and verifies no untranslated UI labels remain (`test/localization_pages_test.dart`).

### Appearance and UI Customization

- **Light and dark mode** (`darkModeProvider`) independent from the background selection.
- **Six backgrounds:** Aurora, Light, Ocean, Sunset, Navy, Dark.
- **Twelve accent color presets** (blue, teal, purple, green, orange, gold, rose, sky, indigo, emerald, crimson, slate) plus a **custom HSV color picker** (hue, saturation, brightness, live hex preview) for any brand color.
- **Font family:** choose between **Amiri** (classic Arabic serif, default) and **Almarai** (modern sans), with live sample text; applies to the whole app theme.
- **Card shape:** Rounded, Balanced, or Sharp corner radius presets that update cards, input fields, dialogs, popups and buttons.
- **Font size scaling:** 90% to 125%, persisted locally.
- **Seven notification and meeting tones** (`tone_chime`, `tone_soft`, `tone_bright`, `tone_pulse`, `tone_alert`, `tone_calm`, `tone_bell`) with tap-to-preview through a real system notification and separate choices for notifications and meeting calls.
- All preferences are stored under `appearance.*` and `sound.*` and can be reset from the appearance page.
- **Responsive shell:** bottom navigation bar with a “More” sheet on phones, a compact pop-up menu, and a scrollable `NavigationRail` on screens ≥ 900 px.
- Pages are audited at `320×640`, `360×800`, `768×1024`, and `1440×900`, including 115% font scaling.

### Academic Management

- Role-aware dashboards with live statistics and quick actions.
- Weekly schedule with day filter, branch filtering, lecture type chips, and automatic sorting by start time. Students have read-only access; doctors and admins can add, edit and delete lectures.
- Grades, exams, submissions, study materials (PDF, video, notes, links, books, handouts, summaries), lecture videos with watch progress, and quiz results.
- Meetings with room creation/join support and live state badges.
- Project groups with stages, milestones, submissions, feedback and group chat.
- Attendance analytics for doctors and students, including rates and monthly charts.
- Finance: payments, invoices, expenses, assets, expansion plans, student housing and profitability charts.
- News, announcements, unified email templates and sent log.
- Data import from Excel/CSV/PDF/Word with editable preview and auto-generated academic numbers.
- Academic generator for handouts, exam drafts and AI-assisted content.
- Database screen for JSON export/import and local backup/restore.

### Doctor Student Tracking

- Doctors see only students enrolled in the courses they teach (`/doctor-students`).
- Filter by course and search by name or academic number.
- Each student card shows overall progress, per-course progress, attendance rate, absence rate and latest activity date.
- Student detail sheet includes progress charts, latest grades/quizzes, attendance breakdown and recent attendance records.
- Permitted doctors can enroll/unenroll students and add/edit/delete student attendance records.

### Developer Page

- Dedicated page at `/developer` (also reachable from the profile, appearance page, navigation rail and compact menu).
- Includes the developer's photo, biography and one-tap contact/social links:
  - **Eng. Islam Hamdy** — Full Stack & Flutter Developer
  - Portfolio: <https://islam-portfolio-phi.vercel.app/>
  - GitHub: <https://github.com/Islam412>
  - LinkedIn: <https://www.linkedin.com/in/islam-hamdy-62a94826b/>
  - Facebook: [Islam Hamdy](https://www.facebook.com/people/Islam-Hamdy/pfbid02FXF5z1XE1H55YmmTCX9WxEZLkw34uY44hGGp6n4fFQngG3QEWLjadRYtEBKde6SBl/)
  - Instagram: <https://www.instagram.com/islam_hamdy412>
  - Phone / WhatsApp: `01127782279` — <https://wa.me/201127782279>
  - Email: `islam.124.hamdy@gmail.com`
- Phone and email can be copied to the clipboard with one tap.

---

## Tech Stack and Tools

### Environment

| Tool / Setting | Version / Value |
|---|---|
| Flutter | `3.50.3` (stable, compatible newer versions supported) |
| Dart SDK | `^3.13.1` |
| Android Gradle Plugin | `9.1.1` |
| Gradle Wrapper | `9.5.0` |
| Android `compileSdk` / `targetSdk` | `36` |
| Android build-tools | `36.0.0` |
| Android NDK | `28.2.13676358` |
| Java / Kotlin target | `JVM 17` |
| iOS deployment | Xcode project with Swift Package Manager integration |
| Linux build | Clang, CMake, Ninja, pkg-config, GTK 3 |
| Icon generation | Python 3 + Pillow, SVG sources in `docs/branding/` |
| Core library desugaring | Enabled for `flutter_local_notifications` |

### Packages and Libraries

| Package | Version | Purpose |
|---|---:|---|
| `flutter_riverpod` | `^2.6.1` | State management and dependency injection |
| `go_router` | `^16.0.0` | Declarative routing and permission redirects |
| `shared_preferences` | `^2.3.3` | Local-first data persistence |
| `path_provider` | `^2.1.5` | Local storage paths |
| `http` | `^1.3.0` | AI provider HTTP requests |
| `intl` / `flutter_localizations` | Bundled / `^0.20.2` | Localization, dates and formatting |
| `crypto` | `^3.0.6` | Salted SHA-256 password hashing |
| `uuid` | `^4.5.1` | Unique ID generation |
| `webview_flutter` | `^4.14.1` | Web content rendering |
| `video_player` | `^2.14.1` | Lecture video playback |
| `url_launcher` | `^6.3.2` | Opening developer/social links and external URLs |
| `file_picker` | `^8.3.7` | File and document selection |
| `image_picker` | `^1.2.3` | Camera and gallery access |
| `record` | `^6.2.1` | Audio recording |
| `permission_handler` | `^12.0.1` | Runtime Android permissions |
| `flutter_tts` | `^4.2.5` | Text-to-speech replies |
| `speech_to_text` | `^7.5.0` | Voice input |
| `flutter_local_notifications` | `^19.3.1` | System notifications and sounds |
| `excel` | `^4.0.6` | Excel import/export |
| `archive` | `^3.6.1` | Archive handling |
| `xml` | `^6.6.1` | XML parsing |
| `syncfusion_flutter_pdf` | `33.2.13` | PDF reading/rendering |
| `pdf` | `^3.11.3` | PDF generation |
| `qr` | `^3.0.3` | QR code generation |
| `flutter_lints` | `^6.0.0` | Static analysis rules (dev dependency) |
| `flutter_test` | Bundled | Unit, widget and responsive tests (dev dependency) |

### Fonts and Assets

- **Amiry (Amiri):** Regular, Italic, Bold — primary Arabic/UI typeface.
- **Almarai:** Light, Regular, Bold, ExtraBold — secondary/splash typeface.
- **Montserrat:** used only by `tool/generate_brand_icons.py` when rendering the CIC wordmark into app icons and launch images.
- **Notification tones:** `assets/sounds/tone_chime.wav`, `tone_pulse.wav`, `tone_bell.wav`.
- **Images:** CIC icon/emblem/wide logo, developer photo, and README previews.

### Build and Release Tools

- `flutter analyze` and `flutter test` for quality checks.
- `build_app.sh` and `build_app.bat` for release builds (Android, Linux, macOS, iOS, Windows).
- `run_app.sh`, `run_app.bat`, and `run_app.command` for quick local runs.
- `tool/generate_brand_icons.py` for generating all platform launcher icons and launch images.
- Optional Android release signing via `android/key.properties` (git-ignored); builds automatically fall back to debug signing when it is absent.
- Gradle wrapper + Android Gradle Plugin configuration in `android/`.
- Xcode project generated for iOS with Swift Package Manager (`ios/Runner.xcworkspace`).

---

## Project Structure

```text
canadian_institute_app/
├── lib/
│   ├── app.dart / main.dart          MaterialApp.router, theme, locale and direction
│   ├── core/                         config, enums, permissions, system tables, theme,
│   │                                 translations, locale, appearance, AI settings, animations
│   ├── data/                         models.dart and mock_data.dart
│   ├── routing/                      router.dart (go_router + access control)
│   ├── services/                     AI, auth, academic number, storage, media, notifications,
│   │                                 TTS, PDF export, import, generator, grading, analytics
│   ├── state/                        app_controller.dart (central state + persistence + audit)
│   └── ui/
│       ├── ai/                       ai_assistant_page.dart
│       ├── auth/                     login_page.dart
│       ├── common/                   shell, widgets, table selector, charts, QR
│       ├── features/                 permissions, admin, student, doctor, technical,
│       │                             operations, groups, import, attendance, live, generator
│       ├── home/                     dashboard_page.dart, profile_page.dart
│       ├── notifications/            notifications_page.dart
│       ├── settings/                 appearance_page.dart, database_page.dart, developer_page.dart
│       └── splash/                   splash_page.dart
├── assets/
│   ├── fonts/                        Amiri, Almarai, license files
│   ├── sounds/                       notification and meeting tones
│   └── images/                       CIC icon/emblem/logo, developer photo
├── docs/
│   ├── branding/                     SVG sources (icon, emblem, foreground, wide logo)
│   └── images/                       README screenshots, app icon and logo previews
├── test/                             unit, widget, localization, splash and responsive tests
├── tool/generate_brand_icons.py      platform icon and launch image generator
├── android/ ios/ linux/ macos/ windows/   platform projects and permissions
├── releases/
│   ├── android/                      MyCIC-release*.apk
│   ├── ios/                          MyCIC-ios-source*.zip
│   ├── linux/                        MyCIC-linux-x64* release bundle and archive
│   └── latest/                       Latest exported Android, iOS, Linux and docs snapshot
├── build_app.sh / build_app.bat      release build scripts
├── run_app.sh / run_app.bat / run_app.command   run scripts
├── AGENTS.md                         contributor/agent guide (read before editing)
├── CHANGELOG.md                      append-only release history
├── RUN_APP.md                        platform build/run guide
└── README.md
```

---

## Installation and Setup

### Prerequisites

| Platform | Requirements |
|---|---|
| All platforms | Flutter `3.50.3` or compatible newer, Dart `^3.13.1`, Git |
| Android | Android SDK with `compileSdk 36`, build-tools `36.0.0`, NDK `28.2.13676358`, JDK 17, accepted SDK licenses (`sdkmanager --licenses`) |
| iOS | macOS with Xcode and CocoaPods/Swift Package Manager; an Apple Developer team for device signing |
| Linux | Clang, CMake, Ninja, pkg-config, GTK 3 development packages |
| Windows | Windows 10/11, Visual Studio 2022 with “Desktop development with C++”, Developer Mode enabled |
| macOS | Xcode and command-line tools |
| Web (optional) | Chrome or Edge; camera/microphone/notifications have limited support |

### Get Started

```bash
# 1. Clone the repository (replace with your repository URL)
git clone <your-repository-url> canadian_institute_app
cd canadian_institute_app

# 2. Install Flutter packages
flutter pub get

# 3. Check tools and connected devices
flutter doctor
flutter devices
```

### Run the App

```bash
# Run on the default connected device
flutter run

# Or use the platform helper scripts
./run_app.sh                 # auto-select platform
./run_app.sh android         # Android device/emulator
./run_app.sh linux           # Linux desktop
./run_app.sh windows         # Windows desktop
./run_app.sh macos           # macOS desktop
./run_app.sh ios             # iOS simulator (macOS)
./run_app.sh web             # Web browser
./run_app.bat                # Windows menu
./run_app.command            # macOS menu
```

### Build Android Release APK

```bash
# Option A: helper script
./build_app.sh android

# Option B: direct Flutter command
flutter build apk --release
```

Outputs:

```text
build/app/outputs/flutter-apk/app-release.apk
build/app/outputs/flutter-apk/app-release-v1.9.0+14.apk
releases/android/MyCIC-release.apk
releases/android/MyCIC-release-v1.9.0+14.apk
```

**Release signing:**

1. Create a keystore outside the repository.
2. Create `android/key.properties` (already git-ignored) with:

```properties
storeFile=/absolute/path/to/your-keystore.jks
storePassword=your-store-password
keyAlias=your-key-alias
keyPassword=your-key-password
```

3. Run `flutter build apk --release` again. The Gradle config automatically uses the release signing config when `key.properties` exists, and falls back to debug signing when it does not. Never commit keystores or passwords.

### Build iOS Release (macOS + Xcode)

The iOS project, updated CIC AppIcon set, dark LaunchScreen, assets and source are packaged in:

```text
releases/ios/MyCIC-ios-source-v1.9.0+14.zip
releases/ios/MyCIC-ios-source.zip
```

On a Mac with Xcode:

```bash
unzip MyCIC-ios-source-v1.9.0+14.zip -d MyCIC-ios
cd MyCIC-ios
flutter pub get

# Unsigned verification build
flutter build ios --release --no-codesign

# Open the workspace, set Team + Bundle ID, then Product > Archive > Distribute App
open ios/Runner.xcworkspace
```

> An `.ipa` cannot be compiled on Linux because Xcode is macOS-only. The source archive is ready for the final signing/archive step on a Mac.

### Build Linux Release

```bash
./build_app.sh linux
# or
flutter build linux --release
```

Outputs:

```text
build/linux/x64/release/bundle/canadian_institute_app
releases/linux/MyCIC-linux-x64/
releases/linux/MyCIC-linux-x64-v1.9.0+14.tar.gz
```

### Build Windows and macOS

```bash
# Windows (from Windows with Visual Studio C++ tools)
# Or unpack releases/desktop/MyCIC-Windows-desktop-source.zip on Windows and run:
flutter pub get
flutter build windows --release
./build_app.bat windows

# macOS (from macOS with Xcode)
# Or unpack releases/desktop/MyCIC-macOS-desktop-source.zip on macOS and run:
flutter pub get
flutter build macos --release
./build_app.sh macos
```

> Windows `.exe` and macOS `.app` binaries require their respective host toolchains (Windows/Visual Studio and macOS/Xcode) and cannot be compiled on a Linux host. Ready-to-build desktop source bundles for both platforms are exported in `releases/desktop/` and `releases/latest/`.

### Current Release Artifacts

Everything exported for version `1.9.0+14` lives in `releases/`:

| Platform | File | Notes |
|---|---|---|
| Android | `releases/latest/MyCIC-Android-v1.9.0+14.apk` | 73 MB, debug-signed automatically, ready to install |
| Android (original path) | `releases/android/MyCIC-release.apk` | Latest APK copy tracked by the repository |
| iOS | `releases/latest/MyCIC-iOS-source-v1.9.0+14.zip` | 5 MB source bundle with icons + LaunchScreen; build IPA on macOS |
| Linux | `releases/latest/MyCIC-Linux-x64-v1.9.0+14.tar.gz` | 14 MB self-contained Linux bundle archive |
| Windows desktop | `releases/desktop/MyCIC-Windows-desktop-source.zip` | Ready-to-build Windows desktop project (`flutter build windows --release` on Windows + Visual Studio C++); versioned copy in `releases/latest/` |
| macOS desktop | `releases/desktop/MyCIC-macOS-desktop-source.zip` | Ready-to-build macOS desktop project (`flutter build macos --release` on macOS + Xcode); versioned copy in `releases/latest/` |
| Docs | `releases/latest/AGENTS.md`, `CHANGELOG.md`, `README.md`, `RUN_APP.md`, `RELEASE_INFO.md` | Latest documentation snapshot |
| Checksums | `releases/latest/SHA256SUMS.txt` | SHA-256 hashes of the three release archives |

---

## Configuration and Local Data

### AI Setup

1. Open the **Ki** page.
2. Tap the settings (tune) icon at the top.
3. Choose a provider:
   - `Free instant AI (no key)` — default; no configuration required.
   - `Local only (offline)` — local replies only.
   - `Google Gemini`, `Groq`, `OpenRouter`, `Hugging Face`, or `Custom / any OpenAI-compatible API`.
4. For keyed providers, paste your API key, review the base URL and model name.
5. Tap **Test connection**, then save.

The free provider tries the endpoints listed in `AppConfig.freeAiEndpoints` in order. If they all fail, the app automatically returns a local response and displays the error reason. API keys are saved locally under `ai.*` and are never committed to the repository.

### Storage and Backup

| Data | Storage |
|---|---|
| App data | `SharedPreferences` under `ci_v1_*` |
| Language | `ci_locale` |
| Appearance | `appearance.background`, `appearance.dark`, `appearance.scale`, `appearance.accent` |
| AI settings | `ai.*` |
| Media and attachments | Local files managed by `MediaStore` (not stored as base64 in preferences) |
| Backup | JSON export/import from the Database screen (`/database`) |

Passwords use a random salt and a salted SHA-256 digest via `lib/services/auth_service.dart`. The academic number is immutable, sealed, unique and restored automatically if tampered with (`lib/services/academic_number_service.dart`).

### Android Permissions

Declared in `android/app/src/main/AndroidManifest.xml`:

- `INTERNET`
- `CAMERA`
- `RECORD_AUDIO`
- `MODIFY_AUDIO_SETTINGS`
- `POST_NOTIFICATIONS`
- `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_AUDIO`
- `READ_EXTERNAL_STORAGE` (up to Android 12)
- `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_CONNECT`
- `VIBRATE`

Sensitive permissions are requested at runtime with `permission_handler` and are used only for attachments, audio recording, speech input, meetings and notifications.

---

## Testing and Quality

```bash
flutter analyze
flutter test
```

Current results:

- `flutter analyze`: **no errors or warnings** (only SDK deprecation info notices for the existing Material import style).
- `flutter test`: **63 tests passing**, covering:
  - Core logic: academic numbers, schedule rules, attendance analytics, quiz analytics, grading.
  - Notifications: JSON route/read receipts, per-user read state, role targeting, clearing only the current account's items.
  - Router stability: GoRouter identity never changes on app-state updates and the assistant keeps its state while messages/notifications update;
  - Responsive People page cards: mobile cards flow with full-width text and a compact action row instead of squeezing names/subtitles.
  - Security: salted password hashing, legacy migration, owner account, password change/reset.
  - Permissions: groups, direct grants, explicit denials, system table selection and route gating.
  - AI: default free provider configuration, local replies and missing-key fallback.
  - Localization: language switching, dynamic translation patterns, `AppTextField`, full English audit of 38 pages.
  - UI: splash emblem/animation, developer page, appearance controls (language, dark mode, font family, card radius, accent presets, custom color sheet, notification tone selection), permission page, account creation flow.
  - Responsive layout: 320×640, 360×800, 768×1024, 1440×900, and small screens at 115% font scale for every page and role shell.
- Release builds verified:
  - Android APK built successfully for `1.9.0+14`.
  - Linux release bundle built successfully.
  - iOS source archive prepared and verified for Xcode.

---

## Developer

<div align="center">
  <img src="assets/images/islam_hamdy.jpg" alt="Eng. Islam Hamdy" width="140" />
</div>

**Eng. Islam Hamdy** — Full Stack & Flutter Developer

- Portfolio: <https://islam-portfolio-phi.vercel.app/>
- GitHub: <https://github.com/Islam412>
- LinkedIn: <https://www.linkedin.com/in/islam-hamdy-62a94826b/>
- Instagram: <https://www.instagram.com/islam_hamdy412>
- Facebook: [Islam Hamdy](https://www.facebook.com/people/Islam-Hamdy/pfbid02FXF5z1XE1H55YmmTCX9WxEZLkw34uY44hGGp6n4fFQngG3QEWLjadRYtEBKde6SBl/)
- Phone / WhatsApp: `01127782279` — <https://wa.me/201127782279>
- Email: `islam.124.hamdy@gmail.com`

---

## Documentation

- [`AGENTS.md`](AGENTS.md) — complete contributor and AI-agent guide: architecture, non-negotiables, localization rules, security rules and release workflow.
- [`CHANGELOG.md`](CHANGELOG.md) — append-only release history.
- [`RUN_APP.md`](RUN_APP.md) — detailed platform build/run guide (Arabic).
- [`releases/latest/RELEASE_INFO.md`](releases/latest/RELEASE_INFO.md) — current release summary.
- [`docs/branding/`](docs/branding/) — SVG sources for the CIC icon, emblem, Android foreground and wide logo.
- [`tool/generate_brand_icons.py`](tool/generate_brand_icons.py) — reproducible idempotent icon generator.

---

<div align="center">

**My CIC — Canadian Institute Egypt**  
*Internal project. Use and modification are subject to institute policies.*

</div>
