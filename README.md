# Mileage Tracker

A premium Flutter mileage tracker app with local-first storage. Track daily trips and fuel logs per vehicle, view a dashboard with totals and trends, and manage your vehicles and appearance settings.

## What’s Included

- **Daily Tracker**: Add daily trip entries (start km → end km), optional notes, swipe-to-delete, and a simple daily stats view.
- **History (Fuel Logs)**: Add fuel logs for a vehicle using either odometer mode (auto-compute distance from last log) or distance mode, track fuel amount, optional fuel price and notes, and swipe-to-delete.
- **Dashboard (Stats)**: Key metrics (avg mileage, total cost, total distance, total fuel) plus a mileage trend chart.
- **Vehicles**: Add/edit/delete vehicles and mark a favorite (used as the default selection in log entry sheets).
- **Mileage Calculator**: Quick calculator for mileage and optional cost/km.
- **Settings**: Theme mode (system/light/dark) persisted locally, plus “clear all data” (vehicles + fuel logs).

## Tech Stack

- **Flutter (Material 3)**
- **State management**: Riverpod
- **Local database**: SQLite via `sqflite`
- **Charts**: `fl_chart`

## Project Structure

The code is organized by feature (vertical slices) with a shared `core/` and `data/` layer:

```
lib/
	main.dart
	core/
		constants/
		theme/
		utils/
		widgets/
	data/
		datasources/
			local/
				daos/
				database_helper.dart
		models/
	features/
		daily_tracker/
		history/
		home/
		settings/
		stats/
		vehicles/
```

## Data & Persistence

Data is stored locally in SQLite (`mileage_tracker.db`) using `sqflite`. Foreign keys are enabled.

### Tables (high level)

- **vehicles**: name/type/model/registration/photo, favorite flag, and `next_service_odometer`.
- **fuel_logs**: per-vehicle fuel entries with distance, fuel, computed mileage, optional pricing, optional odometer, full-tank flag, and date.
- **daily_logs**: per-vehicle day trips with date, start/end km, computed distance, optional notes.
- **settings**: simple key/value storage (currently used for `theme_mode`).

## Running Locally

### Prerequisites

- Flutter SDK (project targets Dart `>=3.3.0 <4.0.0`)
- A configured platform toolchain (Android Studio for Android, Xcode for iOS/macOS, etc.)

### Install dependencies

```bash
flutter pub get
```

### Run

```bash
flutter run
```

### Tests

```bash
flutter test
```

### Analyze

```bash
flutter analyze
```

## Notes / Current Limitations

- **Export Data** in Settings currently shows a “coming soon” message (CSV export is not implemented yet).
- **Units & Formats** options are present as placeholders (currently fixed to km/L in the UI).
- “Clear All Data” removes **vehicles** and **fuel logs**, and keeps **settings** to preserve preferences.

## Troubleshooting

- If you see database errors after schema changes, uninstall the app (or clear app storage) to reset the local database.
- If `flutter pub get` fails, confirm your Flutter SDK is on the stable channel and compatible with Dart 3.3+.
