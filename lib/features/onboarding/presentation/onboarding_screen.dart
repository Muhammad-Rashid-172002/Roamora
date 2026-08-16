import 'package:flutter/material.dart';
import 'package:roamora/features/auth/presentation/auth_gateway.dart';

import '../../../core/theme/app_colors.dart';
import 'widgets/onboarding_page_content.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  final List<_OnboardingData> _pages = const [
    _OnboardingData(
      icon: Icons.explore_rounded,
      title: 'Discover like a local',
      description:
          'Explore destinations through trusted locals, unique experiences, and places most travelers never find.',
      accentText: 'Beyond ordinary tourism',
    ),
    _OnboardingData(
      icon: Icons.auto_awesome_rounded,
      title: 'Travel smarter with AI',
      description:
          'Tell Roamora your destination, budget, dates, and interests. Your AI travel companion helps build the perfect trip.',
      accentText: 'Personalized for every journey',
    ),
    _OnboardingData(
      icon: Icons.public_rounded,
      title: 'Connect around the world',
      description:
          'Meet compatible travelers, trusted locals, and verified guides wherever your journey takes you.',
      accentText: 'People make places unforgettable',
    ),
  ];

  bool get _isLastPage {
    return _currentPage == _pages.length - 1;
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentPage = index;
    });
  }

  Future<void> _nextPage() async {
    if (_isLastPage) {
      _completeOnboarding();
      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  void _skipOnboarding() {
    _completeOnboarding();
  }

  void _completeOnboarding() {
    // Next:
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AuthGateway(),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _OnboardingTopBar(showSkip: !_isLastPage, onSkip: _skipOnboarding),

            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: _onPageChanged,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (context, index) {
                  final page = _pages[index];

                  return OnboardingPageContent(
                    icon: page.icon,
                    title: page.title,
                    description: page.description,
                    accentText: page.accentText,
                  );
                },
              ),
            ),

            _OnboardingBottomSection(
              currentPage: _currentPage,
              totalPages: _pages.length,
              isLastPage: _isLastPage,
              onNext: _nextPage,
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingTopBar extends StatelessWidget {
  const _OnboardingTopBar({required this.showSkip, required this.onSkip});

  final bool showSkip;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 8),
      child: Row(
        children: [
          const Text(
            'Roamora',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
            ),
          ),

          const Spacer(),

          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: showSkip ? 1 : 0,
            child: IgnorePointer(
              ignoring: !showSkip,
              child: TextButton(
                onPressed: onSkip,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
                child: const Text(
                  'Skip',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingBottomSection extends StatelessWidget {
  const _OnboardingBottomSection({
    required this.currentPage,
    required this.totalPages,
    required this.isLastPage,
    required this.onNext,
  });

  final int currentPage;
  final int totalPages;
  final bool isLastPage;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        children: [
          _PageIndicator(currentPage: currentPage, totalPages: totalPages),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 0,
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Text(
                  isLastPage ? 'Get Started' : 'Continue',
                  key: ValueKey(isLastPage),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Designed for safer, smarter and more local travel.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.currentPage, required this.totalPages});

  final int currentPage;
  final int totalPages;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalPages, (index) {
        final bool selected = currentPage == index;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          width: selected ? 26 : 8,
          height: 8,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.border,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

class _OnboardingData {
  const _OnboardingData({
    required this.icon,
    required this.title,
    required this.description,
    required this.accentText,
  });

  final IconData icon;
  final String title;
  final String description;
  final String accentText;
}
