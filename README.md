# 🧊 Cubie Solver Pro (3x3 Rubik's Cube Visual Solver)

An advanced, resource-efficient mobile application built with **Flutter & Dart** that scans physical 3x3 Rubik's cubes via the device camera, validates physical cube parity, finds a short solution with **Kociemba's Two-Phase Algorithm**, teaches the layer-by-layer method on your own cube, and provides interactive **2D/3D step-by-step visual move guidance** with smooth slice animations.

---

## 📲 Download Pre-Compiled APK (Ready to Install)

Visitors can install Cubie directly without needing Flutter installed or compiling the code manually:

| Architecture | Device Type | Direct Download Link |
| :--- | :--- | :--- |
| **ARM64-v8a** *(Recommended)* | Modern Android Phones (64-bit) | [📥 Download `cubie-solver-v1.3.0-arm64.apk`](https://github.com/kareemaiman/cubie/releases/download/v1.3.0/cubie-solver-v1.3.0-arm64.apk) |
| **ARMv7** | Older Android Devices (32-bit) | [📥 Download `cubie-solver-v1.3.0-armv7.apk`](https://github.com/kareemaiman/cubie/releases/download/v1.3.0/cubie-solver-v1.3.0-armv7.apk) |

> **Upgrading to 1.3.0:** the app ID changed, so 1.3.0 installs as a new app next to an older Cubie. Saved scrambles, calibration and solve times do not carry over. Calibrate again, then uninstall the old one.

All versions are on the [Releases page](https://github.com/kareemaiman/cubie/releases).

> **How to install on Android:**
> 1. Download the `arm64.apk` file on your Android phone.
> 2. Open the file and select **Install** (allow installation from your browser/files if prompted).
> 3. Launch **Cubie** and start scanning!

---

## ✨ New in 1.2.0

- **Speedcubing timer** with inspection, saved times, best and averages.
- **Light theme**, following the phone or chosen in Settings.
- **Arabic**, laid out right to left.

## ✨ New in 1.1.0

- **Scanning in poor light:** readings no longer depend on brightness, are smoothed over several frames, and are re-checked against the six centers. Calibration now reads the camera.
- **Learn to Solve:** your cube solved layer by layer in seven explained stages.
- **Fixed 3D animation:** top and bottom turns no longer shift colors, and the cube is no longer mirrored.
- **New tutorial, icon and look:** animated guide shown on first launch, and one theme across the app.
- The flashlight is now off unless you switch it on, and custom color schemes are saved and drawn correctly.

---

## 🚀 Key Features

### 📷 Guided Camera Scanner & Dual-Vision Engine
- **Live Hardware Camera Viewfinder**: Real-time YUV_420_888 frame sampling with portrait aspect ratio preservation.
- **Poor-Light Handling**: Brightness-independent classification, seven-frame smoothing and a final correction from the six centers. The flashlight is off until you turn it on.
- **6-Color Baseline Calibration Wizard**: Guided 6-step calibration tool that samples your physical cube's specific plastic and saves custom RGB/HSV baseline centroids to SQLite for one-time setup.
- **Manual Color Picker & Grid Override**: Tap any sticker on screen to manually adjust colors before solving.

### 🧠 Kociemba Solving Engine & Physical Validation
- **Two-Phase Kociemba Algorithm**: Generates short solution sequences (at most 30 moves).
- **26-Piece Physical Cube Validation**: Verifies color counts (9 stickers per color), edge/corner parity, and checks against impossible physical permutations before calculating paths.
- **Bidirectional A* Fallback**: High-performance heuristic search fallback for non-standard scrambles.

### 🎮 Interactive 2D & 3D Solution Player
- **Interactive 3D Digital Twin**: Touch-rotatable 3D perspective cube rendered natively using Flutter's `CustomPainter` with 3D projection matrix math.
- **Step 0 Initial Scramble Inspection**: Inspect the unmanipulated scramble before executing move 1.
- **Animated Slice Rotations**: Smooth animated turns with adjustable playback speed.
- **Dual 2D/3D Mode**: Switch instantly between an unfolded 2D Net view and the 3D interactive model.

### 🎨 Custom 6-Center Scheme Setup
- Support for non-standard physical cubes (e.g. Japanese color scheme or customized sticker layouts).
- Automatically computes all 4 adjacent sides for every face once the 6 centers are defined.

### 🎓 Learn to Solve
- Seven beginner stages from your scanned cube to solved, each with its goal and a plain description of every turn.
- Needs many more moves than the quick solution, often over 100, because it solves the way a person learns.

### 🌍 English & Arabic
- Follows the phone's language, or pick one in Settings. Arabic is laid out right to left; cube grids and move sequences stay left to right.

### 🌗 Light & Dark Themes
- Follows the phone by default, or pick Light or Dark in Settings.

### ⏱️ Speedcubing Timer
- Random 20-turn scrambles, optional 15-second inspection with WCA +2 and DNF penalties, hold-and-release start.
- Saved history with best, mean, Ao5 and Ao12. Tap a solve to change its penalty or delete it.

### 📚 3-Tier Algorithm Hub & CFOP Explorer
- **Categorized Algorithm Library**: Explore Beginner (Layer-by-Layer), Intermediate (Intuitive F2L, 2-Look OLL/PLL), and Advanced (Full CFOP) move algorithms, each with step-by-step instructions.
- **Interactive 3D Visualizer**: Run any algorithm against a solved cube or simulate it live against your active scanned scramble.

### 💾 SQLite Persistent Storage & Presets
- Save custom scrambles and benchmark presets (Superflip, Cube-in-Cube, Anaconda, Checkerboard) locally in SQLite.
- Manage calibrated color profiles with 1-tap switching.

### 🧭 Modern Navigation Drawer & Settings Screen
- Clean, uncluttered UI with categorized tools in a sleek Navigation Drawer.
- Dedicated Settings Screen for profile selection and database management.

---

## 🏗️ System Architecture

Cubie is designed following strict modular separation of concerns and maintainability principles (every file strictly $\le 400$ lines):

```
lib/
├── core/
│   ├── config/          # Centralized AppConfig parameterization
│   ├── theme/           # Shared palette and widget styling
│   └── utils/           # Centralized AppLogger & color math helpers
├── domain/
│   ├── models/          # CubeState, CubieModel, CubeColor, Facelet, Move
│   └── validation/      # CubeValidator, ParityChecker & physical rules
├── solver/
│   ├── kociemba_solver.dart # Kociemba Two-Phase & Bidirectional A* solver
│   └── beginner_solver.dart # Layer-by-layer stages for Learn to Solve
├── vision/
│   ├── color/           # Sticker classifier & six-center correction
│   ├── grid/            # Scan grid geometry & frame smoothing
│   ├── hsv/             # HSV Color Segmenter & YUV Live Sampler
│   └── consensus/       # Dual-vision consensus classifier & custom baselines
├── data/
│   └── database/        # SQLite DatabaseHelper (scrambles, profiles, presets)
└── presentation/
    ├── screens/         # CameraScanner, SolutionViewer, ManualInput, Settings, etc.
    ├── widgets/         # Cube3DView, AppDrawer, SavedScramblesModal, Controls
    └── state/           # ScannerProvider state management
```

---

## 🛠️ Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.50 or newer)
- Android Studio / VS Code with Flutter extension
- An Android device or emulator with camera support

### Installation & Run

1. **Clone the repository:**
   ```bash
   git clone https://github.com/kareemaiman/cubie.git
   cd cubie
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run on connected device:**
   ```bash
   flutter run
   ```

4. **Build release APKs:**
   ```bash
   flutter build apk --release --split-per-abi
   ```
   To publish, create your release key once with `scripts/create_release_key.sh`. Without it, builds are signed with the local debug key and are for testing only. Back up the key and its password: updates must be signed with the same key.

---

## 🧪 Automated Testing Suite

The codebase features comprehensive unit, widget, and integration test suites:

```bash
flutter test
```

- **133 tests** covering solver logic, vision algorithms, 3D math, SQLite persistence and UI workflows.
- On Linux the SQLite tests need the `libsqlite3.so` development library.

---

## 🗺️ Roadmap

- [x] Onboarding tutorial redesign with animations.
- [x] End-to-end step-by-step solving sequence (beginner method).
- [x] Speedcubing timer with WCA inspection, personal bests, and Ao5/Ao12 averages.
- [ ] Light / Dark dynamic theme switcher.
- [x] Multi-language (i18n) localization (English / Arabic).
- [x] Data-driven configuration architecture.

---

## 📄 License
This project is open-source under the MIT License.
