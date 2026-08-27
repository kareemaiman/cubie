import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_color.dart';
import 'package:rubiks_cube_solver/domain/models/cube_state.dart';
import 'package:rubiks_cube_solver/domain/models/cube_digital_twin.dart';
import 'package:rubiks_cube_solver/domain/models/facelet.dart';
import 'package:rubiks_cube_solver/domain/models/dynamic_face_orientor.dart';
import 'package:rubiks_cube_solver/presentation/state/scanner_provider.dart';
import 'package:rubiks_cube_solver/solver/kociemba_solver.dart';
import 'package:rubiks_cube_solver/domain/validation/cube_validator.dart';
import 'package:rubiks_cube_solver/domain/models/cubie.dart';

void main() {
  test("Test single corner twists on baseline state to find solution", () async {
    const sStr = "DDUBUBRFUFRFURDBRLDRLDFBUFRLLDLDURUBLDFULRBBBRLFFBLDFU";

    // Corner index triplets (U/D, F/B, L/R):
    final cornerIndices = [
      [0, 47, 36], // UBL: U(0), B(47), L(36)
      [2, 45, 11], // UBR: U(2), B(45), R(11)
      [6, 18, 38], // UFL: U(6), F(18), L(38)
      [8, 20, 9],  // UFR: U(8), F(20), R(9)
      [27, 24, 44],// DFL: D(27), F(24), L(44)
      [29, 26, 15],// DFR: D(29), F(26), R(15)
      [33, 53, 42],// DBL: D(33), B(53), L(42)
      [35, 51, 17],// DBR: D(35), B(51), R(17)
    ];

    final cornerNames = ["UBL", "UBR", "UFL", "UFR", "DFL", "DFR", "DBL", "DBR"];
    final solver = KociembaSolver();

    for (int i = 0; i < cornerIndices.length; i++) {
      final triplet = cornerIndices[i];
      
      // Try twist 1: a->b, b->c, c->a
      final chars1 = sStr.split('');
      final tempA = chars1[triplet[0]];
      final tempB = chars1[triplet[1]];
      final tempC = chars1[triplet[2]];
      
      chars1[triplet[0]] = tempC;
      chars1[triplet[1]] = tempA;
      chars1[triplet[2]] = tempB;
      
      final str1 = chars1.join('');
      try {
        final sol1 = await solver.solve(CubeState.fromSingmasterString(str1));
        print("SUCCESS! Corner ${cornerNames[i]} twisted solved with ${sol1.moves.length} moves: ${sol1.moves}");
        print("Solvable Singmaster string: $str1");
        return;
      } catch (_) {}

      // Try twist 2: a->c, b->a, c->b
      final chars2 = sStr.split('');
      chars2[triplet[0]] = tempB;
      chars2[triplet[1]] = tempC;
      chars2[triplet[2]] = tempA;
      
      final str2 = chars2.join('');
      try {
        final sol2 = await solver.solve(CubeState.fromSingmasterString(str2));
        print("SUCCESS! Corner ${cornerNames[i]} reverse-twisted solved with ${sol2.moves.length} moves: ${sol2.moves}");
        print("Solvable Singmaster string: $str2");
        return;
      } catch (_) {}
    }

    print("No single corner twist solved it. Let's check single edge flips.");
    // Edge index pairs:
    final edgeIndices = [
      [1, 46], // UB
      [3, 37], // UL
      [5, 10], // UR
      [7, 19], // UF
      [28, 43],// DL
      [30, 25],// DF
      [32, 16],// DR
      [34, 52],// DB
      [21, 41],// FL
      [23, 12],// FR
      [48, 39],// BL
      [50, 14],// BR
    ];

    for (int i = 0; i < edgeIndices.length; i++) {
      final pair = edgeIndices[i];
      final chars = sStr.split('');
      final temp = chars[pair[0]];
      chars[pair[0]] = chars[pair[1]];
      chars[pair[1]] = temp;
      
      final str = chars.join('');
      try {
        final sol = await solver.solve(CubeState.fromSingmasterString(str));
        print("SUCCESS! Edge $i flipped solved with ${sol.moves.length} moves: ${sol.moves}");
        print("Solvable Singmaster string: $str");
        return;
      } catch (_) {}
    }
  });
}
