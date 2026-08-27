# Development Rules & Architectural Boundaries (`dev_rules.md`)

This document defines the strict development standards, architectural boundaries, and safety constraints for the Rubik's Cube Visual Solver codebase. All contributors and AI agents must follow these rules without exception.

---

## 1. Modular Code Architecture & Strict 400-Line Limit
- **File Size Constraint:** Every source code file (Dart, Python, C++) **MUST contain fewer than 400 lines of code**. If a file approaches this threshold, decompose it into smaller sub-modules or helper components immediately.
- **Layer Separation:** Visual presentation code (Flutter UI widgets, layout screens) must be cleanly separated from domain models, business logic (solving algorithms, validation), and system/hardware logic (camera streams, OpenCV/HSV processing).
- **No Coupling:** Domain logic must never import presentation widgets. Vision engines must communicate with UI state through clean facade interfaces (`CubeVisionEngine`).

---

## 2. Centralized Configuration
- **No Hardcoded Parameters:** Environment parameters, default camera resolutions, HSV threshold ranges, model file paths, solver move limits, and animation speeds must never be hardcoded inside UI or logic components.
- **Central Config File:** Store configuration options in centralized config files (e.g. `assets/config/app_config.json` or `lib/core/config/app_config.dart`).

---

## 3. Comprehensive Error Handling & Resiliency
- **Graceful Failure:** Camera permission denials, missing model files, invalid facelet scanning, or solver parity errors must be caught explicitly with user-friendly error banners or guidance prompts.
- **No Swallowed Exceptions:** All try/catch blocks must log detailed stack traces via a centralized logger utility (`lib/core/utils/logger.dart`).
- **Input Validation:** Scanned cube matrices must be strictly validated for sticker counts (9 per color) and physical parity before passing data to the Kociemba solving engine.

---

## 4. Documentation & Parser Maintenance
- **Inline Documentation:** Every public function, class, and method must include clean docstrings/comments describing its inputs, outputs, exceptions, and purpose.
- **Automated Mapping:** Run `python scripts/parse_functions.py` after creating, modifying, or refactoring functions to update `functions.md`. Do not manually edit `functions.md`.

---

## 5. Mobile Performance & Resource Constraints
- **Frame Rate Optimization:** Camera stream frame processing must run asynchronously or drop unneeded intermediate frames to maintain a smooth 60 FPS UI overlay on mid-range Android/iOS devices.
- **Memory Footprint:** Heavy objects (OpenCV matrices, TFLite interpreters) must be initialized once and properly disposed of when screens unmount.
