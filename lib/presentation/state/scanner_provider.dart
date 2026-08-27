import 'package:flutter/foundation.dart';
import 'package:cuber/cuber.dart' as c;
import '../../core/utils/logger.dart';
import '../../domain/models/cube_color.dart';
import '../../domain/models/cube_digital_twin.dart';
import '../../domain/models/cube_state.dart';
import '../../domain/models/facelet.dart';
import '../../domain/validation/cube_validator.dart';
import '../../solver/kociemba_solver.dart';

/// Managed Scanning Face Sequence (Up, Right, Front, Down, Left, Back)
const List<CubeColor> scanSequence = [
  CubeColor.white,  // U
  CubeColor.red,    // R
  CubeColor.green,  // F
  CubeColor.yellow, // D
  CubeColor.orange, // L
  CubeColor.blue,   // B
];

/// State Manager for Guided 6-Face Camera Scanner
class ScannerProvider extends ChangeNotifier {
  // Map from face center color to its 4 adjacent center colors (TOP, RIGHT, BOTTOM, LEFT)
  final Map<CubeColor, List<CubeColor>> _adjacentCenters = {
    CubeColor.white: [CubeColor.blue, CubeColor.red, CubeColor.green, CubeColor.orange],
    CubeColor.yellow: [CubeColor.green, CubeColor.red, CubeColor.blue, CubeColor.orange],
    CubeColor.green: [CubeColor.white, CubeColor.red, CubeColor.yellow, CubeColor.orange],
    CubeColor.blue: [CubeColor.white, CubeColor.orange, CubeColor.yellow, CubeColor.red],
    CubeColor.red: [CubeColor.white, CubeColor.blue, CubeColor.yellow, CubeColor.green],
    CubeColor.orange: [CubeColor.white, CubeColor.green, CubeColor.yellow, CubeColor.blue],
  };

  CubeColor _upCenter = CubeColor.white;
  CubeColor _downCenter = CubeColor.yellow;
  CubeColor _frontCenter = CubeColor.green;
  CubeColor _backCenter = CubeColor.blue;
  CubeColor _rightCenter = CubeColor.red;
  CubeColor _leftCenter = CubeColor.orange;

  CubeColor get upCenter => _upCenter;
  CubeColor get downCenter => _downCenter;
  CubeColor get frontCenter => _frontCenter;
  CubeColor get backCenter => _backCenter;
  CubeColor get rightCenter => _rightCenter;
  CubeColor get leftCenter => _leftCenter;

  // Legacy aliases
  CubeColor get topCenter => _backCenter;
  CubeColor get bottomCenter => _frontCenter;

  /// Sets the 6 face centers upfront and derives all 4 adjacent neighbors automatically
  bool setCenterScheme({
    required CubeColor up,
    required CubeColor down,
    required CubeColor front,
    required CubeColor back,
    required CubeColor right,
    required CubeColor left,
  }) {
    final set = {up, down, front, back, right, left};
    if (set.length != 6) {
      AppLogger.warning('setCenterScheme rejected duplicate colors', tag: 'ScannerProvider');
      return false;
    }

    _upCenter = up;
    _downCenter = down;
    _frontCenter = front;
    _backCenter = back;
    _rightCenter = right;
    _leftCenter = left;

    // Mathematically derive 4 adjacent neighbors for each face
    _adjacentCenters[up] = [back, right, front, left];
    _adjacentCenters[down] = [front, right, back, left];
    _adjacentCenters[front] = [up, right, down, left];
    _adjacentCenters[back] = [up, left, down, right];
    _adjacentCenters[right] = [up, back, down, front];
    _adjacentCenters[left] = [up, front, down, back];

    AppLogger.info('Set 6-center scheme: U=$up D=$down F=$front B=$back R=$right L=$left', tag: 'ScannerProvider');
    notifyListeners();
    return true;
  }

  /// Helper returning the 4 adjacent colors for any target face based on current scheme
  List<CubeColor> getAdjacentCenters(CubeColor target) {
    return _adjacentCenters[target] ?? [_upCenter, _rightCenter, _downCenter, _leftCenter];
  }

  /// Get the physical direction label (Top, Bottom, Front, Back, Right, Left) for any center color
  String getFaceDirectionLabel(CubeColor color) {
    if (color == _upCenter) return "Top";
    if (color == _downCenter) return "Bottom";
    if (color == _frontCenter) return "Front";
    if (color == _backCenter) return "Back";
    if (color == _rightCenter) return "Right";
    if (color == _leftCenter) return "Left";
    return "";
  }

  /// Update direction color for a specific target face
  void updateDirectionColor(CubeColor targetFace, String direction, CubeColor color) {
    // Kept for backward compatibility
    AppLogger.info('updateDirectionColor invoked for $targetFace', tag: 'ScannerProvider');
    notifyListeners();
  }

  /// Translation map from standard BOY to user's physical display colors
  Map<CubeColor, CubeColor> get fromStandardBoy => {
    CubeColor.white: _upCenter,
    CubeColor.yellow: _downCenter,
    CubeColor.green: _frontCenter,
    CubeColor.blue: _backCenter,
    CubeColor.red: _rightCenter,
    CubeColor.orange: _leftCenter,
  };

  /// Translation map from user's physical colors to standard BOY
  Map<CubeColor, CubeColor> get toStandardBoy => {
    _upCenter: CubeColor.white,
    _downCenter: CubeColor.yellow,
    _frontCenter: CubeColor.green,
    _backCenter: CubeColor.blue,
    _rightCenter: CubeColor.red,
    _leftCenter: CubeColor.orange,
  };

  final CubeSolverEngine _solver;

  int _currentStepIndex = 0;
  final Map<CubeColor, List<CubeColor>> _scannedFaces = {};
  ValidationResult? _validationResult;
  SolutionResult? _solutionResult;
  bool _isSolving = false;
  bool _hasNavigatedToSolution = false;
  String? _centerMismatchError;
  Map<CubeColor, List<int>>? _customBaselines;

  ScannerProvider({CubeSolverEngine? solver}) : _solver = solver ?? KociembaSolver();

  /// User-calibrated physical color RGB baselines
  Map<CubeColor, List<int>>? get customBaselines => _customBaselines;

  void setCustomBaselines(Map<CubeColor, List<int>> baselines) {
    _customBaselines = baselines;
    notifyListeners();
  }

  /// Current face being scanned
  CubeColor get currentTargetFace => scanSequence[_currentStepIndex];

  /// Current step index (0 to 5)
  int get currentStepIndex => _currentStepIndex;

  /// Scanned facelets map
  Map<CubeColor, List<CubeColor>> get scannedFaces => Map.unmodifiable(_scannedFaces);

  /// Validation result after capturing 6 faces
  ValidationResult? get validationResult => _validationResult;

  /// Solution result from Kociemba solver
  SolutionResult? get solutionResult => _solutionResult;

  /// Center mismatch warning error
  String? get centerMismatchError => _centerMismatchError;

  /// Solving state flag
  bool get isSolving => _isSolving;

  /// Navigation state flag
  bool get hasNavigatedToSolution => _hasNavigatedToSolution;

  /// Mark solution screen as navigated to prevent duplicate route pushes
  void markNavigatedToSolution() {
    _hasNavigatedToSolution = true;
  }

  /// Save scanned facelets for current face and advance
  Future<void> saveFace(List<CubeColor> faceletColors) async {
    if (faceletColors.length != 9) return;

    final target = currentTargetFace;
    final finalColors = List<CubeColor>.from(faceletColors);

    // Enforce center sticker (index 4) matches expected target face color
    if (finalColors[4] != target) {
      _centerMismatchError = "Center sticker must be ${target.name.toUpperCase()}! Automatically fixed center to ${target.name.toUpperCase()}.";
      AppLogger.warning(_centerMismatchError!, tag: 'ScannerProvider');
      finalColors[4] = target;
    } else {
      _centerMismatchError = null;
    }

    _scannedFaces[target] = finalColors;
    AppLogger.info('Saved scanned face: ${target.name.toUpperCase()} (Step ${_currentStepIndex + 1}/6)', tag: 'ScannerProvider');

    if (_currentStepIndex < scanSequence.length - 1) {
      _currentStepIndex++;
    } else {
      // Completed capturing 6 faces -> assemble and validate
      AppLogger.info('Completed scanning all 6 faces. Triggering validation and solver...', tag: 'ScannerProvider');
      await _validateAndSolve();
    }
    notifyListeners();
  }

  /// Reset scanning progress back to first face
  void resetScan() {
    AppLogger.info('Resetting scan state', tag: 'ScannerProvider');
    _currentStepIndex = 0;
    _scannedFaces.clear();
    _validationResult = null;
    _solutionResult = null;
    _isSolving = false;
    _hasNavigatedToSolution = false;
    notifyListeners();
  }

  /// Go back to previous face step
  void previousStep() {
    if (_currentStepIndex > 0) {
      _currentStepIndex--;
      AppLogger.info('Moved back to scan step $_currentStepIndex (${currentTargetFace.name.toUpperCase()})', tag: 'ScannerProvider');
      notifyListeners();
    }
  }

  /// Manually advance to next face step
  void advanceStep() {
    if (_currentStepIndex < scanSequence.length - 1) {
      _currentStepIndex++;
      AppLogger.info('Advanced to scan step $_currentStepIndex (${currentTargetFace.name.toUpperCase()})', tag: 'ScannerProvider');
      notifyListeners();
    }
  }

  /// Manually update sticker colors for a specific face without triggering premature solve
  void updateFaceStickers(CubeColor faceColor, List<CubeColor> stickers) {
    if (stickers.length != 9) return;
    final finalStickers = List<CubeColor>.from(stickers);

    // Enforce center sticker index 4 matches expected face center
    if (finalStickers[4] != faceColor) {
      _centerMismatchError = "Center sticker cannot be changed! It must be ${faceColor.name.toUpperCase()}.";
      AppLogger.warning(_centerMismatchError!, tag: 'ScannerProvider');
      finalStickers[4] = faceColor;
    } else {
      _centerMismatchError = null;
    }

    _scannedFaces[faceColor] = finalStickers;
    AppLogger.info('Manually updated face stickers for ${faceColor.name.toUpperCase()}', tag: 'ScannerProvider');

    // Reset previous solution state to prevent auto-navigating to stale solution viewer
    _solutionResult = null;
    _validationResult = null;
    _hasNavigatedToSolution = false;

    notifyListeners();
  }

  /// Explicitly trigger validation and pathfinding solver for 6-face matrix
  Future<void> triggerSolve() async {
    _hasNavigatedToSolution = false;
    await _validateAndSolve();
  }

  /// Build standard BOY scanned faces mapping for solver and digital twin compatibility
  Map<CubeColor, List<CubeColor>> getStandardBoyScannedFaces() {
    final translationMap = toStandardBoy;
    final result = <CubeColor, List<CubeColor>>{};

    result[CubeColor.white] = (_scannedFaces[CubeColor.white] ?? List.filled(9, CubeColor.white))
        .map((c) => translationMap[c] ?? c).toList();
    result[CubeColor.red] = (_scannedFaces[rightCenter] ?? List.filled(9, rightCenter))
        .map((c) => translationMap[c] ?? c).toList();
    result[CubeColor.green] = (_scannedFaces[bottomCenter] ?? List.filled(9, bottomCenter))
        .map((c) => translationMap[c] ?? c).toList();
    result[CubeColor.yellow] = (_scannedFaces[CubeColor.yellow] ?? List.filled(9, CubeColor.yellow))
        .map((c) => translationMap[c] ?? c).toList();
    result[CubeColor.orange] = (_scannedFaces[leftCenter] ?? List.filled(9, leftCenter))
        .map((c) => translationMap[c] ?? c).toList();
    result[CubeColor.blue] = (_scannedFaces[topCenter] ?? List.filled(9, topCenter))
        .map((c) => translationMap[c] ?? c).toList();

    return result;
  }

  /// Assemble 54-facelet CubeState and execute solver
  Future<void> _validateAndSolve() async {
    final allFacelets = <Facelet>[];
    int globalIdx = 0;

    if (_scannedFaces.length < 6) return;

    final stdFaces = getStandardBoyScannedFaces();
    final stdScanSequence = [
      CubeColor.white,
      CubeColor.red,
      CubeColor.green,
      CubeColor.yellow,
      CubeColor.orange,
      CubeColor.blue,
    ];

    for (final color in stdScanSequence) {
      final faceColors = stdFaces[color];
      if (faceColors == null || faceColors.length != 9) return;
      for (final fc in faceColors) {
        allFacelets.add(Facelet(index: globalIdx++, color: fc));
      }
    }

    final cubeState = CubeState.fromSingmasterString(
      allFacelets.map((f) => f.notation).join()
    );

    _validationResult = CubeValidator.validate(cubeState);

    if (_validationResult?.isValid == true) {
      _isSolving = true;
      notifyListeners();

      // 1. Construct initial Digital Twin from collected scanned faces data to confirm logic sanity
      final initialTwin = CubeDigitalTwin.fromScannedFaces(_scannedFaces, colorMap: fromStandardBoy);
      AppLogger.info('Constructed initial Digital Twin: ${initialTwin.cubies.length} cubies', tag: 'ScannerProvider');

      final singmasterStr = cubeState.toSingmasterString();
      try {
        // Offload state-space search to background Isolate thread (prevents UI freezing/crashes)
        _solutionResult = await compute(_runSolverInBackground, singmasterStr);
      } catch (e, stackTrace) {
        AppLogger.error(
          'Background Isolate solver computation failed',
          tag: 'ScannerProvider',
          error: e,
          stackTrace: stackTrace,
        );
        _solutionResult = SolutionResult.failure('Isolate error: $e');
      }

      // 2. Perform verification testing of the solution on the Digital Twin representation
      if (_solutionResult?.isSolved == true) {
        AppLogger.info('Testing solution moves on the Digital Twin representation...', tag: 'ScannerProvider');
        var testCube = c.Cube.from(singmasterStr);
        for (final move in _solutionResult!.moves) {
          final moveEnum = c.Move.values.firstWhere((m) => m.toString() == move);
          testCube = testCube.move(moveEnum);
        }

        if (!testCube.isSolved) {
          AppLogger.error('Digital Twin Solution Verification Failed!', tag: 'ScannerProvider');
          _solutionResult = SolutionResult.failure('Verification failed: solution does not solve the digital twin.');
        } else {
          // Construct the final solved Digital Twin to verify correctness
          final solvedFaces = <CubeColor, List<CubeColor>>{};
          final solvedStr = testCube.definition;
          int globalIdx = 0;
          for (final color in stdScanSequence) {
            final colors = <CubeColor>[];
            for (int i = 0; i < 9; i++) {
              final char = solvedStr[globalIdx++];
              final stdColor = _notationToColor(char);
              colors.add(fromStandardBoy[stdColor] ?? stdColor);
            }
            solvedFaces[fromStandardBoy[color] ?? color] = colors;
          }
          final solvedTwin = CubeDigitalTwin.fromScannedFaces(solvedFaces, colorMap: fromStandardBoy);
          AppLogger.info('Digital Twin Solution Verified Successfully! Solved twin constructed.', tag: 'ScannerProvider');
        }
      }

      _isSolving = false;
    }

    notifyListeners();
  }

  @visibleForTesting
  set solutionResultForTesting(SolutionResult? result) {
    _solutionResult = result;
  }

  @visibleForTesting
  void notifyListenersForTesting() {
    notifyListeners();
  }

  CubeColor _notationToColor(String char) {
    switch (char) {
      case 'U': return CubeColor.white;
      case 'R': return CubeColor.red;
      case 'F': return CubeColor.green;
      case 'D': return CubeColor.yellow;
      case 'L': return CubeColor.orange;
      case 'B': return CubeColor.blue;
      default: return CubeColor.white;
    }
  }
}

/// Top-level Isolate worker function for background pathfinding
Future<SolutionResult> _runSolverInBackground(String singmasterStr) async {
  final state = CubeState.fromSingmasterString(singmasterStr);
  return await KociembaSolver().solve(state);
}
