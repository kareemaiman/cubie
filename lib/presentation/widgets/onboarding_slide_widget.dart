import 'package:flutter/material.dart';
import '../screens/onboarding_slide_data.dart';
import 'onboarding_visuals.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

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
          _buildCategoryBadge(context),
          const SizedBox(height: 14),
          _buildVisualHeroPreview(context),
          const SizedBox(height: 16),
          _buildTitleSection(context),
          const SizedBox(height: 14),
          _buildBulletPointsCard(context),
          if (slide.proTip != null) ...[
            const SizedBox(height: 12),
            _buildProTipContainer(context),
          ],
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  /// Category chip with accent border and glow effect
  Widget _buildCategoryBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: context.accent.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.accent.withOpacity(0.5), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(slide.icon, size: 16, color: context.accent),
          const SizedBox(width: 6),
          Text(
            tr(slide.category),
            style: TextStyle(
              color: context.accent,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: Translations.spacing(1.1),
            ),
          ),
        ],
      ),
    );
  }

  /// Animated illustration container
  Widget _buildVisualHeroPreview(BuildContext context) {
    return Container(
      height: 176,
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(child: ltr(OnboardingVisual(type: slide.visualType))),
    );
  }

  Widget _buildTitleSection(BuildContext context) {
    return Column(
      children: [
        Text(
          tr(slide.title),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.ink,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: Translations.spacing(0.3),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          tr(slide.subtitle),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: context.ink70,
            fontSize: 13,
            height: 1.35,
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPointsCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.ink.withOpacity(0.06)),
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
                    color: context.accent,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr(point),
                    style: TextStyle(
                      color: context.ink,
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

  Widget _buildProTipContainer(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.accent.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.accent.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_rounded, color: context.accent, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tr(slide.proTip!),
              style: TextStyle(
                color: context.accent,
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
