# Hotel Reservation App

TMA3084 Software Engineering Laboratory, Group G02, Lab 06 to Lab 08.
Firebase project ID: `hotel-reservation-app-a450f`

[![CI](https://github.com/humairahmr/TMA3084_G02_103816_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)](https://github.com/humairahmr/TMA3084_G02_103816_Hotel_Reservation_App/actions/workflows/ci.yml)

A Flutter prototype with a booking form (validation, date picker, guest slider,
room type buttons, breakfast switch, policy checkbox) and a room list screen
(expansion panels).

## Features
- **Lab 06:** booking form with validation, date picker, guest slider, room
  type buttons, breakfast switch, policy checkbox and a room list screen.
- **Lab 07:** Firebase Authentication (email sign-up and sign-in),
  reservations saved to Cloud Firestore (`reservations`), hotels read from
  Firestore (`hotels`), Firestore Rules in `firestore.rules`, and one Gemini
  question through Firebase AI Logic (Ask Gemini tab).
- **Lab 08:** MapTiler map centred on FCSIT with tooltips on every button,
  hotel markers from Firestore (`latitude`, `longitude`), Locate me with the
  nearest hotel message, a message when location permission is denied,
  integration test, CI coverage gate (60%) and a signed release on tags.

## Setup
1. Create `.env` in the project root (it is git-ignored):
   ```
   MAPTILER_KEY=your_maptiler_key
   APP_CHECK_DEBUG_TOKEN=token_from_firebase_console
   ```
   The debug token comes from Firebase console > App Check > Apps >
   your Android app > Manage debug tokens. Gemini needs it on the emulator.
2. In the Firebase console, paste `firestore.rules` into Firestore > Rules.

## Run
```
flutter pub get
flutter run
```
On the Hotels tab, tap **Add sample hotels** once if the map is empty.

## Test
```
flutter analyze
flutter test --coverage
flutter test integration_test/app_test.dart   # needs a running emulator
```

## Release
Push a tag that matches `version:` in `pubspec.yaml`:
```
git tag -a v1.0.0 -m "Release 1.0.0"
git push origin v1.0.0
```
The release job builds and signs `app-release.apk` and `app-release.aab`
and attaches them to a GitHub Release. It needs these repository secrets:
`MAPTILER_KEY`, `KEYSTORE_BASE64`, `STORE_PASSWORD`, `KEY_PASSWORD`, `KEY_ALIAS`.
