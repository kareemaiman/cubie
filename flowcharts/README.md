# Rubik's Cube Visual Solver - Workflows & Error Diagnostics Index

This folder contains graphical flowcharts (Mermaid format) and root-cause error analysis for every core workflow in the application.

## Master Workflow Map

```mermaid
graph TD
    AppStart([App Launch & Lifecycle]) --> ScannerUI[Guided Camera Scanner Screen]
    AppStart --> ManualUI[Manual 6-Face Matrix Entry Screen]
    
    ScannerUI --> YUVStream[Live Camera YUV Image Stream]
    YUVStream --> HSVSegmenter[HSV Color Segmenter Engine]
    HSVSegmenter --> CaptureFace[Capture Facelet State 1..6]
    
    ManualUI --> EditMatrix[Tap Facelet & Pick Sticker Colors]
    EditMatrix --> CaptureFace
    
    CaptureFace -- 6 Faces Captured --> Validation[CubeValidator: 54-Facelet & Sticker Check]
    Validation -- Invalid (Color Count / Center Mismatch) --> AlertUI[Show Rescan / Override Alert]
    AlertUI --> ScannerUI
    AlertUI --> ManualUI
    
    Validation -- Valid Cube State --> IsolateSolve[Background Isolate: Kociemba Solver]
    IsolateSolve -- Unsolvable / Budget Exceeded --> SolverError[Solver Failure Result]
    SolverError --> AlertUI
    
    IsolateSolve -- Moves Generated --> SolutionViewer[Interactive Solution Viewer & 3D Renderer]
    SolutionViewer --> MovePlayback[2D/3D Interactive Playback Twin]
```

---

## Workflows Breakdown & Flowcharts Directory

| # | Workflow Name | Description | Flowchart Document | Primary Error Risks & Causes |
|---|---|---|---|---|
| **1** | **App Initialization & Lifecycle** | Startup configuration, global error catches, camera controller lifecycle (resume/pause/dispose). | [01_app_initialization_lifecycle.md](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/flowcharts/01_app_initialization_lifecycle.md) | Camera controller crash on app pause/resume; uncaught async isolate exceptions. |
| **2** | **Camera Vision & Color Segmentation** | YUV420 image buffer sampling, RGB transformation, HSV range classification & Euclidean distance fallback. | [02_camera_vision_color_segmentation.md](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/flowcharts/02_camera_vision_color_segmentation.md) | Misclassification under uneven lighting (White vs Yellow, Red vs Orange); YUV buffer index overflow. |
| **3** | **Guided 6-Face Scanning Sequence** | Step-by-step target face scanning sequence (U, R, F, D, L, B), grid overlay preview, center sticker auto-correction. | [03_guided_scanning_sequence.md](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/flowcharts/03_guided_scanning_sequence.md) | Scanning faces out of sequence; user holding cube wrong orientation relative to guide prompt. |
| **4** | **Manual Color Editor & Override** | Direct 6-face grid editing, dialog sticker color picking, center sticker immutability enforcement. | [04_manual_color_editor.md](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/flowcharts/04_manual_color_editor.md) | Invalid color distributions (e.g. 10 whites, 8 reds); user attempting to change fixed center piece. |
| **5** | **Cube Validation & Parity Verification** | 54-facelet count check, 9-sticker-per-color balance check, center piece color verification. | [05_cube_validation_parity.md](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/flowcharts/05_cube_validation_parity.md) | `Incorrect count for color X: found N (expected 9)` error; `Center facelet at index N is X` error. |
| **6** | **Kociemba Bidirectional A* Solving Engine** | Offloading Singmaster string to background Isolate, Bidirectional A* state graph expansion, move string inversion. | [06_kociemba_solving_engine.md](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/flowcharts/06_kociemba_solving_engine.md) | `StateError: search exceeded maximum step budget (40000 steps)` due to impossible parity / twisted piece. |
| **7** | **Solution Playback & 2D/3D Rendering** | Interactive move step-by-step playback, 3D touch matrix projection, digital twin move execution. | [07_solution_playback_rendering.md](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/flowcharts/07_solution_playback_rendering.md) | Move index out of bounds; 3D perspective transformation matrix NaN; state twin desynchronization. |
