# Brocplan

The map application for the Brocante du Marais

## Technologies

- Flutter 3.38.3
- Gradle 8.14.2

## Build

### Android

```shell
flutter build apk --release --no-tree-shake-icons
```

### iOS

## Backend

Every backend URL derives from a single base URL in `lib/config/backend_config.dart`.
It can be overridden at build or run time, for example to point at a staging server or to
simulate an unreachable backend:

```shell
flutter run --dart-define=BROCPLAN_BASE_URL=https://staging.example.org/brocvation
```

The app starts from cached or bundled data and refreshes from the server in the background,
so it stays usable when the backend is down. See `handshake-error.md` for the server-side
investigation and checklist.

## Tests

```shell
flutter test
```
