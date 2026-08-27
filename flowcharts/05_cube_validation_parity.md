# Workflow 5: Cube State Assembly & Parity Validation

## Graphical Flowchart

```mermaid
flowchart TD
    TriggerValidation([_validateAndSolve Triggered]) --> Check6Faces{_scannedFaces.length == 6?}
    Check6Faces -- No --> Abort[Abort Validation]
    
    Check6Faces -- Yes --> AssembleSingmaster[Map 6 Faces in Scan Order U,R,F,D,L,B into 54 Facelets]
    AssembleSingmaster --> ConstructCubeState[CubeState.fromSingmasterString]
    
    ConstructCubeState --> PassToValidator[CubeValidator.validate]
    
    subgraph CubeValidator Checks
        PassToValidator --> CheckLen{facelets.length == 54?}
        CheckLen -- No --> FailLen[Return ValidationResult.invalid: Invalid facelet count]
        
        CheckLen -- Yes --> CheckStickerCounts[Count occurrences of White, Yellow, Green, Blue, Orange, Red]
        CheckStickerCounts --> Verify9{Every color count == 9?}
        Verify9 -- No --> FailCounts[Return ValidationResult.invalid: Incorrect count for color X: found N]
        
        Verify9 -- Yes --> CheckCenters[Check Center Indices 4, 13, 22, 31, 40, 49]
        CheckCenters --> VerifyCentersMatch{All centers match expected U,R,F,D,L,B colors?}
        VerifyCentersMatch -- No --> FailCenters[Return ValidationResult.invalid: Center facelet at index N is X]
        VerifyCentersMatch -- Yes --> ConstructTwin[Construct 26-Cubie Digital Twin]
        ConstructTwin --> CheckPhysicalIntegrity{validatePhysicalIntegrity passes?}
        CheckPhysicalIntegrity -- No --> FailPhysical[Return ValidationResult.invalid: Piece contains duplicate or opposing face colors]
        CheckPhysicalIntegrity -- Yes --> ReturnValid[Return ValidationResult.valid]
    end
    
    FailLen --> UpdateUIInvalid[Set _validationResult State & Render Red Banner]
    FailCounts --> UpdateUIInvalid
    FailCenters --> UpdateUIInvalid
    FailPhysical --> UpdateUIInvalid
    
    ReturnValid --> SetSolvingState[Set _isSolving = true & Launch Solver Isolate]
```

---

## Detailed Error Diagnostics & Root Causes

### 1. `Incorrect count for color X: found N (expected 9)`
* **Symptom:** Validation fails with message specifying exact color imbalance (e.g. `found 10 white, expected 9`).
* **Root Cause in Code:** In `CubeValidator.validate()` ([cube_validator.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/domain/validation/cube_validator.dart#L40-L48)):
  - Camera misclassified one sticker (e.g. Yellow recognized as White), creating 10 Whites and 8 Yellows.
* **Resolution:** Look at the color count breakdown, identify which face has an extra/missing sticker, and use the manual edit dialog to switch the sticker to the missing color.

### 2. `Center facelet at index N is X (expected Y)`
* **Symptom:** Validation fails due to center piece color mismatch.
* **Root Cause in Code:** In `CubeValidator.validate()` ([cube_validator.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/domain/validation/cube_validator.dart#L50-L58)):
  - The cube was held upside down or sideways during guided scanning (e.g. scanning Yellow as the top face instead of White).
