# Code Wiki: Rubik's Cube Camera Solver

> **Meta Information**  
> **Project Name:** Rubik's Cube Visual Solver  
> **Current Version:** 0.3.0-stable  
> **Start Date:** 2026-08-09  
> **Latest Update:** 2026-08-27  

---

## 1. Technical Stack
- **Framework:** Flutter (3.x) / Dart
- **State Management:** Provider / `ChangeNotifier`
- **Computer Vision:** Adaptive HSV Color Segmentation + Distance Centroid Classifier + LAB Consensus
- **Solving Engine:** Kociemba Two-Phase Algorithm
- **Persistence:** SQLite (`sqflite` & `sqflite_common_ffi`)
- **Automation & Tools:** Python 3 parser script (`scripts/parse_functions.py`)

---

## 2. Codebase Blueprint & Directory Layout

```
rubicks cube visual solver/
├── Rubiks Cube Solver Proposal.md # Project proposal
├── project_plan.md                 # Strategic roadmap & high-level architecture
├── dev_rules.md                    # Project boundaries & coding constraints
├── code_wiki.md                    # High-level architecture single source of truth
├── functions.md                    # Auto-generated function mapping directory (68 source files)
├── manual_tests.csv                # Quality assurance test matrix
└── scripts/
    └── parse_functions.py          # Python script compiling functions.md
```

---

## 3. Architecture & Data Flow

```mermaid
graph TD
    UI[Flutter Camera Preview & Overlay] --> VisionEngine[Cube Vision Engine facade]
    VisionEngine --> HSV[Adaptive HSV / Centroid Classifier]
    VisionEngine --> SQLiteDB[(SQLite Profiles & Scrambles)]
    HSV --> MatrixParser[54 Facelet Matrix Constructor]
    MatrixParser --> Validator[Cube Parity & State Validator]
    Validator -- Invalid State --> Alert[Rescan Prompt UI]
    Validator -- Valid State --> Solver[Kociemba 2-Phase Algorithm Engine]
    Solver --> SolutionMoves[Singmaster Move String e.g. R U R' U']
    SolutionMoves --> PlayerUI[Interactive 2D/3D Move Player with Step 0 & Slice Turn Animations]
```

---

## 4. Roadmap & Status Tracking

### Completed Requirements
- [x] Initial project proposal and implementation plan approval.
- [x] Project initialization anchor files (`project_plan.md`, `dev_rules.md`, `code_wiki.md`, `manual_tests.csv`).
- [x] Cross-platform function parser script (`scripts/parse_functions.py`) and `functions.md` auto-generation (68 files indexed).
- [x] Domain state models (`CubeState`, `Facelet`, `CubeColor`) and Kociemba solver core engine (`KociembaSolver`).
- [x] Cube state validator and parity checker (`CubeValidator`).
- [x] Adaptive HSV color segmentation engine (`HSVColorSegmenter`) and 3x3 grid sampler (`FaceGridExtractor`).
- [x] Guided 6-face scanner UI workflow with live overlay grid (`CameraScannerScreen`).
- [x] Touch-rotatable 3D perspective projection cube renderer with slice rotation animation (`Cube3DPainter` & `Cube3DView`).
- [x] Manual facelet sticker color override editor (`ManualColorPickerDialog`).
- [x] Interactive 2D/3D solution move player with Step 0 initial scramble preview (`SolutionViewerScreen`).
- [x] Interactive multi-slide onboarding tutorial flow (`OnboardingTutorialScreen` & `OnboardingSlideWidget`).
- [x] 3-Tier Algorithm Library & Interactive 3D Visualizer Hub (`AlgorithmLibraryScreen` & `AlgorithmVisualizerScreen`).
- [x] Active Scrambled Cube Algorithm Simulation Mode (`AlgorithmVisualizerScreen`).
- [x] SQLite Persistent Database for Custom Scrambles, Benchmark Presets, and Calibrated Color Profiles (`DatabaseHelper` & `SavedScramblesModal`).
- [x] Camera Flashlight Off by Default with Manual Toggle (`CameraScannerScreen` & `ColorCalibrationScreen`).
- [x] 6-Color Baseline Calibration Wizard with Single-Scan SQLite Storage (`ColorCalibrationScreen`).
- [x] Safe Camera Hardware Lifecycle & Seamless Stream Resume (`_navigateWithCameraPause` in `CameraScannerScreen`).
- [x] Navigation Drawer (`AppDrawer`) for clean tool hierarchy, categorized navigation, and zero AppBar overflow.
- [x] Dedicated Settings & Preferences Screen (`SettingsScreen`) with active profile switching and SQLite data management.
- [x] 100% clean test suite execution (146 passing unit, widget, and integration tests).

- [x] [TASK-10] Center square locked to the target face; brightness-independent color reading, multi-frame smoothing, center-referenced correction after the sixth face, and calibration that samples the camera.
- [x] [TASK-01] Animated onboarding guide matching the app, shown on first launch (`FirstRunGate`).
- [x] [TASK-02] U and D turn animations corrected; 3D cube no longer mirrored.
- [x] [TASK-03] Written algorithm walk-throughs and `LearnSolveScreen`, driven by the layer-by-layer `BeginnerSolver`.
- [x] [TASK-04] 3D and 2D views use the user's center colors.
- [x] [TASK-05] Speedcubing timer (`TimerScreen`, `SolveStats`, `SolveTimesStore`).
- [x] [TASK-06] Light theme with a System / Light / Dark choice (`AppTheme`, `ThemePreference`). Screens take colors from the theme, e.g. `context.ink70`.
- [x] [TASK-07] English and Arabic. Write texts as `tr('English text')` and add the Arabic to `assets/i18n/ar.json`; `test/translations_test.dart` fails on a missing one.
- [x] [TASK-08] Data-driven: algorithms, guide slides and presets in `assets/data/`, settings in `assets/config/app_config.json`, tables in `lib/data/database/schema.dart`, loaded by `lib/app_data.dart`. Learn to Solve stages and color-detection thresholds are still in code.
- [x] [TASK-09] New logo (`scripts/generate_logo.py`), launcher icons and shared `AppTheme`.

### In-Progress Requirements
- *(Ready for next iteration)*

### Backlog & Upcoming Tasks List
None: every planned task is done.

---

## 5. Complete Scanning, Color Mapping, & Solution Verification Workflow

This section outlines the logical flow from camera frame capture to final 3D move display:

```mermaid
graph TD
    A[Guided 6-Face Scan / Manual Entry] --> B[Independent Adjacent Center Mapping]
    B --> C[Construct Initial Digital Twin]
    C --> D[Standardize Custom Layout to Standard BOY]
    D --> E[Validate State & Parity in Standard BOY]
    E -- Valid --> F[Kociemba 2-Phase Solver Engine]
    E -- Invalid --> G[Alert User / Request Edit]
    F --> H[Dry-Run Move Verification Test on Digital Twin]
    H -- Verification Passes --> I[Open 3D / 2D Solution Player]
    H -- Verification Fails --> J[Flag Error to User]
    I --> K[Reverse Translate Solution to Custom Colors]
    K --> L[Render Solution in Interactive 3D Player]
```

### Step 1: Collected Data & Center Mapping
- **Stickers & Centers**: The 6 faces are scanned or manually edited. Each face's center (index 4) color is fixed.
- **Surrounding Adjacency Map**: The 4 adjacent sides (TOP, RIGHT, BOTTOM, LEFT) of each face can be edited independently. They are stored in `ScannerProvider._adjacentCenters`. The White face (U) adjacency list defines the global physical layout anchor of your cube.

### Step 2: Bidirectional Translation Layer
- To support Kociemba solving and validation without complex color-scheming constraints:
  - **Standardization (`toStandardBoy`)**: The physical center colors of your custom cube are mapped to standard BOY face directions (White -> U, Yellow -> D, Front -> F, Back -> B, Right -> R, Left -> L).
  - **De-Standardization (`fromStandardBoy`)**: When rendering the solution moves and 3D preview, standard BOY moves are translated back to your custom physical layout, making sure the digital twin's 3D rendering matches the physical coordinates (e.g. Orange rendered on physical Right, Red on physical Left).

### Step 3: Self-Testing Move Verification
- When a solution path is found, the solver executes a **Dry Run** by applying the moves to a mock facelet list and constructing the final solved `CubeDigitalTwin`. 
- If this dry run successfully returns the solved state, it confirms the math is 100% correct before navigation.

---

## 6. Detailed Troubleshooting Guide

### A. "Invalid Physical Configuration" Error
- **Symptom**: You scanned/entered all 6 faces correctly, but you get `Piece contains duplicate or opposing face colors`.
- **Cause 1 (Opposite Colors)**: Standard cubes have opposite pairs (White/Yellow, Green/Blue, Red/Orange). If you map a sticker color that violates this relative setup, validation fails.
- **Cause 2 (Swapped Sides)**: If your physical cube has Red on the LEFT of the White face and Orange on the RIGHT (the reverse of standard BOY), the default adjacent layout expects Orange on the left.
- **Solution**: Open the manual edit dialog on the **White face**. Change LEFT center reference to Red and RIGHT to Orange. This swaps the global scheme projection dynamically.

### B. Manually Updated Sticker Colors Reverting
- **Symptom**: When editing stickers on the camera screen and clicking capture, your changes are overwritten.
- **Solution**: The capture button has been made context-aware. If you edit a face, the button turns into **NEXT FACE** instead of **CAPTURE FACE**, allowing you to advance without triggering the live camera scanner which overwrites manual edits.

### C. 3D Twin Render Swapped
- **Symptom**: The 3D Digital Twin renders Red on the Right and Orange on the Left, but your physical cube has them reversed.
- **Solution**: The 3D model construction now consumes the dynamic `colorMap`. Ensure the White face's LEFT/RIGHT adjacent center settings are configured correctly to match your physical cube.

