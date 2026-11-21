# My CIC — Canadian Institute Egypt

A unified mobile platform for students, doctors, administrators, finance staff, and technical support at the Canadian Institute Egypt. The app is local-first by design and can connect the “Ki” assistant to several free AI providers or any OpenAI-compatible API.

**Current version:** `1.2.0+6`  
**Package name:** `com.canadianinstitute.canadian_institute_app`

---

## App Preview

| Home | Weekly Schedule | Ki Assistant |
|---|---|---|
| ![Home](docs/images/dashboard.png) | ![Schedule](docs/images/schedule.png) | ![Ki Assistant](docs/images/ai-assistant.png) |

> These previews are generated inside the project from Flutter widgets and stored in `docs/images/`.

---

## Overview

The app brings together student management, courses, exams, grades, payments, news, meetings, lecture videos, and a hybrid intelligent assistant. Ki works instantly with built-in local replies, and switches to full AI responses once an API key is added from the assistant settings.

The project is **Local-first**: data is stored on the device with `SharedPreferences`, while images and attachments are stored as files through `MediaStore` instead of saving large `base64` strings in local preferences.

---

## Key Features

### Ki AI Assistant

- Instant local replies without internet access or an API key.
- Multiple providers: `Google Gemini`, `Groq`, `OpenRouter`, `Hugging Face`, and any custom OpenAI-compatible endpoint.
- Current models such as `gemini-3.5-flash-lite` with automatic fallbacks.
- Image, file, video, and recorded-audio attachments.
- Microphone input with automatic spoken replies in clear Arabic speech.
- Separate voice settings: auto-speak, speech rate, notification tone, and meeting tone.

### Weekly Schedule

- Shows all lectures for the selected day in one list.
- Displays the room or location, start/end time, and lecture type:
  - `Lecture`
  - `Lab`
  - `Tutorial`
- Automatically sorts by start time.
- Filters by the student’s branch and includes shared lectures.
- The schedule is **read-only for students**; only doctors and administrators can add, edit, or delete entries.

### Academic Management

- Role-specific dashboards.
- Grades, exams, submissions, study materials, lecture notes, and lecture videos.
- Student progress tracking and attendance analytics.
- Meeting calendar, meeting room, and system notifications.
- Academic generator, data import, groups, and operational tools based on permissions.

### Customization and Privacy

- Light, dark, background, and accent color options.
- Arabic and English support.
- Backup and restore from the database screen.
- No API keys are hardcoded in the source; defaults are empty and entered by the user in the app.

---

## Tools and Technologies

### Environment and Language

| Tool | Version / Usage |
|---|---|
| Flutter | `3.47.1` |
| Dart | `^3.13.1` |
| Android Gradle Plugin | Flutter-managed |
| Android compileSdk / targetSdk | `36` |
| Java/Kotlin target | `JVM 17` |
| Core library desugaring | Enabled for `flutter_local_notifications` |

### Main Packages

| Package | Version in `pubspec.yaml` | Purpose |
|---|---:|---|
| `flutter_riverpod` | `^2.6.1` | State management |
| `go_router` | `^16.0.0` | Routing and role-based navigation |
| `shared_preferences` | `^2.3.3` | Local persistence |
| `path_provider` | `^2.1.5` | Storage paths |
| `http` | `^1.3.0` | AI API requests |
| `intl` / `flutter_localizations` | Bundled | Dates, translation, formatting |
| `uuid` | `^4.5.1` | ID generation |
| `webview_flutter` | `^4.14.1` | Web content rendering |
| `video_player` | `^2.14.1` | Lecture video playback |
| `url_launcher` | `^6.3.2` | Opening external links |
| `file_picker` | `^8.3.7` | File selection |
| `image_picker` | `^1.2.3` | Camera and gallery |
| `record` | `^6.2.1` | Audio recording |
| `permission_handler` | `^12.0.1` | Runtime Android permissions |
| `flutter_tts` | `^4.2.5` | Text-to-speech |
| `speech_to_text` | `^7.5.0` | Speech input |
| `flutter_local_notifications` | `^19.3.1` | System notifications and sounds |
| `excel` | `^4.0.6` | Excel import/export |
| `archive` | `^3.6.1` | Archive handling |
| `xml` | `^6.6.1` | XML parsing |
| `syncfusion_flutter_pdf` | `33.2.13` | PDF export |
| `pdf` | `^3.11.3` | PDF generation |
| `qr` | `^3.0.3` | QR generation |
| `flutter_test` | Bundled | Testing |
| `flutter_lints` | `^6.0.0` | Static analysis |

### Fonts and Assets

- `Amiry` font with Regular, Italic, and Bold styles.
- `Almarai` font with Light, Regular, Bold, and ExtraBold weights.
- Notification tones: `tone_chime.wav`, `tone_pulse.wav`, `tone_bell.wav`.
- App icon: `android/app/src/main/res/mipmap-*/ic_launcher.png`.

---

## Project Structure

```text
lib/
├── core/              config, enums, permissions, theme, translations, sound and appearance controllers
├── data/              data models and initial mock data
├── routing/           routes and role-based redirects
├── services/          AI, storage, media, notifications, TTS, and PDF services
├── state/             app state and main controller
└── ui/                pages and shared widgets
    ├── ai/            Ki assistant
    ├── auth/          login
    ├── common/        shell and shared components
    ├── features/      schedule, grades, exams, payments, meetings, lectures
    ├── home/          dashboard and profile
    ├── notifications/ notifications page
    ├── settings/      appearance and database
    └── splash/        splash screen

docs/images/           app previews used in this file
test/                  widget and logic tests
android/               Android configuration and manifest
assets/                fonts and notification sounds
```

---

## Local Setup

### Requirements

- Flutter `3.47.1` or a compatible newer version.
- Dart `^3.13.1`.
- Android SDK with `compileSdk 36` for Android builds.
- A physical Android device or emulator to test permissions, audio, speech, and notifications properly.

### Install

```bash
flutter pub get
```

### Analyze and Test

```bash
flutter analyze
flutter test
```

### Run

```bash
flutter run
```

### Build Android Release APK

```bash
flutter build apk --release
```

Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Current release copy:

```text
build/app/outputs/flutter-apk/app-release-v1.2.0.apk
```

---

## Demo Accounts

All roles use the same demo password:

```text
123456
```

Available roles:

- `student`
- `doctor`
- `admin`
- `finance`
- `technical`

Permissions are enforced in `lib/core/permissions.dart` and `lib/routing/router.dart`. Students cannot modify the weekly schedule or administrative data.

The university-issued academic number is immutable. It is generated once when an account is created, protected with a local integrity seal, kept unique across users, and restored automatically if stored data is tampered with. Academic number editing has been removed from the student profile, admin user management, and imported student accounts. The number, university email account, student code, and phone number can be copied normally from the student profile; the academic number and university email can also be copied from the admin user list.

---

## AI Setup

1. Open the **Ki** page.
2. Tap the settings icon at the top of the page.
3. Choose a provider:
   - `Google Gemini`
   - `Groq`
   - `OpenRouter`
   - `Hugging Face`
   - `Custom / any OpenAI-compatible API`
4. Paste your free API key.
5. Review the API base URL and model name, then save.

If the key is left empty, the app stays in local offline mode. The key is stored only on the device and is sent only to the provider you choose.

---

## Android Permissions

Permissions declared in `AndroidManifest.xml`:

- `INTERNET`
- `CAMERA`
- `RECORD_AUDIO`
- `MODIFY_AUDIO_SETTINGS`
- `POST_NOTIFICATIONS`
- `READ_MEDIA_IMAGES`
- `READ_MEDIA_VIDEO`
- `READ_MEDIA_AUDIO`
- `READ_EXTERNAL_STORAGE` up to Android 12
- `BLUETOOTH`, `BLUETOOTH_ADMIN`, `BLUETOOTH_CONNECT`
- `VIBRATE`

Sensitive permissions are requested at runtime with `permission_handler` and are used only for attachments, audio recording, speech input, and notifications.

---

## Storage and Backup

- Main preference prefix: `ci_v1_*` in `SharedPreferences`.
- Schedule key: `ci_v1_schedule`.
- Images and attachments: local files managed by `lib/services/media_store.dart`.
- Automatic migration converts old `base64` images into files on app startup.
- A JSON backup can be exported and restored from the database page.

---

## Quality Status

- `flutter analyze`: no issues.
- `flutter test`: 21 tests passing.
- `app-release.apk`: build succeeds at roughly `75.2MB`.
- Known non-blocking build warnings:
  - Some plugins apply Kotlin Gradle Plugin.
  - `MaterialIcons` tree-shaking.

---

## Important Notes

- The project does not include a backend; data is local unless synchronization is added later.
- AI integration is optional and depends on a user-provided API key.
- Permissions, audio, speech, and notifications require testing on a real Android device.
- Students do not have schedule-editing controls; add, edit, and delete buttons are completely hidden from them.

---

## License

Internal project for Canadian Institute Egypt. Use and modification are subject to institute policies.
