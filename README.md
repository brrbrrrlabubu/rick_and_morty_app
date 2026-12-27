# Rick and Morty App

A Flutter application for browsing characters from the Rick and Morty universe.

## Features

- Browse characters with images and basic information.
- View detailed character profiles.
- Check character status, species, gender, origin, and location.
- Add and remove characters from favorites.
- Save favorites locally.
- Search for characters.
- Loading and error states.

## Technologies

- Flutter
- Dart
- Dio
- BLoC
- SharedPreferences
- Rick and Morty API

## Project Structure

The project is organized into three main layers:

- `data` — API requests, models, and local storage.
- `domain` — application logic and entities.
- `presentation` — screens, widgets, and UI.

## Getting Started

Install dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

Run tests:

```bash
flutter test
```

## API

Character data is provided by the [Rick and Morty API](https://rickandmortyapi.com/).

**Project variant:** 3