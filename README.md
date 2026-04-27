# Do your Tasks pls

Do your Tasks pls is a Flutter app that helps track tasks by category,
due date, and completion status. Data is stored locally with Hive and
reminders are scheduled with local notifications.

## Features

- Add, edit, delete, and complete tasks
- Categories (School, Personal, Work)
- Optional due dates with reminders
- Search and filter tasks
- Mobile, tablet, and desktop layouts

## Tech Stack

- Flutter (Material 3)
- Hive (local storage)
- Provider (state management)
- flutter_local_notifications + timezone

## Setup

1) Install Flutter and run `flutter doctor`.
2) Get dependencies:

```bash
flutter pub get
```

3) Run the app:

```bash
flutter run
```

## Release Signing (Android)

Create `android/key.properties` and a keystore file to build a release APK.

Example `key.properties`:

```text
storeFile=/absolute/path/to/keystore.jks
storePassword=your-store-password
keyAlias=your-key-alias
keyPassword=your-key-password
```

Then build:

```bash
flutter build apk --release
```
