# 📦 Offline-First Store Products Flutter App

A production-ready, highly polished **Offline-First Store Products App** built strictly using **Clean Architecture**, **GetX** state management, and an SQLite-based robust caching system.

This application is designed to function completely offline using local cached data, and automatically synchronizes queued user actions when an internet connection is established.

---

## ✨ Key Capabilities

*   **📶 Dual Offline/Online Connectivity handling**: Dynamically checks connection status and renders a top warning banner when internet is unavailable. Optimistic local updates allow seamless actions to continue, queuing operations instantly.
*   **🔄 Persistent Auto-Sync Queue**: Favorites are stored in SQLite and automatically synchronized sequentially upon internet reconnection. Users can manually trigger individual/all retries or delete failed synchronization requests.
*   **⚡ 10-Minute Expiry Cache Logic**: Stores remote product listings locally. Cache is reused if fresh (under 10 minutes) and silently refetched if stale, preventing unnecessary API calls.
*   **📜 Infinite Scroll Pagination**: Loads products in pages of 10. Auto-fetches subsequent pages during scrolling, avoids duplicate network requests, and prevents duplicate SQLite rows.
*   **🔍 Offline-First Debounced Search**: Performs localized queries inside SQLite databases instantly, falling back to Dio API requests if online and cache results are empty.
*   **❤️ Heart Animation Sequence**: Marked items leverage an animated favorite toggle with custom scale-bounce transitions to wow the user.
*   **📭 Rich Aesthetics & Empty States**: Beautiful minimal styling using rounded product cards, soft responsive shadows, clean colors for sync badges, and emoji-based empty states (`📭 No products found`).

---

## 🎨 Design & Badge System

The interface features a modern minimal light theme with responsive color-coded badges to indicate status:
*   🟢 **Synced**: Indicates the data is up-to-date with remote databases (`✔ Synced`).
*   🟠 **Pending Sync**: Indicates modifications are queued locally and will push when online (`⏳ Pending Sync`).
*   🔵 **Syncing...**: Shows active synchronization operations (`🔄 Syncing...`).
*   🔴 **Sync Failed**: Signals network or server synchronization errors (`❌ Sync Failed`).

---

## 🚀 Architectural Blueprint

The codebase strictly adheres to **Clean Architecture** patterns to separate concerns, improve testability, and keep files modular and scalable. Every single code file is kept **strictly under 200 lines**:

```
lib/
├── domain/                  # Enterprise business rules
│   ├── entities/            # Core models (ProductEntity, SyncStatus)
│   ├── repositories/        # Repository abstract contracts
│   └── usecases/            # Isolated business usecases (GetProducts, ToggleFavorite)
├── data/                    # Data access and API configurations
│   ├── datasources/
│   │   ├── local/           # SQLite databases & LocalDataSources
│   │   └── remote/          # Dio networking clients & RemoteDataSources
│   ├── models/              # Serialization models (ProductModel, ProductResponse)
│   └── repositories/        # Concrete implementation of repository contracts
└── presentation/            # User Interface & state controls
    ├── bindings/            # GetX dependency injection bindings
    ├── controllers/         # GetxControllers (ProductController, SyncQueueController)
    ├── pages/               # Views (ProductListScreen, FavoritesScreen, PendingSyncScreen)
    ├── services/            # ConnectivityServices
    └── widgets/             # Reusable UI component modules (AppDrawer, ProductCard, details, dialogs)
```

---

## 🛠️ Tech Stack & Dependencies

*   **Framework**: [Flutter](https://flutter.dev) (Dart SDK `^3.10.3`)
*   **State Management**: [GetX](https://pub.dev/packages/get)
*   **Networking**: [Dio](https://pub.dev/packages/dio) (REST API communication)
*   **Database**: [Sqflite](https://pub.dev/packages/sqflite) (SQLite storage)
*   **State Observer**: [Connectivity Plus](https://pub.dev/packages/connectivity_plus) (Dynamic internet checking)
*   **Logging**: [Logger](https://pub.dev/packages/logger)

---

## ⚙️ Getting Started & Running Code

### 1. Prerequisites
Ensure you have the Flutter SDK installed on your machine. Run the doctor command to verify your configuration:
```bash
flutter doctor
```

### 2. Install Dependencies
Navigate to the root directory and retrieve the required pub packages:
```bash
flutter pub get
```

### 3. Run Static Lint Sweep
Run analysis to ensure there are no compilation warnings, deprecated elements, or formatting issues:
```bash
flutter analyze
```
*Current integrity status:* `No issues found! (ran in 2.7s)`

### 4. Execute Unit Tests
Trigger the complete testing suite to assert that serialization structures and models are operating flawlessly:
```bash
flutter test
```
*Current test sweep:* `All 2 tests passed!`

### 5. Launch the Application
Compile and run the program on your targeted emulator or connected physical device:
```bash
flutter run
```
