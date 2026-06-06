# Time Tracker App 🕐

A Flutter-based time tracking application that helps users monitor time spent on different tasks and projects. Data is saved locally, ensuring entries persist across app sessions.

## Features

- 📋 **View time entries** — See a list of all logged time grouped by project
- ➕ **Add time entries** — Log time with project, task, duration, date, and notes
- 💾 **Local storage** — All data saved locally using SharedPreferences (works offline)
- 📁 **Group by project** — Understand how much time is spent per project
- 🗑️ **Delete entries** — Remove incorrect or unnecessary time entries
- ⚙️ **Manage projects & tasks** — Add, view, and delete projects and tasks from settings

## Screenshots

> Add screenshots here after running the app

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter (Dart) |
| State Management | Provider + ChangeNotifier |
| Local Storage | SharedPreferences |
| Date Formatting | intl |
| Collection Utilities | collection |

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── models/
│   ├── project.dart                   # Project model
│   ├── task.dart                      # Task model
│   └── time_entry.dart                # TimeEntry model
├── providers/
│   └── time_entry_provider.dart       # State management + local storage
├── screens/
│   ├── home_screen.dart               # Main screen with grouped time entries
│   ├── add_time_entry_screen.dart     # Form to add new time entries
│   └── project_task_management_screen.dart  # Settings: manage projects & tasks
└── widgets/
    └── project_summary_card.dart      # Reusable project card with entry list
```

## Getting Started

### Prerequisites

- Flutter SDK 3.32+
- Dart SDK 3.8+
- Chrome (for web) or Visual Studio Build Tools (for Windows desktop)

### Installation

1. Clone the repository
   ```bash
   git clone https://github.com/Vimal-Antony-J/Time-Tracker-App---Using-Flutter-.git
   cd Time-Tracker-App---Using-Flutter-
   ```

2. Install dependencies
   ```bash
   flutter pub get
   ```

3. Run the app
   ```bash
   # Run on Chrome
   flutter run -d chrome

   # Run on Windows desktop
   flutter run -d windows
   ```

## User Stories Implemented

1. View a list of time spent on different tasks
2. Add a time tracking entry with project, task, total time, date, and notes
3. Entries saved locally to preserve them across app sessions
4. Group time by projects to understand time distribution
5. Delete a time entry to remove incorrect or unnecessary data
6. Manage projects and tasks in app settings

## Dependencies

```yaml
provider: ^6.1.1          # State management
shared_preferences: ^2.2.2 # Local storage
intl: ^0.19.0              # Date formatting
collection: ^1.18.0        # Grouping utilities
```

## License

This project is for educational purposes.