import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import 'qode_bottom_bar.dart';

/// Bottom bar of the four main pages, with their navigation.
class MainTabsBar extends StatelessWidget {
  const MainTabsBar({super.key, required this.currentIndex});

  static const List<String> _routes = [
    AppRoutes.home,
    AppRoutes.yourQuizzes,
    AppRoutes.leaderboard,
    AppRoutes.profile,
  ];

  final int currentIndex;

  @override
  Widget build(BuildContext context) {
    final navigator = Navigator.of(context);
    return QodeBottomBar(
      currentIndex: currentIndex,
      onTabSelected: (index) {
        if (index == currentIndex) {
          return;
        }
        // Home stays below the other pages, so "back" always returns to it.
        if (index == 0) {
          navigator.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
        } else if (currentIndex == 0) {
          navigator.pushNamed(_routes[index]);
        } else {
          navigator.pushReplacementNamed(_routes[index]);
        }
      },
      onCreatePressed:
          () => showCreateQuizSheet(
            context,
            onCreateQuiz: () => navigator.pushNamed(AppRoutes.create),
            onAiQuiz: () => navigator.pushNamed(AppRoutes.aiQuiz),
            onCourseQuiz: () => navigator.pushNamed(AppRoutes.courses),
          ),
    );
  }
}
