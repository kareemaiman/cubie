import 'package:flutter/material.dart';
import '../screens/onboarding_slide_data.dart';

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

  /// Visual graphic / interactive illustration container
  Widget _buildVisualHeroPreview() {
    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
        boxShadow: [
          BoxShadow(
            color: slide.accentColor.withOpacity(0.08),
            blurRadius: 16,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: _buildVisualContent(),
      ),
    );
  }

  /// Dynamic visual content depending on the slide's visualType
  Widget _buildVisualContent() {
    switch (slide.visualType) {
      case 'cube_intro':
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildMiniFaceletGrid([
              Colors.white, Colors.red, Colors.green,
              Colors.orange, Colors.amber, Colors.blue,
              Colors.green, Colors.white, Colors.red,
            ]),
            const SizedBox(width: 24),
            const Icon(Icons.auto_awesome, color: Colors.amber, size: 36),
            const SizedBox(width: 24),
            _buildMiniFaceletGrid(List.filled(9, Colors.amber)),
          ],
        );

      case 'camera_grid':
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.cyanAccent, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.filter_center_focus_rounded, size: 70, color: Colors.cyanAccent),
            ),
            Positioned(
              top: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "ALIGNED",
                  style: TextStyle(color: Colors.cyanAccent, fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        );

      case 'orientation_compass':
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text("TOP: WHITE", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildSmallCenterTag("LEFT: ORANGE", Colors.deepOrangeAccent),
                const SizedBox(width: 12),
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Center(
                    child: Text("FRONT", style: TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 12),
                _buildSmallCenterTag("RIGHT: RED", Colors.redAccent),
              ],
            ),
          ],
        );

      case 'manual_edit':
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildMiniFaceletGrid([
              Colors.red, Colors.red, Colors.red,
              Colors.red, Colors.red, Colors.amber, // one yellow error
              Colors.red, Colors.red, Colors.red,
            ]),
            const SizedBox(width: 16),
            const Icon(Icons.arrow_forward_rounded, color: Colors.purpleAccent, size: 24),
            const SizedBox(width: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.purple.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.purpleAccent),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app_rounded, color: Colors.purpleAccent, size: 28),
                  SizedBox(height: 4),
                  Text("Tap to Fix", style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        );

      case 'solution_player':
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildMoveBadge("R"),
            const SizedBox(width: 8),
            _buildMoveBadge("U'"),
            const SizedBox(width: 8),
            _buildMoveBadge("F2"),
            const SizedBox(width: 8),
            _buildMoveBadge("L"),
            const SizedBox(width: 14),
            const Icon(Icons.play_circle_fill_rounded, color: Colors.lightGreenAccent, size: 36),
          ],
        );

      case 'ready_cta':
      default:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.stars_rounded, color: slide.accentColor, size: 52),
            const SizedBox(height: 6),
            const Text(
              "LET'S SOLVE!",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 16,
                letterSpacing: 1.2,
              ),
            ),
          ],
        );
    }
  }

  Widget _buildSmallCenterTag(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildMoveBadge(String move) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.lightGreen.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.lightGreenAccent, width: 1.5),
      ),
      child: Center(
        child: Text(
          move,
          style: const TextStyle(
            color: Colors.lightGreenAccent,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildMiniFaceletGrid(List<Color> colors) {
    return Container(
      width: 72,
      height: 72,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white24),
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 9,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemBuilder: (_, i) => Container(
          decoration: BoxDecoration(
            color: colors[i % colors.length],
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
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
        color: const Color(0xFF1E1E2C),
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
        color: Colors.amber.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_rounded, color: Colors.amber, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              slide.proTip!,
              style: const TextStyle(
                color: Colors.amberAccent,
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
