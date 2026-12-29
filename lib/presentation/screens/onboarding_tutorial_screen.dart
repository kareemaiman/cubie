import 'package:flutter/material.dart';
import '../../core/utils/logger.dart';
import '../widgets/onboarding_slide_widget.dart';
import 'onboarding_slide_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/i18n/translations.dart';

/// Full Interactive Onboarding Tutorial Screen.
/// Guides new users through scanning, face orientation, manual sticker editing, and the 3D move player.
class OnboardingTutorialScreen extends StatefulWidget {
  /// Optional callback invoked when the user finishes or skips the tutorial.
  final VoidCallback? onComplete;

  const OnboardingTutorialScreen({
    Key? key,
    this.onComplete,
  }) : super(key: key);

  @override
  State<OnboardingTutorialScreen> createState() => _OnboardingTutorialScreenState();
}

class _OnboardingTutorialScreenState extends State<OnboardingTutorialScreen> {
  final PageController _pageController = PageController();
  final List<OnboardingSlideData> _slides = OnboardingSlideRepository.getSlides();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finishTutorial() {
    AppLogger.info('User completed or skipped onboarding tutorial', tag: 'OnboardingTutorialScreen');
    if (widget.onComplete != null) {
      widget.onComplete!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _nextPage() {
    if (_currentPage < _slides.length - 1) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishTutorial();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.animateToPage(
        _currentPage - 1,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == _slides.length - 1;
    final currentSlide = _slides[_currentPage];

    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        elevation: 0,
        leading: _currentPage > 0
            ? IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: context.ink70),
                onPressed: _previousPage,
                tooltip: tr("Previous Step"),
              )
            : (Navigator.of(context).canPop()
                ? IconButton(
                    icon: Icon(Icons.close_rounded, color: context.ink70),
                    onPressed: _finishTutorial,
                    tooltip: tr("Close"),
                  )
                : null),
        title: Text(
          tr('Guide {n} of {total}', {'n': _currentPage + 1, 'total': _slides.length}),
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: context.ink70),
        ),
        actions: [
          TextButton(
            onPressed: _finishTutorial,
            child: Text(
              tr("SKIP"),
              style: TextStyle(
                color: context.accent,
                fontWeight: FontWeight.bold,
                letterSpacing: Translations.spacing(0.8),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  return OnboardingSlideWidget(
                    slide: _slides[index],
                    index: index,
                    totalSlides: _slides.length,
                  );
                },
              ),
            ),
            _buildBottomNavigationPanel(isLastPage, currentSlide),
          ],
        ),
      ),
    );
  }

  /// Bottom sticky navigation panel containing animated dot indicators and Action Buttons
  Widget _buildBottomNavigationPanel(bool isLastPage, OnboardingSlideData currentSlide) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: context.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_slides.length, (index) => _buildPageDot(index)),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (_currentPage > 0) ...[
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: context.ink70,
                    side: BorderSide(color: context.ink24),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _previousPage,
                  child: Text(tr("Back")),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isLastPage ? context.accent : context.accent,
                    foregroundColor: context.onAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 4,
                  ),
                  onPressed: _nextPage,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        isLastPage ? tr("START SOLVING") : tr("NEXT STEP"),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: Translations.spacing(0.5),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        isLastPage ? Icons.arrow_forward_rounded : Icons.chevron_right_rounded,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Animated dot indicator showing current slide position
  Widget _buildPageDot(int index) {
    final isActive = _currentPage == index;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      height: 7,
      width: isActive ? 24 : 7,
      decoration: BoxDecoration(
        color: isActive ? context.accent : context.ink24,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
