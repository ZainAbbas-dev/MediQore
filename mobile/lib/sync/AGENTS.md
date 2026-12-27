# Flutter offline sync

Follow the [application layout guidance](../AGENTS.md) and the rules inherited from the Android app and repository.

- `lib/sync/`:
  - `sync_api.dart`: the `/auth` (activate, login, refresh, logout) and `/sync` client. `AuthTokens` carries the supervisors and, from activation only, the activation secret. Responses are always decoded as UTF-8.
  - `sync_service.dart`:
    - push sends the outbox in batches of up to 100, highest priority first, then stores each `serverSeq`;
    - pull fetches everything after the last server number seen;
    - records the server refuses stay on the phone, marked with `lastError`, and are sent once more at every later sync (the outbox's retry: a parent that arrives later, an area an admin fixes), in the same order as the rest;
    - `syncNow` saves when it finished (`AppDatabase.lastSyncKey`, phone clock, shown on the home screen and used for the daily reminder only);
    - every edit carries `baseVersion` (the record's `version`); an edit the server holds for the supervisor's Conflict Review (status `conflict`: an edit made on an older version, M3 FE-2) leaves the outbox and gets `conflictId`; the decision arrives by pull, which clears it. `SyncReport.held` counts them.
    - `pullConfig` (in `syncNow`) fetches `GET /sync/config?have=` and keeps the facilities, escalation contact, campaign rounds and a newer Clinical Rules Table in `sync_state`; `AppServices.clinicalRules` prefers a downloaded table newer than the bundled one.
    - An area change clears the old area only when nothing waits or is refused (M1 FE-3).
  - `auto_sync.dart` (M3 FE-2): `AutoSync` syncs while the app is unlocked and `Session.canSync`: after the local save commits when connected, as soon as the network comes back (connectivity_plus), every two minutes while records wait or the last attempt failed (the retry), otherwise every `pullEvery` (10 minutes), and when the app returns to the foreground. `run()` is also the Sync button; it waits for a running background sync, and `Session.sync()` joins a sync that is already running, so the refresh token is never used twice. While unlocked it marks the app open in the `SyncGate`; when the app locks or goes to the background with records waiting, it asks for a background sync (`BackgroundScheduler.syncWhenOnline`).
  - `background_sync.dart` (M3 FE-2): `BackgroundSync.run()` opens the database with the Keystore key (never PIN-derived, LI-8), refreshes the tokens, pushes and pulls, saves the waiting count and closes it. It skips while the app is open or another background sync runs, only pushes after an area change, and stops on 401 or a deactivation, which the app handles at its next sync. `BackgroundScheduler` (`NoBackgroundScheduler` in tests).
  - `background_tasks.dart`: WorkManager on Android: `backgroundTaskDispatcher` (the entry point Android calls) and `WorkmanagerScheduler` (`start()` in `main()`: a periodic task every 15 minutes with a network; `syncWhenOnline()`: a one-off task as soon as there is a network; both retry with a growing delay).
  - `sync_gate.dart`: `SyncGate` marks (`FileSyncGate`: two small files in the app's support folder, ignored after 3 minutes; `MemorySyncGate` for tests).
  - `database_opener.dart` sets `busy_timeout`, because background sync can have the file open at the same moment as the app.
  - `SyncService.uploadImages` (M6 FE-2) sends report pictures after the data rows; one that fails waits for the next sync.
