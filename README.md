# Chore Rotation

A Flutter app for sharing recurring household chores fairly. Create a house or
join one with an invite code, keep up with weekly duties, and track progress
with points and a leaderboard.

## Features

- Email and password sign-in
- Create and join houses with six-character invite codes
- Live house and duty updates backed by Cloud Firestore
- Fair duty assignment based on points, with weekly rotation
- Home, duties, rankings, and house management views
- Light, dark, and system themes

## Run locally

Install Flutter, then fetch dependencies and launch the app:

```sh
flutter pub get
flutter run
```

## Firebase setup

This app uses Firebase Authentication and Cloud Firestore. Configure a Firebase
project with Email/Password sign-in and Firestore enabled. Replace
`lib/firebase_options.dart` with the configuration generated for your project;
for Android, also provide its `google-services.json` in `android/app/`.

## Tech stack

- Flutter and Dart
- Firebase Authentication and Cloud Firestore
- Provider for app state
- Shared Preferences for the saved theme selection
