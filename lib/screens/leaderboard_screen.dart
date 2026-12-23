import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../data/demo_leaderboard.dart';
import '../models/leaderboard_entry.dart';
import '../widgets/empty_state.dart';
import '../widgets/leaderboard_row.dart';
import '../widgets/main_tabs_bar.dart';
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
        extendBody: true,
        bottomNavigationBar: const MainTabsBar(currentIndex: 2),
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Text(
                  'Classement',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _PeriodTabs(
                  onChanged: (period) => setState(() => _period = period),
                ),
              ),
              Expanded(
                child:
                    entries.isEmpty
                        ? const EmptyState(
                          message: 'Aucun classement disponible.',
                          icon: Icons.leaderboard_outlined,
                        )
                        : CustomScrollView(
                          slivers: [
                            SliverToBoxAdapter(
                              child: _PodiumSection(entries: entries),
                            ),
                            SliverFillRemaining(
                              hasScrollBody: false,
                              child: _RankingSheet(entries: entries),
                            ),
                          ],
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// iOS-style segmented control: muted track and elevated white selection.
class _PeriodTabs extends StatelessWidget {
  const _PeriodTabs({required this.onChanged});

  final ValueChanged<LeaderboardPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.pill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TabBar(
        labelColor: AppColors.textPrimary,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(9),
          boxShadow: AppShadows.card,
        ),
        splashBorderRadius: BorderRadius.circular(9),
        tabs: [
          for (final period in _periods) Tab(height: 38, text: period.label),
        ],
        onTap: (index) => onChanged(_periods[index]),
      ),
    );
  }

  static const _periods = [LeaderboardPeriod.weekly, LeaderboardPeriod.allTime];
}

class _PodiumSection extends StatelessWidget {
  const _PodiumSection({required this.entries});

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top 3', style: Theme.of(context).textTheme.titleLarge),
          Podium(topThree: entries.take(3).toList(growable: false)),
        ],
      ),
    );
  }
}

class _RankingSheet extends StatelessWidget {
  const _RankingSheet({required this.entries});

  final List<LeaderboardEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        QodeBottomBar.bottomSpace(context),
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppShadows.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Classement complet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          for (final (index, entry) in entries.indexed) ...[
            LeaderboardRow(rank: index + 1, entry: entry),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
