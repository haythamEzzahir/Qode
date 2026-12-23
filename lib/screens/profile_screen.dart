import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/history_provider.dart';
import '../widgets/action_tile.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/initials_avatar.dart';
import '../widgets/main_tabs_bar.dart';
import '../widgets/qode_bottom_bar.dart';

/// Account of the user: details, results so far and settings.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final history = context.watch<HistoryProvider>();

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const MainTabsBar(currentIndex: 3),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            24,
            20,
            QodeBottomBar.bottomSpace(context),
          ),
          children: [
            Text(
              'Profil',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontSize: 32,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            if (user == null)
              EmptyState(
                message: 'Connectez-vous pour voir votre profil.',
                icon: Icons.person_outline_rounded,
                actionLabel: 'Se connecter',
                onAction:
                    () => Navigator.of(context).pushNamed(AppRoutes.login),
              )
            else ...[
              _UserCard(name: user.name, email: user.email),
              const SizedBox(height: 12),
              _Results(history: history),
              const SizedBox(height: 24),
              Text(
                'Paramètres',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              ActionTile(
                icon: Icons.edit_rounded,
                title: 'Modifier le profil',
                subtitle: 'Nom et email',
                color: AppColors.surface,
                onTap:
                    () =>
                        Navigator.of(context).pushNamed(AppRoutes.editProfile),
              ),
              const SizedBox(height: 8),
              ActionTile(
                icon: Icons.history_rounded,
                title: 'Historique',
                subtitle: 'Vos quiz terminés et leurs corrections',
                color: AppColors.surface,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.history),
              ),
              const SizedBox(height: 8),
              ActionTile(
                icon: Icons.logout_rounded,
                title: 'Se déconnecter',
                color: AppColors.surface,
                foreground: AppColors.error,
                titleColor: AppColors.error,
                onTap: () => _logout(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await confirmDialog(
      context,
      title: 'Se déconnecter ?',
      message: 'Votre compte reste enregistré sur cet appareil.',
      confirmLabel: 'Se déconnecter',
    );
    if (!confirmed || !context.mounted) {
      return;
    }
    final navigator = Navigator.of(context);
    await context.read<AuthProvider>().logout();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }
}

class _UserCard extends StatelessWidget {
  const _UserCard({required this.name, required this.email});

  final String name;
  final String email;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppShadows.hairline),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          InitialsAvatar(name: name, size: 72, background: AppColors.softPink),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Number of finished quizzes, average and best score.
class _Results extends StatelessWidget {
  const _Results({required this.history});

  final HistoryProvider history;

  @override
  Widget build(BuildContext context) {
    String percent(double? value) => value == null ? '–' : '${value.round()} %';

    final results = [
      ('${history.count}', 'Quiz joués'),
      (percent(history.averagePercent), 'Moyenne'),
      (percent(history.bestPercent), 'Meilleur'),
    ];
    return Row(
      children: [
        for (final (index, (value, label)) in results.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppShadows.hairline),
              ),
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
