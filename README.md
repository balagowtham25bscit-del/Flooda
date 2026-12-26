# FLOODA — Flood Preparation and Disaster Management Application

FLOODA is a college software engineering project designed to assist communities, responders, and local authorities with flood preparedness, real-time alert management, shelter coordination, emergency resource tracking, and post-disaster response.

---

## Features

- **Direct-Launch Interactive Dashboard**: Opens immediately without login, featuring an animated water-wave Flood Watch hero card, live metrics, quick actions, and Before/During/After safety protocols.
- **Preparedness Checklist & Automation**: Interactive 72-hour emergency kit checklist with live progress tracking, category filters, automatic local saving (`shared_preferences`), SQLite sync, and reset options (`Clear All` / `Restore Defaults`).
- **Automated Emergency Supply Calculator**: Real-time calculation of water (`1 gal / ~3.8 L` per person/day), meals, power banks, emergency cash, and medical buffers based on household size and days.
- **Interactive Flood Safety Quiz & Family Safety Plan**: Auto-scored quiz based on Ready.gov/NWS standards plus an auto-saved Family Safety Plan with one-tap shareable summary copy.
- **Searchable Flood Safety Articles**: Real-time keyword search with category and phase filters, plus official guidance from Ready.gov (FEMA), NWS (*Turn Around, Don't Drown®*), and CDC/Red Cross.
- **Community Flood Safety Posts**: Share and browse neighbor road updates, supply points, and safety tips with helpful upvotes and offline caching.
- **Shelter & Resource Locator**: Filter open relief camps and medical-aid facilities with live occupancy bars.
- **Incident, SOS & User Activity Tracking**: Submit SOS/incident reports via JSON REST API with offline fallback and a persisted User Activity Log.
- **iPhone 16 Pro Max Web Frame & Android APK**: Run Flutter Web inside an iPhone 16 Pro Max (`430×932`) frame or install the offline-capable `FLOOD.apk`.

---

## REST API Endpoints (C++ Crow + SQLite3)

| Method & Path | Description |
| :--- | :--- |
| `GET /api/health` | Server health and SQLite version |
| `GET /api/alerts`, `POST /api/alerts` | List (optional `?severity=`) and create flood alerts |
| `GET /api/shelters`, `PATCH /api/shelters/<id>` | Filter shelters (`?open=true&medical=true`) and update occupancy |
| `GET /api/checklist`, `PATCH /api/checklist/<id>`, `POST /api/checklist/reset` | Read, toggle, and reset preparedness checklist |
| `GET /api/articles` | Search & filter safety articles (`?q=&category=&phase=`) |
| `GET /api/community`, `POST /api/community`, `POST /api/community/<id>/helpful` | List, create, and upvote community flood safety posts |
| `GET /api/incidents`, `POST /api/incidents` | List and submit flood incident reports |
| `GET /api/sos`, `POST /api/sos` | List and dispatch emergency SOS requests |
| `GET /api/activity`, `POST /api/activity` | Read and log user activity |

---

## Technologies

| Layer | Technology |
| :--- | :--- |
| **Frontend** | Flutter (Dart) + `dart:ffi` |
| **Backend (Desktop/Web)** | C++17 + Crow (`v1.3.5`) + `nlohmann::json` |
| **Backend (Android)** | C++17 + Android NDK (`libflooda_native.so` for `arm64-v8a`, `armeabi-v7a`, `x86_64`) |
| **Build System** | CMake (Ninja) + Gradle |
| **Database** | SQLite3 (embedded in Android APK & C++ server) |
| **Version Control** | Git & GitHub |

---

## Folder Structure

```text
FLOODA/
├── frontend/                   # Flutter (Dart) client application + Android NDK bridge
├── backend/                    # C++17 Crow REST API & FFI native library
│   ├── include/                # C++ headers (database.hpp, routes.hpp, flooda_ffi.h)
│   ├── src/                    # C++ sources (main.cpp, database.cpp, routes.cpp, flooda_ffi.cpp)
│   ├── third_party/            # Vendored SQLite3 amalgamation & nlohmann/json
│   └── CMakeLists.txt          # CMake build configuration
├── FINAL_APK/                  # Final verified universal Android APK & helpers
│   ├── Final_App.apk           # Standalone signed release APK (arm64-v8a, armeabi-v7a, x86_64)
│   ├── OPEN_APK_FOLDER.bat     # Double-click to open FINAL_APK folder
│   ├── BUILD_APK.bat           # Double-click to rebuild release APK
│   ├── APK_TEST_REPORT.txt     # Build, signature, and verification report
│   └── APK_INSTALL_GUIDE.txt   # Mobile installation guide
├── database/                   # SQLite schema (schema.sql) and runtime DB
├── documentation/              # Flood preparedness guide and project docs
├── preview/                    # Interactive iPhone 16 Pro Max preview (index.html, RunPreview.bat)
├── localweb/                   # Local full-stack web launcher in iPhone frame (RunLocalWeb.bat)
├── downloadable-application/   # Sharable release Android build (FLOOD.apk)
├── scripts/                    # Validation & automation scripts (run_all_checks.ps1)
├── testing/                    # Test plans and verification notes
├── FLOODA_Launcher.bat         # Main interactive Windows launcher
├── .gitignore                  # Git ignore rules (build outputs, *.db, *.jks keystores)
└── README.md                   # Project overview, features, and setup instructions
```

---

## Quick Launch (Windows)

Double-click **`FLOODA_Launcher.bat`** at the project root to access:

1. **Interactive iPhone Preview** (`preview\RunPreview.bat`) — Opens the iPhone-frame simulator on `http://127.0.0.1:8090`.
2. **Local Web App + C++ Backend** (`localweb\RunLocalWeb.bat`) — Starts `flooda_server.exe` (`:8080`), Flutter Web (`:8085`), and opens your browser.
3. **Downloadable Android APK** (`downloadable-application\FLOOD.apk`) — Opens File Explorer directly to the sharable release APK.
4. **Full Validation Checks** (`scripts\run_all_checks.ps1`) — Builds the C++ backend, runs `--check`, and runs `flutter analyze` + `flutter test`.

---

## Prerequisites & Installation (Windows)

Ensure the following tools are installed and available in your system `PATH`:

1. **Git**: [https://git-scm.com/download/win](https://git-scm.com/download/win)
2. **Flutter & Dart SDK**: [https://docs.flutter.dev/get-started/install/windows](https://docs.flutter.dev/get-started/install/windows)
   - If Flutter is installed at `C:\src\flutter`, add `C:\src\flutter\bin` to your Windows User/System `PATH` environment variable.
3. **CMake (3.16+)**: [https://cmake.org/download/](https://cmake.org/download/)
4. **C++ Compiler & SQLite3**:
   - **MSYS2 UCRT64** (`g++`, `ninja`, `sqlite3`): [https://www.msys2.org/](https://www.msys2.org/)
     ```powershell
     pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-ninja mingw-w64-ucrt-x86_64-sqlite3
     ```
     Ensure `C:\msys64\ucrt64\bin` is in your `PATH`.
5. **Android SDK** (for Android builds): Installed via Android Studio or command-line tools.
6. *(Optional for Windows Desktop Flutter builds)* **Visual Studio** with the **"Desktop development with C++"** workload: [https://visualstudio.microsoft.com/downloads/](https://visualstudio.microsoft.com/downloads/)

Verify your environment:

```powershell
git --version
flutter doctor
cmake --version
g++ --version
```

---

## Build & Validation Instructions

### 1. Backend (C++ / CMake / SQLite3)

```powershell
# Configure the project
cmake -S backend -B backend/build -G Ninja

# Build the server executable
cmake --build backend/build

# Run initialization check
.\backend\build\flooda_server.exe --check
```

### 2. Frontend (Flutter / Dart)

```powershell
cd frontend

# Fetch Dart dependencies
flutter pub get

# Run static analysis
flutter analyze

# Run unit/widget tests
flutter test

# Run the app (e.g., Chrome or connected Android device)
flutter run
```

---

## GitHub Push Instructions

The local repository is configured with the remote `origin`:

```powershell
# Check repository status
git status

# Stage all initialized project files
git add .

# Create the initial commit
git commit -m "chore: initialize FLOODA project structure, Flutter frontend, and C++ CMake backend"

# Push to GitHub (first push)
git branch -M main
git push -u origin main
```
