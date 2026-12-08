# Repwise Flutter migration

Phase 01: theme and application shell. Original PWA remains untouched.
This is not yet a replacement for the PWA. Do not uninstall the PWA or delete its browser data.

With Flutter installed, from this directory run:
```sh
flutter create --platforms=android --project-name repwise .
flutter pub get
flutter analyze
flutter run
```

Next: port the version-1 JSON schema, validate imported backups before saving, and implement the dashboard using actual data. Preserve routine cycles, recovery, draft sessions, work/warmup sets, timers, cardio, body metrics, history, custom exercises, settings and backup/restore. Native app storage cannot read browser localStorage automatically. Theme selection is currently in memory only. No APK or runtime verification yet.
