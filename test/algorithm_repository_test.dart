import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_algorithm.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/repositories/algorithm_repository.dart';

void main() {
  group('AlgorithmRepository Tests', () {
    test('Repository provides algorithms for all 3 difficulty tiers', () {
      final beginner = AlgorithmRepository.getByLevel(AlgorithmLevel.beginner);
      final intermediate = AlgorithmRepository.getByLevel(AlgorithmLevel.intermediate);
      final advanced = AlgorithmRepository.getByLevel(AlgorithmLevel.advanced);

      expect(beginner.isNotEmpty, isTrue);
      expect(intermediate.isNotEmpty, isTrue);
      expect(advanced.isNotEmpty, isTrue);

      final total = AlgorithmRepository.getAllAlgorithms();
      expect(total.length, equals(beginner.length + intermediate.length + advanced.length));
    });

    test('Every algorithm has valid Singmaster moves and metadata', () {
      final allAlgs = AlgorithmRepository.getAllAlgorithms();

      for (final alg in allAlgs) {
        expect(alg.id.isNotEmpty, isTrue);
        expect(alg.name.isNotEmpty, isTrue);
        expect(alg.moves.isNotEmpty, isTrue);
        expect(alg.moveCount, greaterThan(0));
        expect(alg.description.isNotEmpty, isTrue);
        expect(alg.recognitionPattern.isNotEmpty, isTrue);
        expect(alg.fingerTricksTips.isNotEmpty, isTrue);

        // Validate that getInitialSetupFaces() returns exactly 6 faces with 9 facelets each
        final setupFaces = alg.getInitialSetupFaces();
        expect(setupFaces.keys.length, equals(6));
        for (final faceColor in CubeColor.values) {
          expect(setupFaces[faceColor]?.length, equals(9));
        }
      }
    });

    test('Search filters algorithms by name, category, and move sequence', () {
      // Search by name
      final suneResults = AlgorithmRepository.search("Sune");
      expect(suneResults.any((a) => a.name.contains("Sune")), isTrue);

      // Search by notation
      final sexyMoveResults = AlgorithmRepository.search("R U R' U'");
      expect(sexyMoveResults.isNotEmpty, isTrue);

      // Search by category
      final f2lResults = AlgorithmRepository.search("F2L");
      expect(f2lResults.any((a) => a.category == "F2L"), isTrue);
    });

    test('getCategoriesForLevel returns distinct categories', () {
      final begCategories = AlgorithmRepository.getCategoriesForLevel(AlgorithmLevel.beginner);
      expect(begCategories.contains("First Layer Corners"), isTrue);
      expect(begCategories.contains("Second Layer"), isTrue);
      expect(begCategories.contains("Last Layer - Cross"), isTrue);
    });
  });
}
