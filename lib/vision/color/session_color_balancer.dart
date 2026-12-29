import '../../domain/models/cube_color.dart';
import '../lab/lab_color_segmenter.dart';
import 'sticker_classifier.dart';

/// Re-reads a whole scan using the six center stickers as color references.
///
/// The centers have known colors and were seen under the same light as the
/// other stickers, so comparing against them cancels warm, cool or dim light.
/// Exactly nine stickers of each color are assigned.
class SessionColorBalancer {
  /// Returns corrected faces, or null when the scan cannot be balanced.
  ///
  /// [samples] holds nine RGB readings per face. Faces listed in [trusted]
  /// were set by hand and are kept as they are.
  static Map<CubeColor, List<CubeColor>>? balance({
    required Map<CubeColor, List<CubeColor>> faces,
    required Map<CubeColor, List<List<int>>> samples,
    Set<CubeColor> trusted = const {},
  }) {
    if (faces.length != 6 || samples.length != 6) return null;

    final references = {
      for (final e in samples.entries) e.key: _lab(e.value[4]),
    };
    final result = {
      for (final e in faces.entries) e.key: List<CubeColor>.from(e.value),
    };

    final quota = {for (final color in CubeColor.values) color: 9};
    final free = <(CubeColor, int)>[];
    for (final face in result.keys) {
      for (int i = 0; i < 9; i++) {
        if (i == 4 || trusted.contains(face)) {
          final color = result[face]![i];
          quota[color] = quota[color]! - 1;
        } else {
          free.add((face, i));
        }
      }
    }

    final slots = [
      for (final e in quota.entries)
        for (int i = 0; i < e.value; i++) e.key,
    ];
    if (quota.values.any((q) => q < 0) || slots.length != free.length) {
      return null;
    }

    final cost = [
      for (final (face, i) in free)
        () {
          final lab = _lab(samples[face]![i]);
          return [for (final color in slots) lab.deltaE(references[color]!)];
        }(),
    ];
    final assigned = _minimumCostAssignment(cost);
    for (int n = 0; n < free.length; n++) {
      final (face, i) = free[n];
      result[face]![i] = slots[assigned[n]];
    }
    return result;
  }

  static LabColorValue _lab(List<int> rgb) {
    final n = StickerClassifier.normalize(rgb);
    return LabColorValue.fromRGB(n[0], n[1], n[2]);
  }

  /// Hungarian algorithm on a square matrix: the column chosen for each row
  static List<int> _minimumCostAssignment(List<List<double>> cost) {
    final n = cost.length;
    final rowPotential = List<double>.filled(n + 1, 0);
    final colPotential = List<double>.filled(n + 1, 0);
    final rowOfCol = List<int>.filled(n + 1, 0);
    final previous = List<int>.filled(n + 1, 0);

    for (int row = 1; row <= n; row++) {
      rowOfCol[0] = row;
      var col = 0;
      final slack = List<double>.filled(n + 1, double.infinity);
      final used = List<bool>.filled(n + 1, false);
      do {
        used[col] = true;
        final current = rowOfCol[col];
        var delta = double.infinity;
        var next = 0;
        for (int j = 1; j <= n; j++) {
          if (used[j]) continue;
          final reduced =
              cost[current - 1][j - 1] - rowPotential[current] - colPotential[j];
          if (reduced < slack[j]) {
            slack[j] = reduced;
            previous[j] = col;
          }
          if (slack[j] < delta) {
            delta = slack[j];
            next = j;
          }
        }
        for (int j = 0; j <= n; j++) {
          if (used[j]) {
            rowPotential[rowOfCol[j]] += delta;
            colPotential[j] -= delta;
          } else {
            slack[j] -= delta;
          }
        }
        col = next;
      } while (rowOfCol[col] != 0);
      do {
        rowOfCol[col] = rowOfCol[previous[col]];
        col = previous[col];
      } while (col != 0);
    }

    final colOfRow = List<int>.filled(n, 0);
    for (int j = 1; j <= n; j++) {
      colOfRow[rowOfCol[j] - 1] = j - 1;
    }
    return colOfRow;
  }
}
