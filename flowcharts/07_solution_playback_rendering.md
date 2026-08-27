# Workflow 7: Interactive Solution Playback & 2D/3D Cube Rendering

## Graphical Flowchart

```mermaid
flowchart TD
    NavigateToViewer([Navigate to SolutionViewerScreen]) --> ReceiveSolution[Receive SolutionResult & Scanned Faces Matrix]
    
    ReceiveSolution --> InitTwin[Instantiate CubeDigitalTwin from Singmaster State]
    InitTwin --> Display3DView[Render Cube3DView with Cube3DPainter]
    Display3DView --> RenderControls[Render Move List, Current Step Counter, Play/Pause Buttons]
    
    RenderControls --> UserInteraction{User Interaction Event}
    
    UserInteraction -- Drag 3D Cube --> TouchGesture[Pan Gesture: Update _rotX & _rotY Angles]
    TouchGesture --> TriggerRepaint[Cube3DPainter Matrix Math Projection & Repaint]
    
    UserInteraction -- Tap NEXT STEP --> StepForward[Increment Move Index]
    UserInteraction -- Tap PREV STEP --> StepBackward[Decrement Move Index]
    UserInteraction -- Tap PLAY / AUTO --> StartTimer[Periodic Timer Execution]
    
    StartTimer --> AutoStep[Timer Tick: Step Forward Move]
    
    subgraph Digital Twin State Synchronization
        StepForward --> ApplyMove[Execute Move on CubeDigitalTwin e.g. R, U', F2]
        StepBackward --> ApplyInverted[Execute Inverse Move on CubeDigitalTwin]
        AutoStep --> ApplyMove
        
        ApplyMove --> Update3DPainter[Repaint 3D & 2D Cube Surface Mesh]
    end
    
    Update3DPainter --> CheckEnd{Move Index == Total Moves?}
    CheckEnd -- Yes --> PauseTimer[Stop Auto Play Timer]
    CheckEnd -- No --> AwaitNext[Await Next Step]
```

---

## Detailed Error Diagnostics & Root Causes

### 1. State Twin Desynchronization on Prev/Next Toggling
* **Symptom:** 3D cube visual state becomes corrupted or out of sync with solution step sequence when user rapidly clicks "PREV STEP" or resets playback.
* **Root Cause in Code:** In `SolutionViewerScreen` and `CubeDigitalTwin`:
  - Applying inverse moves recursively without resetting state from ground-truth initial scanned matrix can accumulate off-by-one rotation mismatches.
* **Mitigation:** Ensure clicking "RESET" re-instantiates `CubeDigitalTwin` directly from the original scanned state rather than stepping backwards sequentially.

### 2. 3D Perspective Projection Matrix NaN / Zero Division
* **Symptom:** 3D Cube disappears from view or screen flashes white during touch drag.
* **Root Cause in Code:** In `Cube3DPainter.paint()` ([cube_3d_painter.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/presentation/widgets/cube_3d_painter.dart)):
  - Extreme rotation angles combined with perspective division by `z` coordinate close to zero causes `Infinity` or `NaN` coordinate values in `CustomPainter`.
