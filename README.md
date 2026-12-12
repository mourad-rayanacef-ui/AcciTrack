# AcciTrack

Accident and Insurance Claims Mobile Application built with Flutter and Firebase.

## Architecture & Key Features

- **State Management:** Riverpod for dependency injection and repositories alongside `flutter_bloc` (`Cubit`) for bounded UI flows (`EmergencyCubit`).
- **Local Storage:** Encrypted offline-first SQLite database via Drift and SQLCipher (`AppDatabase`), synced through an offline command outbox.
- **Localization:** Full English (`en`), French (`fr`), and Arabic (`ar`) support with RTL layout directionality and runtime switching.
- **Backend:** Firebase Authentication, Cloud Firestore, Cloud Storage, and Cloud Functions v2 (TypeScript + Zod validation).
- **External Services:** Live OpenStreetMap map tiles (`flutter_map`) for accident location picking and native phone dialer integration (`url_launcher`).
- **Notifications:** Firebase Cloud Messaging (`firebase_messaging`) with Android notification channels and background message handling, plus local scheduled reminders.

## Repository Layout

- `apps/mobile/` — Flutter Android/iOS client (`proto`, `dev`, `staging`, `prod` flavors)
- `backend/firebase/` — Firestore/Storage security rules, indexes, and Cloud Functions
- `shared/` — Shared claim-form schemas, state machines, and fixtures

## Prerequisites

- Flutter SDK (stable channel, Dart >= 3.5)
- Node.js 20+
- JDK 17
- Firebase CLI

## Running Locally

### Mobile (`apps/mobile`)

```bash
cd apps/mobile
flutter pub get
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

### Tests & Static Analysis

```bash
cd apps/mobile
flutter analyze
flutter test

cd ../../backend/firebase/functions
npm test
```
