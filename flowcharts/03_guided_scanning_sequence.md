# Workflow 3: Guided 6-Face Scanning Sequence

## Graphical Flowchart

```mermaid
flowchart TD
    StartScan([Start Scanning Session]) --> Step0[Current Step Index = 0: Target = WHITE]
    
    Step0 --> DisplayPrompt[Display Orientation Banner & Target Guide Prompt]
    DisplayPrompt --> RenderPreview[Render Live Camera Preview & Sample Grid Overlay]
    
    RenderPreview --> CheckManual{Face manually edited?}
    
    CheckManual -- Yes (NEXT FACE) --> IncrementStepManual[Advance Step Index]
    CheckManual -- No (CAPTURE FACE) --> UserAction{User Taps CAPTURE FACE}
    
    UserAction --> CheckFaceletCount{List length == 9?}
    CheckFaceletCount -- No --> IgnoreCapture[Ignore Request]
    CheckFaceletCount -- Yes --> VerifyCenter{Sticker Index 4 == Target Color?}
    
    VerifyCenter -- Mismatch --> WarnCenter[Log Warning Banner: Center Mismatch & Auto-fix Center]
    VerifyCenter -- Match --> ClearCenterWarn[Clear Center Mismatch Warning]
    
    WarnCenter --> StoreFace[Save Facelet Array into _scannedFaces Map]
    ClearCenterWarn --> StoreFace
    
    StoreFace --> StepCheck{Step Index < 5?}
    IncrementStepManual --> StepCheck
    
    StepCheck -- Yes --> IncrementStep[Increment Step Index + 1: Target = Next Color]
    IncrementStep --> DisplayPrompt
    
    StepCheck -- No (6 Faces Captured) --> TriggerValidation[_validateAndSolve Executed]
    
    subgraph Navigation & Reset Controls
        PrevTap[Tap Back Button] --> DecrementStep[Step Index - 1] --> DisplayPrompt
        ResetTap[Tap Reset Button] --> ResetState[Clear _scannedFaces, Step Index = 0] --> Step0
    end
```

---

## Detailed Error Diagnostics & Root Causes

### 1. Center Sticker Auto-Correction Warning Banner
* **Symptom:** Yellow warning banner displays: `"Center sticker must be X! Automatically fixed center to X."`
* **Root Cause in Code:** In `ScannerProvider.saveFace()` ([scanner_provider.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/presentation/state/scanner_provider.dart#L70-L76)):
  - On a standard Rubik's Cube, center stickers are physically fixed relative to each other and define the face color.
  - If the user holds the wrong face in front of the camera or lighting misidentifies center sticker index 4, `ScannerProvider` forces index 4 to match `currentTargetFace`.
* **Impact:** If the user scanned the wrong physical face entirely, auto-correcting the center sticker will result in an invalid cube state with incorrect corner/edge combinations, triggering a validation error on step 6.

### 2. Incomplete Scan / Premature Validation Failure
* **Symptom:** Validation does not trigger or returns `Invalid facelet count` error.
* **Root Cause in Code:** In `ScannerProvider._validateAndSolve()` ([scanner_provider.dart](file:///c:/Users/karee%5COneDrive%5CDesktop%5Crandom%20projects%5Crubicks%20cube%20visual%20solver%5Clib%5Cpresentation%5Cstate%5Cscanner_provider.dart)):
  - If `_scannedFaces.length < 6`, assembling the Singmaster string aborts early.

### 3. Overwriting Manual Sticker Color Overrides
* **Symptom:** Tapping "CAPTURE FACE" after manually editing a face in the dialog overwrites manual sticker colors.
* **Root Cause in Code:** Tapping the default capture button reads live colors from the camera stream, overwriting the manual edits stored in `_scannedFaces`.
* **Resolution:** Tapping the dialog "Save" button registers the face in the scanned map, which changes the screen button action dynamically to **NEXT FACE**. Pressing it advances step index via `advanceStep()` without sampling the camera frame.

