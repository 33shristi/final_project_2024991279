# Recipe Explorer

Recipe Explorer is a Flutter app for finding meals and keeping favorite recipes on your device.

**Student** Shristi Taujale · 2024991279

**Flutter** 3.47.2 (stable) · **Dart** 3.13.2

## Features

- Browse meal categories and search for meals by name.
- Open a recipe to see its photo, category, origin, ingredients, quantities, and instructions.
- Tap the heart to save or remove a recipe. Favorites persist locally, and saved ingredients and instructions are available offline.
- Use the bottom navigation to switch between Home, Search, Favorites, and Profile.

Recipe data and meal photos come from TheMealDB. [TheMealDB API documentation](https://www.themealdb.com/documentation)

## Run on Android

Install Flutter and the Android SDK, then start an Android emulator or connect a device with USB debugging enabled. From the project directory, run the following commands.

```sh
flutter pub get
flutter devices
flutter run
```

Choose the Android device if Flutter lists multiple targets. An internet connection is needed to browse, search, and load photos.

If package setup reports a Windows symlink error while you are targeting Android, set `$env:FLUTTER_WINDOWS = 'false'` in that PowerShell session and retry `flutter pub get`.

## Screenshots

Captured from the Flutter web build at a phone-sized viewport.

| Browse categories | Recipe details |
| --- | --- |
| <img src="docs/screenshots/browse.png" width="250" alt="Recipe Explorer category grid and bottom navigation"> | <img src="docs/screenshots/recipe.png" width="250" alt="Recipe photo, origin, ingredients, and favorite button"> |

| Saved favorites | Profile |
| --- | --- |
| <img src="docs/screenshots/favorites.png" width="250" alt="Favorites tab containing a saved recipe"> | <img src="docs/screenshots/profile.png" width="250" alt="Profile tab with the student name and ID"> |

## Checks

```sh
flutter analyze
flutter test
```
