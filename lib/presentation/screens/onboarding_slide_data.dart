import 'package:flutter/material.dart';

/// Data model representing a single step/slide in the interactive onboarding tutorial.
class OnboardingSlideData {
  /// Category badge displayed at the top of the slide (e.g. "OVERVIEW", "SCANNER").
  final String category;

  /// Main title of the slide.
  final String title;

  /// Subtitle or short description explaining the feature.
  final String subtitle;

  /// Icon representing the step.
  final IconData icon;

  /// Accent color for icons, highlights, and badges.
  final Color accentColor;

  /// List of bullet points or core instructions.
  final List<String> bulletPoints;

  /// Optional pro tip or helpful hint box at the bottom of the card.
  final String? proTip;

  /// Identifier tag for optional custom visual preview cards.
  final String visualType;

  const OnboardingSlideData({
    required this.category,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.bulletPoints,
    this.proTip,
    required this.visualType,
  });
}

/// Predefined list of comprehensive tutorial slides teaching all core features of the app.
class OnboardingSlideRepository {
  /// Returns the complete list of 6 guided tutorial slides.
  static List<OnboardingSlideData> getSlides() {
    return const [
      OnboardingSlideData(
        category: "GETTING STARTED",
        title: "Welcome to Cubie",
        subtitle: "The intelligent 3D visual Rubik's Cube solver powered by computer vision and optimal algorithms.",
        icon: Icons.view_in_ar_rounded,
        accentColor: Colors.amber,
        visualType: "cube_intro",
        bulletPoints: [
          "Scan any 3x3 Rubik's Cube with your device camera.",
          "Automatic color recognition & physical cube validation.",
          "Calculates an optimal solution in seconds with step-by-step 3D animations.",
        ],
        proTip: "No speedcubing experience needed — just follow the on-screen steps!",
      ),
      OnboardingSlideData(
        category: "STEP 1: CENTERS SETUP",
        title: "Upfront Center Configuration",
        subtitle: "Set your 6 physical center colors once — no repetitive side inputs required!",
        icon: Icons.tune_rounded,
        accentColor: Colors.orangeAccent,
        visualType: "orientation_compass",
        bulletPoints: [
          "Confirm or customize the 6 face centers on the unfolded cube net.",
          "All 4 adjacent sides for every face are mathematically derived automatically.",
          "Use the Standard BOY preset or define any custom physical color scheme.",
        ],
        proTip: "You can tap the Centers (Sliders) icon in the top bar to adjust centers anytime!",
      ),
      OnboardingSlideData(
        category: "STEP 2: CAMERA SCAN",
        title: "Scanning Your Cube",
        subtitle: "Capture each of the 6 faces in order using the live 3x3 alignment grid.",
        icon: Icons.camera_enhance_rounded,
        accentColor: Colors.cyanAccent,
        visualType: "camera_grid",
        bulletPoints: [
          "Follow the top guidance banner: White -> Red -> Green -> Yellow -> Orange -> Blue.",
          "Align all 9 stickers within the 3x3 overlay grid on screen.",
          "Tap 'Capture Face' when the detected colors match your cube face.",
        ],
        proTip: "Hold the cube in uniform room lighting without strong glare or harsh shadows.",
      ),
      OnboardingSlideData(
        category: "STEP 3: MANUAL EDITING",
        title: "Manual Color Overrides",
        subtitle: "Fix any misrecognized stickers or enter the entire cube manually.",
        icon: Icons.color_lens_rounded,
        accentColor: Colors.purpleAccent,
        visualType: "manual_edit",
        bulletPoints: [
          "Tap the 'Edit' pencil icon in the AppBar to fix any sticker on the current face.",
          "Select the sticker and choose the exact color switch with the color palette.",
          "Switch to 'Full 6-Face Entry' (Grid icon in AppBar) to input the whole cube at once.",
        ],
        proTip: "Every valid Rubik's cube has exactly 9 stickers of each color.",
      ),
      OnboardingSlideData(
        category: "STEP 4: 3D SOLUTION",
        title: "Interactive 3D Move Player",
        subtitle: "Follow step-by-step moves with a rotatable 3D Digital Twin.",
        icon: Icons.play_circle_fill_rounded,
        accentColor: Colors.lightGreenAccent,
        visualType: "solution_player",
        bulletPoints: [
          "Drag to rotate and zoom the 3D cube from any perspective.",
          "Use Play/Pause, Step Forward (Next), and Step Back (Previous) to follow along.",
          "Standard Singmaster move notation (R, U, L, F, D, B) is highlighted on each turn.",
        ],
        proTip: "An apostrophe (e.g. R') means counter-clockwise, and a '2' (e.g. U2) means a double turn.",
      ),
      OnboardingSlideData(
        category: "YOU'RE READY!",
        title: "Ready to Solve",
        subtitle: "Everything is set! Grab your cube and let's solve it together.",
        icon: Icons.check_circle_rounded,
        accentColor: Colors.amberAccent,
        visualType: "ready_cta",
        bulletPoints: [
          "Need help again? Tap the Help (?) button in the top bar anytime.",
          "Ensure adequate lighting and steady hands when pointing the camera.",
          "Have fun mastering the Rubik's Cube!",
        ],
        proTip: "Tap 'Start Solving' below to launch the camera scanner immediately.",
      ),
    ];
  }
}
