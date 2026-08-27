import '../models/cube_algorithm.dart';

/// Centralized Repository of Rubik's Cube algorithms across 3 difficulty tiers:
/// 1. Beginner (Layer-by-Layer / LBL)
/// 2. Intermediate (2-Look CFOP)
/// 3. Advanced (Full CFOP & Speedcubing Triggers)
class AlgorithmRepository {
  static final List<CubeAlgorithm> _algorithms = [
    // ==========================================
    // 1. BEGINNER (LAYER-BY-LAYER / LBL METHOD)
    // ==========================================
    const CubeAlgorithm(
      id: "lbl_righty",
      name: "Righty Move (Sexy Move)",
      level: AlgorithmLevel.beginner,
      category: "First Layer Corners",
      moves: ["R", "U", "R'", "U'"],
      description: "The fundamental 4-move building block of cubing. Used repeatedly to insert white corner pieces into the bottom layer without disturbing solved pieces.",
      recognitionPattern: "Target white corner piece in top-right position needing insertion into bottom-front-right slot.",
      fingerTricksTips: "Right hand: Push R with right hand, flick U with right index, pull R' down with right thumb, pull U' back with left index.",
    ),
    const CubeAlgorithm(
      id: "lbl_lefty",
      name: "Lefty Move",
      level: AlgorithmLevel.beginner,
      category: "First Layer Corners",
      moves: ["L'", "U'", "L", "U"],
      description: "Mirror of the Righty Move for the left hand. Inserts white corners positioned on the left side into the first layer.",
      recognitionPattern: "Target white corner piece located on the top-left position needing insertion into the bottom-left slot.",
      fingerTricksTips: "Left hand: Push L' with left hand, flick U' with left index, pull L down, flick U with right index.",
    ),
    const CubeAlgorithm(
      id: "lbl_edge_right",
      name: "Middle Layer: Insert Right",
      level: AlgorithmLevel.beginner,
      category: "Second Layer",
      moves: ["U", "R", "U'", "R'", "U'", "F'", "U", "F"],
      description: "Moves an edge piece from the top layer into the middle right edge slot while preserving the completed white layer.",
      recognitionPattern: "Top edge matches front center color and top sticker matches right center color.",
      fingerTricksTips: "Start with U push, execute Righty Move, rotate cube slightly, finish with Lefty insertion.",
    ),
    const CubeAlgorithm(
      id: "lbl_edge_left",
      name: "Middle Layer: Insert Left",
      level: AlgorithmLevel.beginner,
      category: "Second Layer",
      moves: ["U'", "L'", "U", "L", "U", "F", "U'", "F'"],
      description: "Moves an edge piece from the top layer into the middle left edge slot while keeping the first layer intact.",
      recognitionPattern: "Top edge matches front center color and top sticker matches left center color.",
      fingerTricksTips: "Start with U' push, execute Lefty Move, rotate cube slightly, finish with Righty insertion.",
    ),
    const CubeAlgorithm(
      id: "lbl_yellow_cross",
      name: "Yellow Cross (Fur-Urf)",
      level: AlgorithmLevel.beginner,
      category: "Last Layer - Cross",
      moves: ["F", "R", "U", "R'", "U'", "F'"],
      description: "Turns yellow edge pieces face-up to create the yellow cross on top. Works on dot, L-shape, and line patterns.",
      recognitionPattern: "Top yellow face has a horizontal line or L-shape (held in top-left).",
      fingerTricksTips: "Turn F with right thumb, do standard Sexy Move (R U R' U'), then restore front face with F'.",
    ),
    const CubeAlgorithm(
      id: "lbl_sune_edges",
      name: "Sune (Orient Yellow Edges)",
      level: AlgorithmLevel.beginner,
      category: "Last Layer - Edges",
      moves: ["R", "U", "R'", "U", "R", "U2", "R'"],
      description: "Permutes top yellow edge pieces so their side colors align with adjacent centers (Green, Red, Blue, Orange).",
      recognitionPattern: "Yellow cross is complete but edge side colors do not match the centers.",
      fingerTricksTips: "Keep steady grip on right facelet: R U R' U R U2 R' in one smooth flowing motion.",
    ),
    const CubeAlgorithm(
      id: "lbl_niklas_corners",
      name: "Niklas (Permute Yellow Corners)",
      level: AlgorithmLevel.beginner,
      category: "Last Layer - Corners",
      moves: ["U", "R", "U'", "L'", "U", "R'", "U'", "L"],
      description: "Cycles 3 yellow corner pieces into their correct corner positions without necessarily orienting them.",
      recognitionPattern: "One corner in the correct location (held in front-right), other 3 corners scrambled.",
      fingerTricksTips: "Alternate right and left hand lifts: U R U' L' then reverse down with U R' U' L.",
    ),
    const CubeAlgorithm(
      id: "lbl_orient_corners",
      name: "Final Corner Orientation",
      level: AlgorithmLevel.beginner,
      category: "Last Layer - Orientation",
      moves: ["R'", "D'", "R", "D"],
      description: "Repeated 2 to 4 times per corner to twist the final yellow corners upward. Complete the D turn every cycle!",
      recognitionPattern: "All pieces are in their correct slots, but yellow corner stickers face outward instead of up.",
      fingerTricksTips: "Crucial rule: Never rotate the whole cube during this step! Only turn U to bring the next untwisted corner into place.",
    ),

    // ==========================================
    // 2. INTERMEDIATE (2-LOOK CFOP METHOD)
    // ==========================================
    const CubeAlgorithm(
      id: "f2l_basic_right",
      name: "F2L: Basic Right Insert",
      level: AlgorithmLevel.intermediate,
      category: "F2L",
      moves: ["U", "R", "U'", "R'"],
      description: "Inserts a pre-paired corner and edge pair directly into the front-right slot in 4 moves.",
      recognitionPattern: "Corner-edge pair is already matched in the top layer.",
      fingerTricksTips: "Smooth U flick followed by standard R U' R' trigger.",
    ),
    const CubeAlgorithm(
      id: "f2l_basic_left",
      name: "F2L: Basic Left Insert",
      level: AlgorithmLevel.intermediate,
      category: "F2L",
      moves: ["U'", "L'", "U", "L"],
      description: "Inserts a matched corner-edge pair directly into the front-left slot.",
      recognitionPattern: "Corner-edge pair is already matched on top-left.",
      fingerTricksTips: "Left index U' flick, lift L', insert with U, lower L.",
    ),
    const CubeAlgorithm(
      id: "oll_2look_sune",
      name: "2-Look OLL: Sune (OLL 27)",
      level: AlgorithmLevel.intermediate,
      category: "2-Look OLL",
      moves: ["R", "U", "R'", "U", "R", "U2", "R'"],
      description: "Orients all yellow corners when 1 corner is facing up and the remaining 3 face counter-clockwise.",
      recognitionPattern: "Fish shape with 1 yellow corner on top; front-right corner sticker faces front.",
      fingerTricksTips: "Classic speedcubing trigger. Master the U2 double-flick with right index and middle finger.",
    ),
    const CubeAlgorithm(
      id: "oll_2look_antisune",
      name: "2-Look OLL: Anti-Sune (OLL 26)",
      level: AlgorithmLevel.intermediate,
      category: "2-Look OLL",
      moves: ["R", "U2", "R'", "U'", "R", "U'", "R'"],
      description: "Orients all yellow corners when 1 corner faces up and the remaining 3 face clockwise.",
      recognitionPattern: "Fish shape with 1 yellow corner on top; front-left corner sticker faces left.",
      fingerTricksTips: "Mirror of Sune starting with U2 double-flick.",
    ),
    const CubeAlgorithm(
      id: "oll_2look_headlights",
      name: "2-Look OLL: Headlights (OLL 21)",
      level: AlgorithmLevel.intermediate,
      category: "2-Look OLL",
      moves: ["R2", "D", "R'", "U2", "R", "D'", "R'", "U2", "R'"],
      description: "Orients 4 misoriented corners when two headlights face forward and two face backward.",
      recognitionPattern: "Yellow cross with two pairs of matching headlights on opposite sides.",
      fingerTricksTips: "Use left ring finger for bottom D turns without breaking your right-hand grip.",
    ),
    const CubeAlgorithm(
      id: "oll_2look_chameleon",
      name: "2-Look OLL: Chameleon / Bowtie",
      level: AlgorithmLevel.intermediate,
      category: "2-Look OLL",
      moves: ["R'", "F", "R", "B'", "R'", "F'", "R", "B"],
      description: "Orients 2 diagonal misoriented corners (Bowtie case).",
      recognitionPattern: "Two opposite yellow corners are oriented; other two face sideways diagonally.",
      fingerTricksTips: "Alternate F and B moves smoothly using right thumb and index finger.",
    ),
    const CubeAlgorithm(
      id: "pll_2look_t_perm",
      name: "2-Look PLL: T-Permutation",
      level: AlgorithmLevel.intermediate,
      category: "2-Look PLL",
      moves: ["R", "U", "R'", "U'", "R'", "F", "R2", "U'", "R'", "U'", "R", "U", "R'", "F'"],
      description: "Swaps two adjacent corners and two opposite edges. The standard algorithm for solving corner permutations.",
      recognitionPattern: "Two matching corner headlights on left, requiring an adjacent corner swap.",
      fingerTricksTips: "Breakdown: Sexy Move (R U R' U') -> Sledgehammer prep (R' F R2 U' R') -> finish (U' R U R' F').",
    ),
    const CubeAlgorithm(
      id: "pll_2look_y_perm",
      name: "2-Look PLL: Y-Permutation",
      level: AlgorithmLevel.intermediate,
      category: "2-Look PLL",
      moves: ["F", "R", "U'", "R'", "U'", "R", "U", "R'", "F'", "R", "U", "R'", "U'", "R'", "F", "R", "F'"],
      description: "Swaps two diagonally opposite corners.",
      recognitionPattern: "No matching headlights on any side of the last layer.",
      fingerTricksTips: "Composed of two neat triggers: F (R U' R' U') (R U R' F') followed by Sexy Move and Sledgehammer.",
    ),
    const CubeAlgorithm(
      id: "pll_2look_ua_perm",
      name: "2-Look PLL: Ua-Permutation",
      level: AlgorithmLevel.intermediate,
      category: "2-Look PLL",
      moves: ["R", "U'", "R", "U", "R", "U", "R", "U'", "R'", "U'", "R2"],
      description: "Cycles 3 edge pieces clockwise while all 4 corners are solved.",
      recognitionPattern: "1 solid solved bar on back; 3 edges need clockwise rotation.",
      fingerTricksTips: "R-U dominant. Keep right hand steady on the R face while index and middle flick U.",
    ),
    const CubeAlgorithm(
      id: "pll_2look_ub_perm",
      name: "2-Look PLL: Ub-Permutation",
      level: AlgorithmLevel.intermediate,
      category: "2-Look PLL",
      moves: ["R2", "U", "R", "U", "R'", "U'", "R'", "U'", "R'", "U", "R'"],
      description: "Cycles 3 edge pieces counter-clockwise while all 4 corners are solved.",
      recognitionPattern: "1 solid solved bar on back; 3 edges need counter-clockwise rotation.",
      fingerTricksTips: "Counterpart to Ua Perm starting with R2 double turn.",
    ),
    const CubeAlgorithm(
      id: "pll_2look_h_perm",
      name: "2-Look PLL: H-Permutation",
      level: AlgorithmLevel.intermediate,
      category: "2-Look PLL",
      moves: ["R2", "U2", "R", "U2", "R2", "U2", "R2", "U2", "R", "U2", "R2"],
      description: "Swaps opposite edge pairs across the entire top layer.",
      recognitionPattern: "All 4 corners solved; opposite edges need to be swapped with each other.",
      fingerTricksTips: "Rhythm: Double turns with double flicks throughout.",
    ),
    const CubeAlgorithm(
      id: "pll_2look_z_perm",
      name: "2-Look PLL: Z-Permutation",
      level: AlgorithmLevel.intermediate,
      category: "2-Look PLL",
      moves: ["R'", "U'", "R2", "U", "R", "U", "R'", "U'", "R", "U", "R", "U'", "R", "U'", "R'"],
      description: "Swaps adjacent edge pairs across the top layer.",
      recognitionPattern: "All 4 corners solved; adjacent edges need to swap (Front <-> Right, Back <-> Left).",
      fingerTricksTips: "Fast finger-trickable RU-generator variation.",
    ),

    // ==========================================
    // 3. ADVANCED (FULL CFOP & SPEED TRIGGERS)
    // ==========================================
    const CubeAlgorithm(
      id: "speed_sledgehammer",
      name: "Sledgehammer Trigger",
      level: AlgorithmLevel.advanced,
      category: "Speed Triggers",
      moves: ["R'", "F", "R", "F'"],
      description: "One of the most essential 4-move speedcubing triggers. Orients top edges while inserting F2L pairs.",
      recognitionPattern: "Used dynamically during F2L to influence last layer edge orientation.",
      fingerTricksTips: "Right thumb pushes F down, right hand pulls R up, right index flicks F' back.",
    ),
    const CubeAlgorithm(
      id: "speed_hedgeslammer",
      name: "Hedgeslammer Trigger",
      level: AlgorithmLevel.advanced,
      category: "Speed Triggers",
      moves: ["F", "R'", "F'", "R"],
      description: "Inverse of the Sledgehammer trigger. High-speed orientation modifier.",
      recognitionPattern: "F2L insertion variation for tactical edge orientation.",
      fingerTricksTips: "Flick F with right index, pull R' down, reverse F' and restore R.",
    ),
    const CubeAlgorithm(
      id: "pll_jb_perm",
      name: "Full PLL: Jb-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["R", "U", "R'", "F'", "R", "U", "R'", "U'", "R'", "F", "R2", "U'", "R'"],
      description: "High-speed 13-move PLL that swaps front-right corner and right edge.",
      recognitionPattern: "Solid 1x3 solved bar on the left side with 1x2 solved block on right.",
      fingerTricksTips: "One of the fastest algorithms in speedcubing; top cubers execute this under 0.6 seconds.",
    ),
    const CubeAlgorithm(
      id: "pll_ja_perm",
      name: "Full PLL: Ja-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["L'", "U'", "L", "F", "L'", "U'", "L", "U", "L", "F'", "L2", "U", "L"],
      description: "Left-handed mirror of Jb Permutation.",
      recognitionPattern: "Solid 1x3 solved bar on the right side with 1x2 solved block on left.",
      fingerTricksTips: "Mirror Jb mechanics with smooth left hand flicks.",
    ),
    const CubeAlgorithm(
      id: "pll_ra_perm",
      name: "Full PLL: Ra-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["R", "U'", "R'", "U'", "R", "U", "R", "D", "R'", "U'", "R", "D'", "R'", "U2", "R'"],
      description: "Permutes corners and edges with a right-side block.",
      recognitionPattern: "Headlights on left face and a 1x2 block on the front face.",
      fingerTricksTips: "Seamless D and D' bottom flicks using left ring finger.",
    ),
    const CubeAlgorithm(
      id: "pll_rb_perm",
      name: "Full PLL: Rb-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["R'", "U2", "R", "U2", "R'", "F", "R", "U", "R'", "U'", "R'", "F'", "R2"],
      description: "Permutes corners and edges with a left-side block.",
      recognitionPattern: "Headlights on left face and a 1x2 block on the back face.",
      fingerTricksTips: "Starts with double U2s, flows into a T-perm style finish.",
    ),
    const CubeAlgorithm(
      id: "pll_aa_perm",
      name: "Full PLL: Aa-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["R'", "F", "R'", "B2", "R", "F'", "R'", "B2", "R2"],
      description: "Corner-only 3-cycle permutation.",
      recognitionPattern: "Headlights on back face, no matching edge blocks.",
      fingerTricksTips: "B2 double-flick with right index and middle finger from top-back.",
    ),
    const CubeAlgorithm(
      id: "pll_ab_perm",
      name: "Full PLL: Ab-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["R2", "B2", "R", "F", "R'", "B2", "R", "F'", "R"],
      description: "Counter-clockwise corner 3-cycle permutation.",
      recognitionPattern: "Headlights on right face, corners need counter-clockwise swap.",
      fingerTricksTips: "Seamless B2 double-flicks without regripping.",
    ),
    const CubeAlgorithm(
      id: "pll_e_perm",
      name: "Full PLL: E-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["R'", "U", "L'", "D2", "L", "U'", "R", "L'", "U", "R'", "D2", "R", "U'", "L"],
      description: "Diagonal corner-only swap with all edges already solved.",
      recognitionPattern: "Edges are all solved on all 4 faces, but all 4 corners are misplaced diagonally.",
      fingerTricksTips: "Use alternating left-right finger taps for D2 bottom layers.",
    ),
    const CubeAlgorithm(
      id: "pll_f_perm",
      name: "Full PLL: F-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["R'", "U'", "F'", "R", "U", "R'", "U'", "R'", "F", "R2", "U'", "R'", "U'", "R", "U", "R'", "U", "R"],
      description: "18-move adjacent swap preserving a full 1x3 bar.",
      recognitionPattern: "Solid 1x3 solved bar on the front face, with no other solved blocks.",
      fingerTricksTips: "Combines T-Perm setup with a smooth RU finish.",
    ),
    const CubeAlgorithm(
      id: "pll_v_perm",
      name: "Full PLL: V-Permutation",
      level: AlgorithmLevel.advanced,
      category: "Full PLL",
      moves: ["R'", "U", "R'", "U'", "R", "D'", "R'", "D", "R'", "U", "D'", "R2", "U'", "R2", "D", "R2"],
      description: "Diagonal corner and adjacent edge swap.",
      recognitionPattern: "1x2 2x2 corner-edge block on top-front-left.",
      fingerTricksTips: "D' and D bottom pushes executed with left pinky and ring finger.",
    ),
  ];

  /// Get all algorithms in the repository
  static List<CubeAlgorithm> getAllAlgorithms() => List.unmodifiable(_algorithms);

  /// Filter algorithms by difficulty level
  static List<CubeAlgorithm> getByLevel(AlgorithmLevel level) {
    return _algorithms.where((a) => a.level == level).toList();
  }

  /// Filter algorithms by search query
  static List<CubeAlgorithm> search(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) return getAllAlgorithms();
    return _algorithms.where((a) {
      return a.name.toLowerCase().contains(clean) ||
             a.category.toLowerCase().contains(clean) ||
             a.moveSequenceString.toLowerCase().contains(clean) ||
             a.description.toLowerCase().contains(clean);
    }).toList();
  }

  /// Get distinct categories for a given level
  static List<String> getCategoriesForLevel(AlgorithmLevel level) {
    final categories = <String>{};
    for (final a in _algorithms) {
      if (a.level == level) {
        categories.add(a.category);
      }
    }
    return categories.toList();
  }
}
