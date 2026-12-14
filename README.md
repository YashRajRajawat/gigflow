# GigFlow — Task Management for Gig Workers

GigFlow is a cross-platform mobile task management application designed to help gig workers and freelancers organize their assignments, manage deadlines, prioritize work, and track task completion.

Built using Flutter, Riverpod, and Firebase, the application follows Clean Architecture principles to maintain separation of concerns, testability, and maintainability.

Developed as part of the Whatbytes Flutter Developer Internship assignment.

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?logo=firebase&logoColor=black)
![Riverpod](https://img.shields.io/badge/State%20Management-Riverpod-635BDB)
![Tests](https://img.shields.io/badge/Tests-29%20Passing-brightgreen)

## Download

Download the latest Android APK from the
[GitHub Releases](https://github.com/YashRajRajawat/gigflow/releases/tag/v1.0.0) page.

Install the APK on your Android device to try GigFlow
without setting up the Flutter development environment.

## Features

### User Authentication

- Email and password registration and login using Firebase Authentication.
- Form validation and user-friendly authentication error messages.
- Persistent authentication sessions.
- Secure logout and authentication-based navigation.

### Task Management

- Create, view, edit, and delete tasks.
- Assign a title, description, due date, and priority to each task.
- Three priority levels: Low, Medium, and High.
- Mark tasks as completed or incomplete.
- Confirmation before deleting tasks.
- Visual indicators for overdue tasks.

### Filtering and Sorting

- Filter tasks by priority.
- Filter tasks by completion status.
- Combine priority and status filters.
- Automatically sort tasks by earliest due date.
- Reset filters to display all tasks.

### Dashboard

- Overview of total, pending, and completed tasks.
- Task completion progress indicator.
- Real-time task updates using Firestore streams.
- Responsive Material 3 interface.

### Offline Support

- Local caching through Cloud Firestore's persistent offline storage.
- Access previously synchronized tasks without an internet connection.
- Local task changes are queued for synchronization when connectivity is restored.
- User feedback for operations awaiting synchronization.

## Screenshots

| Login | Registration | Dashboard |
|:---:|:---:|:---:|
| <img src="docs/screenshots/login.png" width="230"> | <img src="docs/screenshots/register.png" width="230"> | <img src="docs/screenshots/dashboard.png" width="230"> |

| Create Task | Task Details | Filtering |
|:---:|:---:|:---:|
| <img src="docs/screenshots/create_task.png" width="230"> | <img src="docs/screenshots/task_details.png" width="230"> | <img src="docs/screenshots/filters.png" width="230"> |

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Riverpod | State management and dependency injection |
| Firebase Authentication | User registration and authentication |
| Cloud Firestore | Cloud database and offline persistence |
| Material 3 | User interface design |
| Intl | Date formatting |
| Flutter Test | Automated unit testing |

## Application Architecture

GigFlow follows a feature-first Clean Architecture approach, organizing authentication and task management into independent features.

```mermaid
flowchart TD
    A[Presentation Layer] --> B[Domain Layer]
    A --> C[Riverpod Providers]
    C --> B
    C --> D[Data Layer]
    D --> B
    D --> E[Firebase Authentication]
    D --> F[Cloud Firestore]
    F <--> G[Local Persistent Cache]
```

### Presentation Layer

Contains screens, reusable widgets, controllers, and Riverpod providers responsible for displaying data and handling user interactions.

### Domain Layer

Contains business entities, repository contracts, and use cases. It is independent of Firebase and Flutter UI implementations.

### Data Layer

Contains Firebase data sources, data models, repository implementations, and error mapping. It implements the repository contracts defined in the domain layer.

### State Management

Riverpod manages application dependencies, authentication state, asynchronous operations, real-time task streams, and task filtering.

## Project Structure

```text
lib/
├── main.dart
├── app.dart
├── firebase_options.dart
├── core/
│   ├── errors/
│   ├── theme/
│   └── utils/
└── features/
    ├── auth/
    │   ├── data/
    │   │   ├── datasources/
    │   │   ├── models/
    │   │   └── repositories/
    │   ├── domain/
    │   │   ├── entities/
    │   │   ├── repositories/
    │   │   └── usecases/
    │   └── presentation/
    │       ├── providers/
    │       ├── screens/
    │       └── widgets/
    └── tasks/
        ├── data/
        │   ├── datasources/
        │   ├── models/
        │   └── repositories/
        ├── domain/
        │   ├── entities/
        │   ├── repositories/
        │   └── usecases/
        └── presentation/
            ├── providers/
            ├── screens/
            └── widgets/

test/
└── unit/
    ├── validators_test.dart
    ├── task_entity_test.dart
    └── task_filter_test.dart
```

## Database Structure

Tasks are stored in Cloud Firestore under the authenticated user's unique identifier.

```text
users/
└── {userId}/
    └── tasks/
        └── {taskId}/
            ├── title
            ├── description
            ├── dueDate
            ├── priority
            ├── isCompleted
            ├── createdAt
            └── updatedAt
```

| Field | Data Type |
|---|---|
| title | String |
| description | String |
| dueDate | Timestamp |
| priority | String |
| isCompleted | Boolean |
| createdAt | Timestamp |
| updatedAt | Timestamp |

## Security

Firebase Authentication identifies each user through a unique UID. Firestore security rules restrict task access to the authenticated owner.

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId}/tasks/{taskId} {
      allow read, write: if request.auth != null
                         && request.auth.uid == userId;
    }
  }
}
```

The repository includes Firebase client configuration for application setup. Private service account credentials and signing credentials are excluded from version control.

## Getting Started

### Prerequisites

- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android emulator or physical Android device
- Xcode and macOS for iOS builds

### Installation

1. Clone this repository.

```bash
git clone https://github.com/YashRajRajawat/gigflow.git
cd gigflow
```

2. Install project dependencies.

```bash
flutter pub get
```

3. Connect a device or start an emulator.

```bash
flutter devices
```

4. Run the application.

```bash
flutter run
```

The repository includes the Firebase client configuration used for the assignment. To use a separate Firebase project, configure it using FlutterFire CLI, enable Email/Password Authentication, create a Firestore database, and deploy the included Firestore security rules.

## Testing

The application includes 29 automated unit tests covering critical validation and task management logic.

| Test Category | Tests |
|---|---:|
| Authentication validators | 11 |
| Task entity and immutability | 8 |
| Task filtering and sorting | 10 |
| **Total** | **29** |

All 29 tests passed during development.

Run static code analysis:

```bash
flutter analyze
```

Run automated tests:

```bash
flutter test
```

The filtering tests use Riverpod provider overrides to supply controlled task data without connecting to the live Firebase database.

Manual testing was performed on a physical Google Pixel 10a, covering authentication, task CRUD operations, filtering, sorting, user isolation, and offline behavior.

## Android Release Build

To generate an Android release APK:

```bash
flutter build apk --release
```

The generated APK is available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Platform Support and Limitations

- Android: Implemented and tested on a physical device.
- iOS: Configured for Flutter and Firebase, but not built or tested due to the Windows development environment.
- Offline access uses Firestore's persistent cache rather than a separate local database.
- Pending offline writes require connectivity to synchronize with the backend.

## Future Enhancements

- Task reminders and push notifications.
- Recurring tasks.
- Dark mode support.
- Enhanced productivity analytics.

## Developer

**Yash Raj Rajawat**

CHRIST (Deemed to be University), Bengaluru.

Developed for the Whatbytes Flutter Developer Internship assignment.
