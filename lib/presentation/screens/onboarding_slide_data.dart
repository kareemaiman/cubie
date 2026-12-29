import 'dart:convert';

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
    required this.bulletPoints,
    this.proTip,
    required this.visualType,
  });

  factory OnboardingSlideData.fromJson(Map<String, dynamic> json) => OnboardingSlideData(
        category: json['category'] as String,
        title: json['title'] as String,
        subtitle: json['subtitle'] as String,
        icon: _icons[json['icon']] ?? Icons.help_outline_rounded,
        bulletPoints: List<String>.from(json['bulletPoints'] as List),
        proTip: json['proTip'] as String?,
        visualType: json['visualType'] as String,
      );

  /// Icons a slide can name. Listed here so the build keeps them.
  static const _icons = <String, IconData>{
    'view_in_ar_rounded': Icons.view_in_ar_rounded,
    'tune_rounded': Icons.tune_rounded,
    'camera_enhance_rounded': Icons.camera_enhance_rounded,
    'color_lens_rounded': Icons.color_lens_rounded,
    'play_circle_fill_rounded': Icons.play_circle_fill_rounded,
    'check_circle_rounded': Icons.check_circle_rounded,
  };
}

/// The tutorial slides of assets/data/guide.json.
class OnboardingSlideRepository {
  static List<OnboardingSlideData> _slides = [];

  static void loadJson(String json) {
    _slides = [for (final entry in jsonDecode(json) as List) OnboardingSlideData.fromJson(entry as Map<String, dynamic>)];
  }

  static List<OnboardingSlideData> getSlides() => List.unmodifiable(_slides);
}
