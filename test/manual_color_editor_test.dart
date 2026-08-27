import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';

void main() {
  group("Manual Facelet Color Editor Tests", () {
    test("Updating face stickers modifies ScannerProvider state", () async {
      final provider = ScannerProvider();
      
      final initialWhite = List.filled(9, CubeColor.white);
      await provider.saveFace(initialWhite);
      expect(provider.scannedFaces[CubeColor.white], equals(initialWhite));

      final updatedWhite = List.from(initialWhite)..[0] = CubeColor.yellow;
      provider.updateFaceStickers(CubeColor.white, updatedWhite.cast<CubeColor>());

      expect(provider.scannedFaces[CubeColor.white]![0], equals(CubeColor.yellow));
    });
  });
}
