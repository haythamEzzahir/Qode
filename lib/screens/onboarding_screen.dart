import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.image,
  });

  final String title;
  final String body;
  final String image;
}

const List<_OnboardingPage> _pages = [
  _OnboardingPage(
    title: 'Bienvenue sur Qode !',
    body:
        'Rejoignez des quiz de programmation, gagnez des points et '
        'grimpez dans le classement.',
    image: 'assets/images/intro_1.png',
  ),
  _OnboardingPage(
    title: 'Le défi quiz ultime',
    body:
        'Testez vos connaissances en Dart, Python, Java, JavaScript et '
        'bien d’autres langages.',
    image: 'assets/images/intro_2.png',
  ),
  _OnboardingPage(
    title: 'Testez-vous avec Qode',
    body:
        'Créez vos quiz, partagez-les avec un code ou générez-en avec l’IA. '
        'Le score est une aide à la révision.',
    image: 'assets/images/intro_3.png',
  ),
];

/// Figma frames 2–4 (intro1, intro2, intro3) in one PageView. Shown on first
/// launch only; finishing or skipping stores the flag and replaces the route,
/// so Back cannot return here.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const double _panelRadius = 20;

  final PageController _controller = PageController();
  int _page = 0;
  bool _finishing = false;

  bool get _isLastPage => _page == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_finishing) {
      return;
    }
    setState(() => _finishing = true);
    await context.read<AuthProvider>().completeOnboarding();
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  void _next() {
    if (_isLastPage) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: AppMotion.duration(context, AppMotion.standard),
      curve: AppMotion.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_page];
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: Stack(
              // The drawing goes on behind the round corners of the panel.
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  bottom: -_panelRadius,
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (index) => setState(() => _page = index),
                    itemBuilder:
                        (context, index) => Image.asset(
                          _pages[index].image,
                          fit: BoxFit.fitWidth,
                          alignment: Alignment.bottomCenter,
                          excludeFromSemantics: true,
                        ),
                  ),
                ),
                Positioned(
                  top: padding.top + 4,
                  right: 16,
                  child: TextButton(
                    onPressed: _finishing ? null : _finish,
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.textPrimary,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      minimumSize: const Size(64, 38),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Passer'),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: double.infinity,
            // On small screens the text scrolls and the drawing stays visible.
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(_panelRadius),
              ),
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                40,
                24,
                math.max(16, padding.bottom),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 12),
                  // Same height on every page, so the panel does not move.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight:
                          MediaQuery.textScalerOf(context).scale(18) * 1.25 * 3,
                    ),
                    child: Text(
                      page.body,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 18,
                        height: 1.25,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const SizedBox(width: 16),
                      _PageDots(count: _pages.length, current: _page),
                      const Spacer(),
                      _NextButton(
                        progress: (_page + 1) / _pages.length,
                        tooltip: _isLastPage ? 'Commencer' : 'Suivant',
                        onPressed: _finishing ? null : _next,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++)
          _PageDot(active: i <= current, isCurrent: i == current),
      ],
    );
  }
}

/// Stretches the active dot with a transform, leaving layout untouched.
class _PageDot extends StatelessWidget {
  const _PageDot({required this.active, required this.isCurrent});

  final bool active;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.duration(context, AppMotion.standard);
    return SizedBox(
      width: 39,
      height: 9,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: isCurrent ? 3.6 : 1),
        duration: duration,
        curve: AppMotion.easeOut,
        builder:
            (_, stretch, dot) => Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.diagonal3Values(stretch, 1, 1),
              child: dot,
            ),
        child: AnimatedContainer(
          duration: duration,
          curve: AppMotion.easeOut,
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.track,
            borderRadius: BorderRadius.circular(50),
          ),
        ),
      ),
    );
  }
}

/// Round arrow button; the ring around it shows the progress.
class _NextButton extends StatelessWidget {
  const _NextButton({
    required this.progress,
    required this.tooltip,
    required this.onPressed,
  });

  final double progress;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 96,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.square(
            dimension: 90,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              duration: AppMotion.duration(context, AppMotion.standard),
              curve: AppMotion.easeOut,
              builder:
                  (_, value, _) => CircularProgressIndicator(
                    value: value,
                    strokeWidth: 7,
                    strokeCap: StrokeCap.round,
                    color: AppColors.primary,
                    backgroundColor: Colors.transparent,
                  ),
            ),
          ),
          IconButton.filled(
            tooltip: tooltip,
            onPressed: onPressed,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primaryDark,
              fixedSize: const Size.square(78),
            ),
            iconSize: 40,
            icon: const Icon(Icons.arrow_forward_rounded),
          ),
        ],
      ),
    );
  }
}
