# PKLin Mobile Application

Cross-platform mobile application for students (siswa) and supervising teachers (guru pembimbing) of PKL, built using **Flutter**.

## Tech Stack
- **Flutter** & **Dart**
- **MVVM** (Model-View-ViewModel) architectural pattern
- **Geolocator** (GPS checking)
- **Camera** (In-app camera validation)
- **PDF & Printing** (Weekly/daily logbook PDF export)
- **Trust Location & Safe Device** (Fake GPS & root detection)

## Planned MVVM Folder Structure
- `lib/models/`: Data classes & JSON serialization
- `lib/viewmodels/`: Business logic and UI state management (connecting services to views)
- `lib/views/`: Screen UIs and widget components
- `lib/services/`: HTTP API calls, location checking, storage helpers, etc.
- `lib/utils/`: Theme styling tokens, constants, custom helpers
- `assets/`: Fonts (Space Grotesk, Plus Jakarta Sans, JetBrains Mono) & static icons

## Getting Started

1. **Prerequisites:**
   - Flutter SDK installed on local machine (v3.0.0+)
   - Android Studio / VS Code with Dart & Flutter extensions

2. **Setup:**
   ```bash
   flutter pub get
   ```

3. **Run Application:**
   ```bash
   flutter run
   ```
