import '../../core/utils/logger.dart';
import '../models/cube_color.dart';
import '../models/cube_state.dart';
import '../../core/i18n/translations.dart';

/// Result object returned by [CubeValidator]
class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  const ValidationResult.valid()
      : isValid = true,
        errorMessage = null;

  const ValidationResult.invalid(this.errorMessage) : isValid = false;

  @override
  String toString() => isValid ? 'ValidationResult(Valid)' : 'ValidationResult(Invalid: $errorMessage)';
}

/// Cube State Validator
/// Ensures facelet count, center orientation, and sticker counts are valid before solving.
class CubeValidator {

  /// Validate complete [CubeState]
  static ValidationResult validate(CubeState state) {
    if (state.facelets.length != 54) {
      return ValidationResult.invalid(tr('Invalid facelet count: {n} (expected 54)', {'n': state.facelets.length}));
    }

    // 1. Check sticker counts (must have exactly 9 of each color)
    final counts = state.getColorCounts();
    for (final entry in counts.entries) {
      if (entry.value != 9) {
        final msg = tr('Incorrect count for color {color}: found {n} (expected 9)', {'color': tr(entry.key.name), 'n': entry.value});
        AppLogger.warning('CubeValidator failed: $msg', tag: 'CubeValidator');
        return ValidationResult.invalid(msg);
      }
    }

    // 2. Extract actual 6 center piece colors (U=4, R=13, F=22, D=31, L=40, B=49)
    final uCenter = state.facelets[4].color;
    final rCenter = state.facelets[13].color;
    final fCenter = state.facelets[22].color;
    final dCenter = state.facelets[31].color;
    final lCenter = state.facelets[40].color;
    final bCenter = state.facelets[49].color;

    final centers = [uCenter, rCenter, fCenter, dCenter, lCenter, bCenter];
    if (centers.toSet().length != 6) {
      final msg = tr('Invalid center colors: all 6 face centers must have distinct colors');
      AppLogger.warning('CubeValidator failed: $msg', tag: 'CubeValidator');
      return ValidationResult.invalid(msg);
    }

    // 3. Construct 26-Cubie Digital Twin and validate physical piece uniqueness.
    // Build opposite pairs dynamically from the 6 observed center colors.
    // In a valid cube, U↔D, F↔B, R↔L are opposite. We don't assume a fixed color scheme.
    final oppositePairs = <Set<CubeColor>>{
      {uCenter, dCenter}, // U opposite D
      {fCenter, bCenter}, // F opposite B
      {rCenter, lCenter}, // R opposite L
    };

    final digitalTwin = state.toDigitalTwin();

    if (!digitalTwin.validatePhysicalIntegrity(oppositePairs: oppositePairs)) {
      final msg = tr('Invalid physical piece configuration: Piece contains duplicate or opposing face colors');
      AppLogger.warning('CubeValidator failed: $msg', tag: 'CubeValidator');
      return ValidationResult.invalid(msg);
    }

    // 4. Verify all 12 unique physical edges exist exactly once
    final expectedEdges = <Set<CubeColor>>[
      {uCenter, fCenter}, // UF
      {uCenter, rCenter}, // UR
      {uCenter, bCenter}, // UB
      {uCenter, lCenter}, // UL
      {dCenter, fCenter}, // DF
      {dCenter, rCenter}, // DR
      {dCenter, bCenter}, // DB
      {dCenter, lCenter}, // DL
      {fCenter, rCenter}, // FR
      {fCenter, lCenter}, // FL
      {bCenter, rCenter}, // BR
      {bCenter, lCenter}, // BL
    ];

    final actualEdges = digitalTwin.edges.map((e) => e.stickers.values.toSet()).toList();
    for (final expected in expectedEdges) {
      final matchCount = actualEdges.where((e) => e.length == 2 && e.containsAll(expected)).length;
      if (matchCount != 1) {
        final colorNames = expected.map((c) => c.name.toUpperCase()).join('-');
        final msg = tr('Physical edge error: Edge [{colors}] occurs {n} times (expected exactly 1)', {'colors': colorNames, 'n': matchCount});
        AppLogger.warning('CubeValidator failed: $msg', tag: 'CubeValidator');
        return ValidationResult.invalid(msg);
      }
    }

    // 5. Verify all 8 unique physical corners exist exactly once
    final expectedCorners = <Set<CubeColor>>[
      {uCenter, fCenter, rCenter}, // UFR
      {uCenter, fCenter, lCenter}, // UFL
      {uCenter, bCenter, rCenter}, // UBR
      {uCenter, bCenter, lCenter}, // UBL
      {dCenter, fCenter, rCenter}, // DFR
      {dCenter, fCenter, lCenter}, // DFL
      {dCenter, bCenter, rCenter}, // DBR
      {dCenter, bCenter, lCenter}, // DBL
    ];

    final actualCorners = digitalTwin.corners.map((c) => c.stickers.values.toSet()).toList();
    for (final expected in expectedCorners) {
      final matchCount = actualCorners.where((c) => c.length == 3 && c.containsAll(expected)).length;
      if (matchCount != 1) {
        final colorNames = expected.map((c) => c.name.toUpperCase()).join('-');
        final msg = tr('Physical corner error: Corner [{colors}] occurs {n} times (expected exactly 1)', {'colors': colorNames, 'n': matchCount});
        AppLogger.warning('CubeValidator failed: $msg', tag: 'CubeValidator');
        return ValidationResult.invalid(msg);
      }
    }

    AppLogger.info('CubeState passed all 26-piece physical validation checks', tag: 'CubeValidator');
    return const ValidationResult.valid();
  }
}
