# ParkCommute

A prototype mobile app for checking MRT station parking availability and holding a bay for 10 minutes. Built for a university Software Engineering and Project Management group project.

> Prototype only. Bay counts and gates are simulated, and station capacities are made up.

## Features
- Email/password sign-in, with an optional vehicle plate
- Live availability with Available, Filling Fast and Full badges
- 10-minute reservation, one active hold per user
- Countdown pass with simulated gate check-in and cancel
- Demo controls to simulate cars entering and leaving

## Tech stack
Flutter (Dart), Firebase Authentication and Cloud Firestore.

## Project structure
```
lib/
  app/          app setup and navigation
  models/       Station, Reservation, AppUser
  services/     authentication and reservation transactions
  features/     auth, stations, pass, profile
  simulation/   demo controls
firestore.rules
```

## Run it
You need Git, Flutter and Chrome (or an Android emulator).

```bash
git clone https://github.com/ORG_NAME/parkcommute.git
cd parkcommute
flutter pub get
flutter run -d chrome
```

Register in the app, then ask the project lead to approve your account. Restart the app afterwards.

## Using your own Firebase project
Outside the team? Create a Firebase project, enable Email/Password, create a Firestore database, run `flutterfire configure`, and publish `firestore.rules`. Then add your User UID as a document ID in an `allowed` collection.

## Demo
1. Tap **Simulate**, then **Add sample stations**.
2. Use **Car in** and **Car out** to change availability.
3. With two approved accounts, try to reserve the single Putrajaya Sentral bay. Only one should succeed.
4. Try check-in, cancel and expiry.

## Contributing
1. Pick an Issue and update `main`.
2. Create a branch: `git checkout -b feature/short-name`
3. Run `flutter analyze` and test your change.
4. Open a pull request and get one approval before merging.

## Security
- Only approved accounts can access stations and reservations.
- Firebase config files are included on purpose. Access is controlled by sign-in and Firestore rules.
- Never commit service account keys, signing keys, passwords or `.env` files.
- Never switch Firestore to test mode.

## Known limitations
- Holds expire only while the owner's app is running.
- The countdown relies on the device clock.
- Approved users can change station counts. The rules are for demonstration, not production.

## Team
| Name | Role |
|---|---|
| Poh Kok Hao | Product Owner |
| Shawn Song-Yang Hee | Scrum Master |
| Tye Zi Li | UI/UX Developer |
| Lim Ye Xuan | Database Developer |
| Chong Yu Ming | Integration and Testing Developer |