import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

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
        subtitle: "Scan your scrambled cube with the camera, then solve it move by move.",
        icon: Icons.view_in_ar_rounded,
        accentColor: AppTheme.accent,
        visualType: "cube_intro",
        bulletPoints: [
          "Scan all six faces with your camera.",
          "The app checks the colors make a real, solvable cube.",
          "Follow the animated moves until it is solved.",
        ],
        proTip: "No speedcubing experience needed. Tap any picture in this guide to replay it.",
      ),
      OnboardingSlideData(
        category: "STEP 1: CENTERS SETUP",
        title: "Upfront Center Configuration",
        subtitle: "Only needed if your cube's colors are arranged differently from the usual one.",
        icon: Icons.tune_rounded,
        accentColor: AppTheme.accent,
        visualType: "orientation_compass",
        bulletPoints: [
          "The usual layout: white opposite yellow, green opposite blue, red opposite orange.",
          "To change it, open the menu and choose Configure Cube Centers.",
          "Pick the center color for each side. The neighbouring sides are worked out for you.",
        ],
        proTip: "BOY Preset on that screen restores the usual layout.",
      ),
      OnboardingSlideData(
        category: "STEP 2: CAMERA SCAN",
        title: "Scanning Your Cube",
        subtitle: "Scan in this order, holding the cube as the banner says.",
        icon: Icons.camera_enhance_rounded,
        accentColor: AppTheme.accent,
        visualType: "camera_grid",
        bulletPoints: [
          "The colored ring marks which center belongs in the middle.",
          "Fill the grid with the face, wait for the squares to match, then tap CAPTURE FACE.",
          "After the sixth face, colors are double-checked against the six centers and the cube is solved.",
        ],
        proTip: "Colors look off? Run Color Calibration from the menu. The flash button helps in the dark, but can cause glare.",
      ),
      OnboardingSlideData(
        category: "STEP 3: MANUAL EDITING",
        title: "Manual Color Overrides",
        subtitle: "Fix a sticker the camera misread, or enter the cube by hand.",
        icon: Icons.color_lens_rounded,
        accentColor: AppTheme.accent,
        visualType: "manual_edit",
        bulletPoints: [
          "Tap the pencil in the top bar to edit the current face.",
          "Tap MANUAL INPUT below the camera to fill in all six faces.",
          "The round arrow in the top bar starts the scan again.",
        ],
        proTip: "A real cube has exactly 9 stickers of each color.",
      ),
      OnboardingSlideData(
        category: "STEP 4: 3D SOLUTION",
        title: "Interactive 3D Move Player",
        subtitle: "Hold the cube with WHITE on top and GREEN facing you, and keep it that way.",
        icon: Icons.play_circle_fill_rounded,
        accentColor: AppTheme.accent,
        visualType: "solution_player",
        bulletPoints: [
          "R, L, U, D, F, B name the face to turn: right, left, up, down, front, back.",
          "A letter alone is a quarter turn clockwise, looking straight at that face.",
          "R' is counter-clockwise. R2 is a half turn.",
          "Play, pause or step through the moves. Drag the cube to look around it.",
        ],
        proTip: "With a different center layout, hold your Top color up and your Front color toward you.",
      ),
      OnboardingSlideData(
        category: "YOU'RE READY!",
        title: "Ready to Solve",
        subtitle: "Grab your cube and start scanning.",
        icon: Icons.check_circle_rounded,
        accentColor: AppTheme.accent,
        visualType: "ready_cta",
        bulletPoints: [
          "This guide is in the menu under User Guide & Tutorial.",
          "Scan in even light, with no strong glare on the stickers.",
          "Want to learn to solve it yourself? Open the Algorithm Library from the menu.",
        ],
        proTip: "Tap START SOLVING to go to the camera.",
      ),
    ];
  }
}
