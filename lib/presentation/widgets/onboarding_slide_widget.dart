import 'package:flutter/material.dart';
import '../screens/onboarding_slide_data.dart';
import 'onboarding_visuals.dart';
import '../../core/theme/app_theme.dart';

/// Reusable Presentation Card for a single Onboarding Tutorial Slide.
class OnboardingSlideWidget extends StatelessWidget {
  /// The slide model data to render.
  final OnboardingSlideData slide;

  /// Index of the current slide.
  final int index;

  /// Total number of slides.
  final int totalSlides;

  const OnboardingSlideWidget({
    Key? key,
    required this.slide,
    required this.index,
    required this.totalSlides,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildCategoryBadge(),
          const SizedBox(height: 14),
          _buildVisualHeroPreview(),
          const SizedBox(height: 16),
          _buildTitleSection(),
          const SizedBox(height: 14),
          _buildBulletPointsCard(),
          if (slide.proTip != null) ...[
            const SizedBox(height: 12),
            _buildProTipContainer(),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// Category chip with accent border and glow effect
  Widget _buildCategoryBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: slide.accentColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: slide.accentColor.withOpacity(0.5), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(slide.icon, size: 16, color: slide.accentColor),
          const SizedBox(width: 6),
          Text(
            slide.category,
            style: TextStyle(
              color: slide.accentColor,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  /// Animated illustration container
  Widget _buildVisualHeroPreview() {
    return Container(
      height: 176,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(child: OnboardingVisual(type: slide.visualType)),
    );
  }

  Widget _buildTitleSection() {
    return Column(
      children: [
        Text(
          slide.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          slide.subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPointsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: slide.bulletPoints.map((point) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    color: slide.accentColor,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    point,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.35,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProTipContainer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.accent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_rounded, color: AppTheme.accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              slide.proTip!,
              style: const TextStyle(
                color: AppTheme.accent,
                fontSize: 12,
                fontStyle: FontStyle.italic,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
