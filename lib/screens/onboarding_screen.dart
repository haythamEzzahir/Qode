import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';

class _OnboardingPage {
  const _OnboardingPage({
    required this.title,
    required this.body,
    required this.icon,
    required this.bandColor,
  });

  final String title;
  final String body;
  final IconData icon;
  final Color bandColor;
}

const List<_OnboardingPage> _pages = [
  _OnboardingPage(
    title: 'Bienvenue sur Qode !',
    body:
        'Rejoignez des quiz de programmation, gagnez des points et '
        'grimpez dans le classement.',
    icon: Icons.waving_hand_outlined,
    bandColor: Color(0xFFF3C6C6),
  ),
  _OnboardingPage(
    title: 'Le défi quiz ultime',
    body:
        'Testez vos connaissances en Dart, Python, Java, JavaScript et '
        'bien d’autres langages.',
    icon: Icons.psychology_alt_outlined,
    bandColor: Color(0xFFC9CCF6),
  ),
  _OnboardingPage(
    title: 'Testez-vous avec Qode',
    body:
        'Créez vos quiz, partagez-les avec un code ou générez-en avec l’IA. '
        'Le score est une aide à la révision.',
    icon: Icons.edit_note_outlined,
    bandColor: Color(0xFFF3C6C6),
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
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = _pages[_page];
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: SafeArea(
        // The bottom panel paints behind the system bar and pads itself.
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _controller,
                    itemCount: _pages.length,
                    onPageChanged: (index) => setState(() => _page = index),
                    itemBuilder:
                        (context, index) => _Illustration(page: _pages[index]),
                  ),
                  Positioned(
                    top: 12,
                    right: 16,
                    child: TextButton(
                      onPressed: _finishing ? null : _finish,
                      style: TextButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.textPrimary,
                        shape: const StadiumBorder(),
                      ),
                      child: const Text('Passer'),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(28, 32, 28, 24 + bottomInset),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    page.body,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      _PageDots(count: _pages.length, current: _page),
                      const Spacer(),
                      if (_isLastPage)
                        FilledButton(
                          onPressed: _finishing ? null : _finish,
                          child: const Text('Commencer'),
                        )
                      else
                        _NextButton(
                          progress: (_page + 1) / _pages.length,
                          onPressed: _next,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.page});

  final _OnboardingPage page;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        OverflowBox(
          maxWidth: double.infinity,
          child: Transform.rotate(
            angle: -0.35,
            child: Container(
              height: 90,
              width: 900,
              color: page.bandColor.withValues(alpha: 0.8),
            ),
          ),
        ),
        Container(
          width: 170,
          height: 170,
          decoration: BoxDecoration(
            color: AppColors.surface,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.15),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Icon(page.icon, size: 84, color: AppColors.primary),
        ),
      ],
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
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 6),
            width: i == current ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == current ? AppColors.primary : AppColors.border,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.progress, required this.onPressed});

  final double progress;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 3,
              color: AppColors.primary,
              backgroundColor: AppColors.border,
            ),
          ),
          IconButton.filled(
            tooltip: 'Suivant',
            onPressed: onPressed,
            iconSize: 26,
            icon: const Icon(Icons.arrow_forward),
          ),
        ],
      ),
    );
  }
}
