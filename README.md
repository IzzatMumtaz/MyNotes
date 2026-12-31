# MyNotes

**"Catatan harian yang simpel"** — A clean, minimalist, 100% offline daily notes app built with Flutter (Material Design 3) for Android.

> Note: The in-app UI is written in **Bahasa Indonesia**, while this README is provided in English for easier onboarding and documentation.

---

## Overview

MyNotes is designed for distraction-free daily text journaling with complete privacy:

- **100% Offline & Local** — No backend, API, account/login, or cloud sync. Every note stays on your device.
- **Text-Only Simplicity** — Focused purely on a title (up to 80 characters) and body (up to 2,000 characters), with no photo, audio, video, or file attachments.
- **Privacy First** — Optional biometric lock (fingerprint/face) with device PIN/pattern fallback, automatically locking when you reopen the app from the background.
- **Daily Reminders** — Customizable local repeating notifications to remind you to write each day.
- **Light & Dark Mode** — Calm cream-and-teal light palette (`#F8F6F1` & `#2F6F6B`) plus a comfortable dark mode for night-time reading.

---

## Features & Screens

1. **Biometric Lock Screen** (`BiometricLockScreen`)
   - Appears automatically on app launch and resume (`AppLifecycleState.resumed`) when **Kunci Biometrik** is enabled.
   - Supports fingerprint/face unlock as well as a **"Gunakan PIN / Pola Perangkat"** fallback.
2. **Home / Notes List** (`HomeScreen`)
   - Displays today's date in Indonesian format.
   - Real-time search across note titles and bodies.
   - Period filter chips: **Semua** (All), **Hari ini** (Today), **Minggu ini** (This week), and **Pilih tanggal** (Date Picker).
   - Cards sorted from newest to oldest, showing a date badge, title, 2-line preview, and creation time.
3. **Note Editor — Create / Edit** (`NoteEditorScreen`)
   - Auto-filled, read-only creation date and time.
   - Live character counters (80 max for title, 2,000 max for body) with validation feedback.
4. **Note Detail** (`NoteDetailScreen`)
   - Full note view showing creation timestamp and last-modified timestamp (if edited).
   - Quick **Ubah** (Edit) and **Hapus** (Delete) actions in the app bar.
5. **Delete Confirmation Dialog** (`DeleteConfirmDialog`)
   - Prevents accidental deletion by asking for confirmation and showing the title of the note to be removed.
6. **Settings** (`SettingsScreen`)
   - **Security (`KEAMANAN`)**: Toggle biometric app lock (automatically disabled if the device has no screen lock or biometrics configured).
   - **Reminder (`PENGINGAT`)**: Enable/disable daily reminders and pick your preferred notification time (default `20:00`).
   - **Appearance (`TAMPILAN`)**: Switch between light and dark mode immediately.
   - **About (`TENTANG`)**: App version and privacy summary.

---

## Tech Stack

| Purpose | Package |
| --- | --- |
| Local Database | `sqflite`, `path` |
| Local Preferences | `shared_preferences` |
| Biometric Auth | `local_auth`, `local_auth_android` |
| Local Notifications | `flutter_local_notifications`, `timezone` |
| Indonesian Date Formatting | `intl`, `flutter_localizations` |

---

## Project Structure

```text
lib/
├── database/
│   └── database_helper.dart       # SQLite CRUD helper (table: catatan)
├── models/
│   └── catatan.dart               # Note data model & ISO 8601 helpers
├── screens/
│   ├── biometric_lock_screen.dart # Biometric & PIN/pattern lock screen
│   ├── home_screen.dart           # Notes list, search & period filters
│   ├── note_detail_screen.dart    # Full note viewer with edit/delete actions
│   ├── note_editor_screen.dart    # Create/edit note form & validation
│   └── settings_screen.dart       # Security, reminder, theme & about settings
├── services/
│   ├── biometric_service.dart     # local_auth wrapper & error mapping
│   ├── notification_service.dart  # Daily scheduled local notifications
│   └── preferences_service.dart   # SharedPreferences wrapper
├── theme/
│   └── app_theme.dart             # Material 3 light & dark themes
├── utils/
│   └── date_formatter.dart        # Indonesian date/time formatting helpers
├── widgets/
│   ├── delete_confirm_dialog.dart # Delete confirmation dialog
│   └── note_card.dart             # Note summary card with date badge
└── main.dart                      # App entry point, theme & lifecycle lock gate
```

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (tested with Flutter `3.47.9` / Dart `3.13.7`)
- Android Studio / Android SDK (minimum Android API level **23**)
- An Android emulator or physical device with USB Debugging enabled

### Installation & Running

1. **Clone the repository**
   ```bash
   git clone https://github.com/IzzatMumtaz/MyNotes.git
   cd MyNotes
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Check connected devices**
   ```bash
   flutter devices
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

5. **Run analyzer & tests**
   ```bash
   flutter analyze
   flutter test
   ```

6. **Build a debug APK** *(optional)*
   ```bash
   flutter build apk --debug
   ```

---

## How to Use

1. **Create a Note**: On the **Catatan** tab, tap the teal **`+`** button in the bottom-right corner, enter a title and body, then tap **Simpan** or **Simpan Catatan**.
2. **Search & Filter**: Type in the search bar to filter notes by title or content in real time, or tap the chips (**Semua**, **Hari ini**, **Minggu ini**, **Pilih tanggal**) to narrow by date.
3. **Read, Edit, or Delete**: Tap any note card to open its detail view. From the top bar, choose **Ubah** to edit or **Hapus** to permanently delete (confirmed via dialog).
4. **Enable Biometric Lock**: Open the **Pengaturan** tab and toggle **Kunci Biometrik**. You will be prompted to verify once before it activates.
   > *On an Android Emulator*: configure a screen lock (PIN/pattern) and enroll a fingerprint under **Settings → Security**, then use **Extended Controls → Fingerprint** to simulate touching the sensor.
5. **Set a Daily Reminder**: In **Pengaturan**, toggle **Pengingat Harian**, grant notification permission when prompted, and tap **Waktu Pengingat** to choose your preferred time (defaults to `20.00`).
6. **Switch to Dark Mode**: Toggle **Mode Gelap** in **Pengaturan** to immediately change the app theme.

---

## Local Storage Schema

### SQLite Table: `catatan`

| Column | Type | Notes |
| --- | --- | --- |
| `id` | `INTEGER` | Primary Key, `AUTOINCREMENT` |
| `judul` | `TEXT NOT NULL` | Max 80 characters |
| `isi` | `TEXT NOT NULL` | Max 2,000 characters |
| `dibuat_pada` | `TEXT NOT NULL` | ISO 8601 (e.g. `2026-11-27T09:15:00`) |
| `diubah_pada` | `TEXT` | Nullable; set when a note is edited |

### SharedPreferences Keys

- `biometric_enabled` (`bool`, default: `false`)
- `reminder_enabled` (`bool`, default: `false`)
- `reminder_hour` (`int`, default: `20`)
- `reminder_minute` (`int`, default: `0`)
- `dark_mode` (`bool`, default: `false`)
