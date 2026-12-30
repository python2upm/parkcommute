# ParkCommute MVP

## Setup
1. Install Flutter, the Firebase CLI and FlutterFire (`dart pub global activate flutterfire_cli`).
2. In this folder: `flutter create . --platforms=android,ios` (adds platform folders).
3. In the Firebase console (Spark plan), enable Email/Password sign-in and create a Firestore database.
4. `flutterfire configure`, then `flutter pub get` and `flutter run`.
5. Paste `firestore.rules` into Firestore > Rules and publish.

Indexes: none needed beyond the defaults (reads are by ID or whole `stations` collection).

## Demo checklist
- Register, tap Simulate, add sample stations.
- Car in / Car out: badges and counts change live.
- Two devices, two accounts: both try to reserve the single Putrajaya Sentral bay. Only one succeeds.
- Check in (bay stays taken), cancel (bay returns), let a hold expire (bay returns).
- After a check-in, use Car out to free the bay.

## Design note
`users/{uid}.activeReservationId` is an added field. It lets the transaction enforce one active hold,
since client transactions cannot run queries.

## Known limits (good for your risk register)
- Expiry runs on the owner's phone. If the app is closed, the bay stays held until they reopen it.
  A production fix is a trusted scheduled job.
- Countdown uses the device clock; a badly wrong clock can get a booking rejected by the rules.
- Rules are demo-grade: a modified client could change counts or clear its own active ID.
