import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../data/demo_leaderboard.dart';
import '../models/leaderboard_entry.dart';
import '../widgets/empty_state.dart';
import '../widgets/leaderboard_row.dart';
import '../widgets/podium.dart';
import '../widgets/qode_bottom_bar.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  LeaderboardPeriod _period = LeaderboardPeriod.weekly;

  List<LeaderboardEntry> get _entries =>
      _period == LeaderboardPeriod.weekly
          ? weeklyLeaderboard
          : allTimeLeaderboard;

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const Text('Classement')),
        bottomNavigationBar: QodeBottomBar(
          currentIndex: 2,
          onTabSelected: (index) => _onTabSelected(context, index),
          onCreatePressed: () => _openCreateSheet(context),
        ),
        body: Column(
          children: [
            TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              tabs: [
                Tab(text: LeaderboardPeriod.weekly.label),
                Tab(text: LeaderboardPeriod.allTime.label),
              ],
              onTap: (index) {
                setState(() {
                  _period =
                      index == 0
                          ? LeaderboardPeriod.weekly
                          : LeaderboardPeriod.allTime;
                });
              },
            ),
            Expanded(
              child:
                  entries.isEmpty
                      ? const EmptyState(
                        message: 'Aucun classement disponible.',
                        icon: Icons.leaderboard_outlined,
                      )
                      : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                        itemCount: entries.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return _LeaderboardHeader(entries: entries);
                          }
                          final entry = entries[index - 1];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: LeaderboardRow(rank: index, entry: entry),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  void _onTabSelected(BuildContext context, int index) {
    if (index == 0) {
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    } else if (index == 1) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.yourQuizzes);
    }
  }

  Future<void> _openCreateSheet(BuildContext context) {
    return showCreateQuizSheet(
      context,
      onCreateQuiz: () {
        if (context.mounted) {
          Navigator.of(context).pushNamed(AppRoutes.create);
        }
      },
      onAiQuiz: () {
        if (context.mounted) {
          Navigator.of(context).pushNamed(AppRoutes.aiLanguage);
        }
      },
    );
  }
}

class _LeaderboardHeader extends StatelessWidget {
  const _LeaderboardHeader({required this.entries});

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Top 3', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
        Podium(topThree: entries.take(3).toList(growable: false)),
        const SizedBox(height: 20),
        Text('Classement complet', style: theme.textTheme.titleMedium),
        const SizedBox(height: 10),
      ],
    );
  }
}
