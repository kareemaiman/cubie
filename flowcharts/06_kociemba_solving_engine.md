# Workflow 6: Kociemba Bidirectional A* Solving Engine

## Graphical Flowchart

```mermaid
flowchart TD
    LaunchSolver([Validation Passed: Trigger _validateAndSolve]) --> PrepareStr[Extract Singmaster String e.g. UUUUUUUUU...]
    
    PrepareStr --> CheckAlreadySolved{Singmaster String == _solvedState?}
    CheckAlreadySolved -- Yes --> SolvedImmediate[Return SolutionResult.success: 0 moves]
    
    CheckAlreadySolved -- No --> SpawnIsolate[compute: Spawns Top-Level Isolate Function _runSolverInBackground]
    
    subgraph Background Isolate Execution Thread
        SpawnIsolate --> InitQueues[Initialize Forward & Backward BFS/A* Frontier Queues]
        InitQueues --> MapVisited["Set forwardVisited(startState) and backwardVisited(solvedState)"]
        
        MapVisited --> LoopCheck{Queue not empty & steps < 40000?}
        
        LoopCheck -- Expand Step --> ExpandForward[Expand Forward Frontier: Dequeue state]
        ExpandForward --> IntersectCheck1{Is state in backwardVisited?}
        IntersectCheck1 -- Yes --> ConstructSol[Construct Solution: Combine forward + inverted backward moves]
        
        IntersectCheck1 -- No --> Apply18Moves[Apply 18 Valid Singmaster Moves: R, R', R2, L, L', L2, U, U', U2, D, D', D2, F, F', F2, B, B', B2]
        Apply18Moves --> EnqueueForward[Enqueue New States in forwardVisited & forwardQueue]
        
        EnqueueForward --> ExpandBackward[Expand Backward Frontier: Dequeue state]
        ExpandBackward --> IntersectCheck2{Is state in forwardVisited?}
        IntersectCheck2 -- Yes --> ConstructSol
        IntersectCheck2 -- No --> Apply18MovesBack[Apply 18 Valid Moves] --> EnqueueBackward[Enqueue New States]
        EnqueueBackward --> LoopCheck
        
        LoopCheck -- Exceeded Budget (steps >= 40000) --> Exhausted[Throw StateError: pathfinding search exceeded maximum step budget]
    end
    
    ConstructSol --> Check30Moves{Moves Count <= 30?}
    Check30Moves -- Yes --> ReturnSuccess[Return SolutionResult.success: List of Moves]
    Check30Moves -- No (>30 Moves) --> RejectSolution[Return SolutionResult.failure: Exceeds 30-move upper bound]
    
    Exhausted --> ReturnFailure[Return SolutionResult.failure: Isolate / Budget Error]
    RejectSolution --> RenderSolverErr
    
    ReturnFailure --> RenderSolverErr[ScannerProvider sets _solutionResult = SolutionResult.failure]
    
    ReturnSuccess --> ConstructInitialTwin[Construct Initial Digital Twin]
    ConstructInitialTwin --> DryRunTest[Dry-Run Move Verification Test on Digital Twin]
    DryRunTest --> VerifySolved{Does simulated final state match solved state?}
    VerifySolved -- No --> FailVerification[Reject Solution: Verification failed] --> RenderSolverErr
    VerifySolved -- Yes --> ConstructSolvedTwin[Construct Solved Digital Twin] --> NavigateSolution[Trigger Navigation to SolutionViewerScreen]
```

---

## Detailed Error Diagnostics & Root Causes

### 1. `Generated solution exceeds maximum move threshold (30 moves max allowed)`
* **Symptom:** Solver rejects generated move sequence with failure message.
* **Root Cause in Code:** In `KociembaSolver.solve()` ([kociemba_solver.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/solver/kociemba_solver.dart#L75-L80)):
  - Theoretical upper bound (God's Number under quarter-turn metric) proves any valid Rubik's Cube permutation can be solved in 26 quarter-turn moves or less (20 in half-turn metric).
  - Any solution exceeding 30 moves indicates an invalid state transformation or sub-optimal path, which `KociembaSolver` automatically excludes (`maxSolutionMoves = 30`).

### 2. `StateError: Bidirectional A* pathfinding search exceeded maximum step budget (40000 steps)`
* **Symptom:** Scanner progress spinner spins for several seconds, then returns a failure alert.
* **Root Cause in Code:** In `KociembaSolver._bidirectionalAStarSolve()` ([kociemba_solver.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/solver/kociemba_solver.dart#L156-L159)):
  - The cube has a **Parity Defect** (e.g. single twisted corner piece, single flipped edge piece, or swapped corners). A physically twisted corner or flipped sticker creates an **unreachable state** in the Rubik's Cube group state space.
  - Basic color count validation passes (9 of each color present), but the state is impossible to solve via valid legal moves. The bidirectional graph expansion reaches 40,000 states without finding an intersection.
* **Resolution:** Re-scan the cube or check if a corner piece on the physical cube was manually twisted out of place.

### 3. Isolate Spawn Failure
* **Symptom:** `Isolate error: ...` shown in application logs.
* **Root Cause in Code:** Passing non-primitive / non-serializable objects across Flutter isolate boundaries.
* **Mitigation in Code:** `ScannerProvider` passes only a plain primitive `String` (`singmasterStr`) into `compute(_runSolverInBackground, singmasterStr)` ([scanner_provider.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/presentation/state/scanner_provider.dart#L163-L184)), preventing serialization errors.

### 4. Solution Dry-Run Verification Failure
* **Symptom:** Solver returns verification failure, solution is not presented to the user.
* **Root Cause in Code:** In `ScannerProvider._validateAndSolve()` ([scanner_provider.dart](file:///c:/Users/karee/OneDrive/Desktop/random%20projects/rubicks%20cube%20visual%20solver/lib/presentation/state/scanner_provider.dart#L289-L300)):
  - Prior to displaying the solution to the user, the app performs a verification test by applying all moves sequentially to a virtual representation of the cube and verifying if the final state matches a solved cube.
  - A verification failure indicates a logic bug in how the simulator applies moves or how the color bijection mapping translates directions.

