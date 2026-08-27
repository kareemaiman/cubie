# Project Plan: Rubik's Cube Camera Solver Mobile App

## 1. Project Overview & Ultimate Goal
The goal of this project is to create a responsive, resource-efficient mobile application (Flutter/Dart) that allows users to scan a 3x3 Rubik's Cube using their phone's camera, validates the 6-face matrix state, calculates the optimal solution using Kociemba's Two-Phase Algorithm ($\le 20$ moves), and guides the user step-by-step through interactive 2D/3D visual move instructions.

---

## 2. Target Platforms & Tech Stack
- **Primary Platform:** Android (with cross-platform iOS support preserved).
- **Framework:** Flutter (Dart).
- **State Management:** Provider / `ChangeNotifier` clean state architecture.
- **Vision Pipeline:**
  1. *Adaptive HSV / LAB Color & Contour Segmentation Engine* (Ultra low latency < 10ms, minimal battery consumption, zero heavy AI model requirements).
  2. *TFLite / ONNX Model Interface* (Hybrid fallback binding for deep learning detection in non-ideal lighting conditions).
- **Solving Engine:** Kociemba Two-Phase Algorithm ($\le 20$ moves solver engine).
- **Visual Move Rendering:** Custom 2D directional overlay & 3D Rubik's Cube interactive model player.

---

## 3. Architecture Blueprint & Layer Separation
To comply with modular design principles and the 400-lines-per-file limit:
```
lib/
├── core/
│   ├── constants/       # Color definitions, Singmaster face notations
│   ├── config/          # Centralized configuration & environment loader
│   ├── theme/           # App theme, styles, colors
│   └── utils/           # Math helpers, logger
├── domain/
│   ├── models/          # Cube state matrix, facelet, move models
│   ├── validation/      # Parity checker & piece-count validator
│   └── interfaces/      # Vision engine & solver interfaces
├── solver/
│   ├── kociemba/        # Two-phase Kociemba algorithm solver
│   └── move_parser/     # Singmaster move parser & converter
├── vision/
│   ├── hsv_segmenter/   # Adaptive HSV color classifier & contour alignment
│   ├── tflite_engine/   # TFLite model detector binding
│   └── vision_facade.dart # Vision pipeline coordinator
└── presentation/
    ├── screens/         # Scanner, solution player, settings screens
    └── widgets/         # 3D/2D cube renderer, move controls, overlay grid
```

---

## 4. Multi-Phase Roadmap

### Phase 1: Project Setup & Baseline Documentation
- [x] Create project proposal & implementation plan.
- [x] Create anchor files: `project_plan.md`, `dev_rules.md`, `code_wiki.md`, `manual_tests.csv`.
- [x] Implement `scripts/parse_functions.py` and compile `functions.md`.

### Phase 2: Domain Models & Solving Engine Core
- [x] Implement 3x3 Rubik's Cube state representation and Singmaster move notation models.
- [x] Implement cube state validation (9 stickers per color, edge/corner parity check).
- [x] Implement Kociemba two-phase solving engine with unit test suite.

### Phase 3: Vision Engine & Color Classifier
- [x] Build resource-efficient HSV color segmenter and facelet grid contour extractor.
- [x] Implement abstraction layer for TFLite fallback vision engine.
- [x] Test color extraction on simulated/real cube face frames.

### Phase 4: Flutter Mobile Application UI & Camera Integration
- [x] Initialize Flutter app scaffolding with camera stream capture.
- [x] Build 6-face guided scanning UI workflow with live grid overlay.
- [x] Build interactive 2D/3D move visualization and step player.

### Phase 5: Verification & Polish
- [x] Execute manual test suite (`manual_tests.csv`) and automated tests (106/106 passing).
- [x] Ensure all code files remain strictly under 400 lines (modular architecture).
- [x] Regenerate `functions.md` and update `code_wiki.md`.

### Phase 6: UX Polish, Algorithms Expansion & Speedcubing
- [ ] **[TASK-01] Onboarding Tutorial Overhaul**: Update onboarding slides, animations, and instructions.
- [ ] **[TASK-02] Algorithm Color Shift Diagnostics & Fix**: Resolve color shift visual/logic discrepancies in algorithm execution.
- [ ] **[TASK-03] Detailed Algorithm Instructions & End-to-End Solve Sequences**: Add deep instructional steps and full sequence solver from start to finish.
- [ ] **[TASK-04] Custom Cube 3D Representation Alignment**: Render user's custom physical cube colors in 3D algorithm visualizer.
- [ ] **[TASK-05] Speedcubing Timer & Analytics**: Implement timer with best/average session records.
- [ ] **[TASK-06] Light Mode Theme Support**: Add dynamic light mode theme.
- [ ] **[TASK-07] Multi-Language (i18n) Support**: Add multi-language localization.
- [ ] **[TASK-08] Data-Driven Architecture Migration**: Centralize algorithm definitions, configurations, and tutorial metadata into data-driven models.
- [ ] **[TASK-09] App Icon & Visual Assets Polish**: Modernize launcher icon and visual branding.
- [ ] **[TASK-10] Camera Scanner & Baseline Optimization Tweaks**: Lock the center square (index 4) to the target face color during live scanning and ignore rescanning the center square.
