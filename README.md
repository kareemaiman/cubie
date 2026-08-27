# 🧊 Cubie Solver Pro (3x3 Rubik's Cube Visual Solver)

An advanced, resource-efficient mobile application built with **Flutter & Dart** that scans physical 3x3 Rubik's cubes via the device camera, validates physical cube parity, calculates optimal solutions using **Kociemba's Two-Phase Algorithm ($\le 20$ moves)**, and provides interactive **2D/3D step-by-step visual move guidance** with smooth slice animations.

---

## 📲 Download Pre-Compiled APK (Ready to Install)

Visitors can install Cubie directly without needing Flutter installed or compiling the code manually:

| Architecture | Device Type | Direct Download Link |
| :--- | :--- | :--- |
| **ARM64-v8a** *(Recommended)* | Modern Android Phones (64-bit) | [📥 Download `cubie-solver-v1.0.0-arm64.apk`](releases/cubie-solver-v1.0.0-arm64.apk?raw=true) |
| **ARMv7** | Older Android Devices (32-bit) | [📥 Download `cubie-solver-v1.0.0-armv7.apk`](releases/cubie-solver-v1.0.0-armv7.apk?raw=true) |

> **How to install on Android:**
> 1. Download the `arm64.apk` file on your Android phone.
> 2. Open the file and select **Install** (allow installation from your browser/files if prompted).
> 3. Launch **Cubie** and start scanning!

---

## 🚀 Key Features

### 📷 Guided Camera Scanner & Dual-Vision Engine
- **Live Hardware Camera Viewfinder**: Real-time YUV_420_888 frame sampling with portrait aspect ratio preservation.
- **Adaptive Flashlight Default**: Camera torch is activated automatically for uniform lighting across stickers, with an instant manual toggle.
- **6-Color Baseline Calibration Wizard**: Guided 6-step calibration tool that samples your physical cube's specific plastic and saves custom RGB/HSV baseline centroids to SQLite for lighting-independent 1-time setup.
- **Manual Color Picker & Grid Override**: Tap any sticker on screen to manually adjust colors before solving.

### 🧠 Optimal Kociemba Solving Engine & Physical Validation
- **Two-Phase Kociemba Algorithm**: Generates optimal solution sequences of 20 moves or fewer.
- **26-Piece Physical Cube Validation**: Verifies color counts (9 stickers per color), edge/corner parity, and checks against impossible physical permutations before calculating paths.
- **Bidirectional A* Fallback**: High-performance heuristic search fallback for non-standard scrambles.

### 🎮 Interactive 2D & 3D Solution Player
- **Interactive 3D Digital Twin**: Touch-rotatable 3D perspective cube rendered natively using Flutter's `CustomPainter` with 3D projection matrix math.
- **Step 0 Initial Scramble Inspection**: Inspect the unmanipulated scramble before executing move 1.
- **Animated Slice Rotations**: Smooth animated turns with configurable animation speeds (Fast 180ms, Normal 320ms, Slow 600ms).
- **Dual 2D/3D Mode**: Switch instantly between an unfolded 2D Net view and the 3D interactive model.

### 🎨 Custom 6-Center Scheme Setup
- Support for non-standard physical cubes (e.g. Japanese color scheme or customized sticker layouts).
- Automatically computes all 4 adjacent sides for every face once the 6 centers are defined.

### 📚 3-Tier Algorithm Hub & CFOP Explorer
- **Categorized Algorithm Library**: Explore Beginner (Layer-by-Layer), Intermediate (Intuitive F2L, 2-Look OLL/PLL), and Advanced (Full CFOP) move algorithms.
- **Interactive 3D Visualizer**: Run any algorithm against a solved cube or simulate it live against your active scanned scramble.

### 💾 SQLite Persistent Storage & Presets
- Save custom scrambles and benchmark presets (Superflip, Cube-in-Cube, Anaconda, Checkerboard) locally in SQLite.
- Manage calibrated color profiles with 1-tap switching.

### 🧭 Modern Navigation Drawer & Settings Screen
- Clean, uncluttered UI with categorized tools in a sleek Navigation Drawer.
- Dedicated Settings Screen for profile selection, flashlight defaults, animation speed, and database management.

---

## 🏗️ System Architecture

Cubie is designed following strict modular separation of concerns and maintainability principles (every file strictly $\le 400$ lines):

```
lib/
├── core/
│   ├── config/          # Centralized AppConfig parameterization
│   └── utils/           # Centralized AppLogger & color math helpers
├── domain/
│   ├── models/          # CubeState, CubieModel, CubeColor, Facelet, Move
│   └── validation/      # CubeValidator, ParityChecker & physical rules
├── solver/
│   └── kociemba_solver.dart # Kociemba Two-Phase & Bidirectional A* solver
├── vision/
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
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.19+ recommended)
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

---

## 🧪 Automated Testing Suite

The codebase features comprehensive unit, widget, and integration test suites:

```bash
flutter test
```

- **106 / 106 tests passed (100% success rate)** across all 24 test suites covering solver logic, vision algorithms, 3D math, SQLite persistence, and UI workflows.

---

## 🗺️ Roadmap

- [ ] Onboarding tutorial redesign with interactive animations.
- [ ] End-to-end CFOP step-by-step solving sequence.
- [ ] Speedcubing timer with WCA inspection, personal bests, and Ao5/Ao12 averages.
- [ ] Light / Dark dynamic theme switcher.
- [ ] Multi-language (i18n) localization (English / Arabic).
- [ ] Data-driven configuration architecture.

---

## 📄 License
This project is open-source under the MIT License.
