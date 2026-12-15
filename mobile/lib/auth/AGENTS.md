# Flutter authentication and local session

Follow the [application layout guidance](../AGENTS.md) and the rules inherited from the Android app and repository.

- `lib/auth/` (M1 FE-2, FE-3):
  - `session.dart`: `Session` and its `stage` (activation, createPin, locked, unlocked).
    - `activate(username, password, code)` calls `POST /auth/activate`; nothing is saved until `completeActivation(pin)`, which makes a random 256-bit database key, saves it with the activation secret, the refresh token and the PIN verifier in the `SecureStore`, saves the account, opens the database and syncs (`syncNow`: sends what an earlier version left, downloads the area and records the time, so the home screen shows it as the last sync).
    - `unlock(pin)` works offline. The first wrong PIN leaves two attempts, the second leaves one, and the third and each later wrong PIN start a 30 s wait (`pin.dart`, `pinWait()`). The secure store keeps the count and time. A clock set back restarts the wait, and a correct PIN clears the count.
    - PIN reset: `newResetChallenge()`, `checkResetReply(challenge, reply)` with the activation secret, then `resetPin(pin)`, which opens the app. `changePin(current, pin)` for Settings.
    - `sync()` refreshes the tokens at every sync (M1 FE-2), reading the newest refresh token from the secure store (background sync may have replaced it), and saves the new one with the profile and supervisors that come with it; so a new area or a deactivation arrives at the next sync. It refreshes again once on 401. An area change (M1 FE-3) pushes what waits, clears the old area and pulls the new one (`LocalAccount.dataAreaId`). A refresh token that no longer works throws `NeedsOnlineSignIn`: `signInAgain(password)` (`POST /auth/login`) fixes it, the PIN and records unchanged. `ACCOUNT_INACTIVE` marks the account deactivated and locks: the PIN is refused until `signInAgain` succeeds.
    - `lock()`; `signOut()` only when nothing is waiting: it removes the records, the keys and the account and makes a new installation ID.
    - An earlier version's database (password key, `LegacyAccount`) of the same LHW is moved to the new key with `DatabaseOpener.rekey` at activation; otherwise it is replaced, and `lostUnsyncedRecords` tells the home screen if unsynced records were lost. Another LHW cannot activate while the earlier one's records wait (`AppSettings.pendingRecords`).
  - `secure_store.dart`: `SecureStore`, `KeystoreSecureStore` (flutter_secure_storage, `resetOnError` off) and `MemorySecureStore` for tests.
  - `pin.dart`: `PinVerifier` (PBKDF2-HMAC-SHA256, 60,000 iterations in an isolate, salt and verifier only) and `PinAttempts` with the remaining attempts and retry delay.
  - `pin_reset.dart`: the reply-code formula shared with the API; `test/auth/pin_reset_test.dart` checks the API's test vector.
  - `local_account.dart`: `SessionUser`, `Supervisor`, `LocalAccount` (the activated account) and `LegacyAccount`.
  - `password_key.dart`: PBKDF2 itself, and the earlier versions' password key.
