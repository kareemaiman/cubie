import 'package:flutter_test/flutter_test.dart';
import 'package:rubiks_cube_solver/domain/models/cube_state.dart';
import 'package:rubiks_cube_solver/solver/kociemba_solver.dart';

/// Singmaster layout reference (0-indexed):
/// U(0-8), R(9-17), F(18-26), D(27-35), L(36-44), B(45-53)
/// U corners: UBL=0, UBR=2, UFL=6, UFR=8
/// R: URF=9, URB=11, DRF=15, DRB=17
/// F: UFL=18, UFR=20, DFL=24, DFR=26
/// D: DFL=27, DFR=29, DBL=33, DBR=35
/// L: UBL=36, UFL=38, DBL=42, DFL=44
/// B: UBR=45, UBL=47, DBR=51, DBL=53

const String _solved = 'UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB';

List<String> _state() => _solved.split('');

void main() {
  group("Kociemba Solver Comprehensive Permutation Tests", () {

    // ── U move ─────────────────────────────────────────────────────────────
    test("U move applies 90 degree clockwise rotation to U face and adjacent layers", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "U");
      final str = s.join('');
      // U face stays all U
      expect(str.substring(0, 9), equals('UUUUUUUUU'));
      // U CW (from above): R→F, F→L, L→B, B→R
      // F top row (18,19,20) gets R content
      expect(str[18], equals('R')); expect(str[19], equals('R')); expect(str[20], equals('R'));
      // L top row (36,37,38) gets F content
      expect(str[36], equals('F')); expect(str[37], equals('F')); expect(str[38], equals('F'));
      // B top row (45,46,47) gets L content
      expect(str[45], equals('L')); expect(str[46], equals('L')); expect(str[47], equals('L'));
      // R top row (9,10,11) gets B content
      expect(str[9],  equals('B')); expect(str[10], equals('B')); expect(str[11], equals('B'));
    });

    test("U' move reverses U move", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "U");
      KociembaSolver.applyMoveToState(s, "U'");
      expect(s.join(''), equals(_solved));
    });

    // ── R move ─────────────────────────────────────────────────────────────
    test("R move applies 90 degree clockwise rotation to R face and adjacent layers", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "R");
      final str = s.join('');
      // R face stays all R
      expect(str.substring(9, 18), equals('RRRRRRRRR'));
      // R CW (from right): F→U, U→B, B→D, D→F
      // U right col (2,5,8) gets F right col content
      expect(str[2], equals('F')); expect(str[5], equals('F')); expect(str[8], equals('F'));
      // B right col (45,48,51) gets U right col content
      expect(str[45], equals('U')); expect(str[48], equals('U')); expect(str[51], equals('U'));
      // D right col (29,32,35) gets B right col content
      expect(str[29], equals('B')); expect(str[32], equals('B')); expect(str[35], equals('B'));
      // F right col (20,23,26) gets D right col content
      expect(str[20], equals('D')); expect(str[23], equals('D')); expect(str[26], equals('D'));
    });

    test("R' move reverses R move", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "R");
      KociembaSolver.applyMoveToState(s, "R'");
      expect(s.join(''), equals(_solved));
    });

    // ── L move ─────────────────────────────────────────────────────────────
    test("L move applies 90 degree clockwise rotation to L face and adjacent layers", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "L");
      final str = s.join('');
      // L face stays all L
      expect(str.substring(36, 45), equals('LLLLLLLLL'));
      // L CW (from left): U→F, F→D, D→B, B→U
      // F left col (18,21,24) gets U left col content
      expect(str[18], equals('U')); expect(str[21], equals('U')); expect(str[24], equals('U'));
      // D left col (27,30,33) gets F left col content
      expect(str[27], equals('F')); expect(str[30], equals('F')); expect(str[33], equals('F'));
      // B right col from front (47,50,53) gets D left col content
      expect(str[47], equals('D')); expect(str[50], equals('D')); expect(str[53], equals('D'));
      // U left col (0,3,6) gets B content
      expect(str[0], equals('B')); expect(str[3], equals('B')); expect(str[6], equals('B'));
    });

    test("L' move reverses L move", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "L");
      KociembaSolver.applyMoveToState(s, "L'");
      expect(s.join(''), equals(_solved));
    });

    // ── D move ─────────────────────────────────────────────────────────────
    test("D move applies 90 degree clockwise rotation to D face and adjacent layers", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "D");
      final str = s.join('');
      // D face stays all D
      expect(str.substring(27, 36), equals('DDDDDDDDD'));
      // D CW (from below): F→R, R→B, B→L, L→F
      // R bottom row (15,16,17) gets F bottom row content
      expect(str[15], equals('F')); expect(str[16], equals('F')); expect(str[17], equals('F'));
      // B bottom row (51,52,53) gets R bottom row content
      expect(str[51], equals('R')); expect(str[52], equals('R')); expect(str[53], equals('R'));
      // L bottom row (42,43,44) gets B bottom row content
      expect(str[42], equals('B')); expect(str[43], equals('B')); expect(str[44], equals('B'));
      // F bottom row (24,25,26) gets L bottom row content
      expect(str[24], equals('L')); expect(str[25], equals('L')); expect(str[26], equals('L'));
    });

    test("D' move reverses D move", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "D");
      KociembaSolver.applyMoveToState(s, "D'");
      expect(s.join(''), equals(_solved));
    });

    // ── F move ─────────────────────────────────────────────────────────────
    test("F move applies 90 degree clockwise rotation to F face and adjacent layers", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "F");
      final str = s.join('');
      // F face stays all F
      expect(str.substring(18, 27), equals('FFFFFFFFF'));
      // F CW (from front): U→R, R→D, D→L, L→U
      // R left col (9,12,15) gets U bottom row content
      expect(str[9],  equals('U')); expect(str[12], equals('U')); expect(str[15], equals('U'));
      // D top row (27,28,29) gets R left col content
      expect(str[27], equals('R')); expect(str[28], equals('R')); expect(str[29], equals('R'));
      // L right col (38,41,44) gets D top row content
      expect(str[38], equals('D')); expect(str[41], equals('D')); expect(str[44], equals('D'));
      // U bottom row (6,7,8) gets L right col content
      expect(str[6],  equals('L')); expect(str[7],  equals('L')); expect(str[8],  equals('L'));
    });

    test("F' move reverses F move", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "F");
      KociembaSolver.applyMoveToState(s, "F'");
      expect(s.join(''), equals(_solved));
    });

    // ── B move ─────────────────────────────────────────────────────────────
    test("B move applies 90 degree clockwise rotation to B face and adjacent layers", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "B");
      final str = s.join('');
      // B face stays all B
      expect(str.substring(45, 54), equals('BBBBBBBBB'));
      // B CW (from back): U→L, L→D, D→R, R→U
      // L left col from back (36,39,42) gets U top row content
      expect(str[36], equals('U')); expect(str[39], equals('U')); expect(str[42], equals('U'));
      // D bottom row (33,34,35) gets L left col content
      expect(str[33], equals('L')); expect(str[34], equals('L')); expect(str[35], equals('L'));
      // R right col (11,14,17) gets D bottom row content
      expect(str[11], equals('D')); expect(str[14], equals('D')); expect(str[17], equals('D'));
      // U top row (0,1,2) gets R right col content
      expect(str[0],  equals('R')); expect(str[1],  equals('R')); expect(str[2],  equals('R'));
    });

    test("B' move reverses B move", () {
      final s = _state();
      KociembaSolver.applyMoveToState(s, "B");
      KociembaSolver.applyMoveToState(s, "B'");
      expect(s.join(''), equals(_solved));
    });

    // ── Solver integration tests ────────────────────────────────────────────
    test("6-move algorithm (F R U R' U' F') scrambles and solver solves back", () async {
      final solver = KociembaSolver();
      final s = _state();
      for (final m in ["F", "R", "U", "R'", "U'", "F'"]) {
        KociembaSolver.applyMoveToState(s, m);
      }
      final scrambledState = CubeState.fromSingmasterString(s.join(''));
      final result = await solver.solve(scrambledState);
      expect(result.isSolved, isTrue);

      final testState = List<String>.from(s);
      for (final m in result.moves) {
        KociembaSolver.applyMoveToState(testState, m);
      }
      expect(testState.join(''), equals(_solved));
    });

    test("10-move deep scramble (R U R' U' R' F R2 U' R' U' R U R' F') solver finds solution", () async {
      final solver = KociembaSolver();
      final s = _state();
      for (final m in ["R", "U", "R'", "U'", "R'", "F", "R2", "U'", "R'", "U'", "R", "U", "R'", "F'"]) {
        KociembaSolver.applyMoveToState(s, m);
      }
      final scrambledState = CubeState.fromSingmasterString(s.join(''));
      final result = await solver.solve(scrambledState);
      expect(result.isSolved, isTrue);
      expect(result.moves.isNotEmpty, isTrue);

      // Verify solution actually restores solved state
      final testState = List<String>.from(s);
      for (final m in result.moves) {
        KociembaSolver.applyMoveToState(testState, m);
      }
      expect(testState.join(''), equals(_solved));
    });
  });
}
