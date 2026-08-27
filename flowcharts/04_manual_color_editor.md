# Workflow 4: Manual 6-Face Color Editor & Override

## Graphical Flowchart

```mermaid
flowchart TD
    LaunchEditor([Open Manual Input Screen / Tap Face Edit]) --> Display6Grid[Render 6 Face Grid Thumbnails]
    
    Display6Grid --> TapFace[User Taps Target Face Grid]
    TapFace --> OpenDialog[Show Dialog: ManualColorPickerDialog]
    
    OpenDialog --> PickSticker[User Selects Sticker Index 0..8]
    PickSticker --> CenterCheck{Is Sticker Index == 4 Center?}
    
    CenterCheck -- Yes --> LockCenter[Block Edit: Center Color Fixed]
    CenterCheck -- No --> ShowPalette[Display 6-Color Palette Selector]
    
    ShowPalette --> SelectColor[User Selects New Color]
    SelectColor --> UpdateDialogState[Update Dialog State & Preview Grid]
    
    UpdateDialogState --> TapSave[User Taps SAVE CHANGES]
    TapSave --> ScannerUpdate[ScannerProvider.updateFaceStickers]
    
    subgraph Center Lock Security Rule
        ScannerUpdate --> ProviderCenterCheck{Sticker Index 4 == Face Color?}
        ProviderCenterCheck -- Mismatch --> OverrideCenter[Set _centerMismatchError & Force Center]
        ProviderCenterCheck -- Match --> StoreFaceStickers[Store in _scannedFaces Map]
    end
    
    OverrideCenter --> StoreFaceStickers
    StoreFaceStickers --> CheckComplete{Are all 6 faces populated?}
    
    CheckComplete -- Yes --> TriggerValidateSolve[_validateAndSolve Executed]
    CheckComplete -- No --> ReturnToGrid[Return to Grid View]
```

---

## Detailed Error Diagnostics & Root Causes

### 1. Locked Center Piece Warning
* **Symptom:** User unable to change center sticker color in dialog; warning banner `"Center sticker cannot be changed!"` appears.
* **Root Cause in Code:** In `ManualColorPickerDialog` and `ScannerProvider.updateFaceStickers()` ([scanner_provider.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/presentation/state/scanner_provider.dart#L113-L127)):
  - The center sticker at index 4 defines the spatial orientation of the face (U=White, R=Red, F=Green, D=Yellow, L=Orange, B=Blue). Modifying centers would corrupt the fixed spatial reference frame required by the Kociemba solver.

### 2. Manual Matrix Color Imbalance
* **Symptom:** User fills facelets manually, clicks "VALIDATE & SOLVE CUBE", and sees red error banner `"Incorrect count for color X: found N (expected 9)"`.
* **Root Cause in Code:** When assigning colors manually, users frequently end up with 10 Whites and 8 Yellows due to visual estimation error.
* **Resolution:** Count the sticker indicators on screen or tap the miscolored sticker to re-assign until each color has exactly 9 facelets across all 6 faces.
