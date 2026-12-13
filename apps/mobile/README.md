# CareMind mobile app

The Flutter app of CareMind: an offline-capable memory, medicine and safety
assistant for elderly people with memory problems, their caregivers, and an
admin panel. Android only, portrait, Bangla by default with English.

## Setup

The Flutter version is pinned with FVM (`.fvmrc`: Flutter 3.38.9, Dart 3.10.8).
Prefix every command with `fvm`.

```sh
fvm install
fvm flutter pub get
```

## Run

There is one flavor (production). The app talks to the live API by default.

```sh
fvm flutter run
```

To use a local API instead (for example through `adb reverse tcp:4000 tcp:4000`):

```sh
fvm flutter run --dart-define=API_BASE=http://127.0.0.1:4000/api
```

Build a release APK:

```sh
fvm flutter build apk --release
```

## Code generation and translations

Models use freezed and json_serializable; generated files are committed.

```sh
fvm dart run build_runner build --delete-conflicting-outputs
```

Strings live in `lib/core/l10n/app_bn.arb` and `app_en.arb`. After editing them:

```sh
fvm flutter gen-l10n
```

## Checks

```sh
fvm dart format lib test
fvm flutter analyze
fvm flutter test
```

Every screen has a widget test across phone sizes (320, 360, 412 dp) and text
scales (0.85 to 2.0) without the app's text-scale clamp.

## Structure

Feature-first Clean Architecture with Riverpod, go_router and Dio.

```
lib/
  main.dart            entry point, calls bootstrap
  app/                 bootstrap, App widget, router, caregiver shell,
                       push messaging, offline sync
  core/                theme, l10n, network, storage, notifications,
                       navigation helpers, shared widgets, animations
  features/<feature>/
    data/              repositories (Dio), DTOs, device services
    domain/            entities and repository contracts
    presentation/      pages, modals, widgets, state (Riverpod), routes
```

Features: auth, caregiver_dashboard, caregiver_more, alerts, medicines,
reminders, memories, care_space, reports, profile, mood, calm, reminisce,
ai_chat, sos, elderly_home, admin.

## Navigation

Every screen, in-page tab, dialog, bottom sheet and drawer has its own path
(`lib/core/navigation/app_paths.dart`), so any of them opens directly with
its parents beneath it.

- Caregiver: bottom navigation with Home, Medicine, Memory and More
  (`/caregiver/...`).
- Elderly: a single home screen (`/elderly`) with a drawer (`/elderly/menu`).
- Admin: Users, Audit log and Prompts tabs (`/admin/users`, `/admin/audit`,
  `/admin/templates`) with a drawer.

Notification taps go through one allow-listed resolver
(`lib/core/navigation/deep_link_resolver.dart`) in every app state.

## Offline

Today's medicines, reminders, memories and care contacts are cached on the
phone. Medicines, reminders and memories added offline are queued and sent
on the next sign-in or when the app returns to the foreground
(`lib/app/offline_sync.dart`). Sign-out clears all of this person's data.
