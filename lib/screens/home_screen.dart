import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../core/start_quiz.dart';
import '../data/technologies.dart';
import '../providers/auth_provider.dart';
import '../providers/course_provider.dart';
import '../providers/quiz_catalog_provider.dart';
import '../widgets/action_tile.dart';
import '../widgets/course_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/featured_quiz_card.dart';
import '../widgets/initials_avatar.dart';
import '../widgets/main_tabs_bar.dart';
import '../widgets/qode_bottom_bar.dart';
import '../widgets/technology_grid.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final catalog = context.watch<QuizCatalogProvider>();
    final courses = context.watch<CourseProvider>().courses;
    final featured = catalog.featuredQuiz;
    final name = auth.currentUser?.name.trim() ?? '';
    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const MainTabsBar(currentIndex: 0),
      body: Column(
        children: [
          // Keeps the page white behind the status bar while scrolling.
          Container(height: topInset, color: AppColors.surface),
          Expanded(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Stack(
                    children: [
                      // White area that ends behind the featured quiz.
                      const Positioned.fill(
                        bottom: 180,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(32),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Greeting(name: name),
                            const SizedBox(height: 28),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Quiz à la une',
                                    style: Theme.of(
                                      context,
                                    ).textTheme.headlineSmall?.copyWith(
                                      color: Colors.black,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.icon(
                                  onPressed:
                                      () => Navigator.of(
                                        context,
                                      ).pushNamed(AppRoutes.join),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    minimumSize: const Size(64, 40),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                    ),
                                    shape: const StadiumBorder(),
                                    textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  icon: const Icon(Icons.add_circle, size: 22),
                                  label: const Text('Code quiz'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            if (featured == null)
                              const EmptyState(
                                message:
                                    'Aucun quiz disponible pour le moment.',
                                icon: Icons.quiz_outlined,
                              )
                            else
                              _CardStack(
                                child: FeaturedQuizCard(
                                  quiz: featured,
                                  questionCount: catalog.questionCountOf(
                                    featured.id,
                                  ),
                                  onStart: () => startQuiz(context, featured),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      QodeBottomBar.bottomSpace(context),
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Technologies',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(color: AppColors.navy, fontSize: 32),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Choisissez un langage et testez votre niveau',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 16),
                        TechnologyGrid(
                          technologies: technologies,
                          quizCountOf:
                              (technology) =>
                                  catalog.builtInQuizzesOf(technology).length,
                          onSelected:
                              (technology) => Navigator.of(context).pushNamed(
                                AppRoutes.technology,
                                arguments: technology,
                              ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Mes cours',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: AppColors.navy),
                        ),
                        const SizedBox(height: 12),
                        for (final course in courses.take(3)) ...[
                          CourseCard(
                            course: course,
                            color: AppColors.surfaceMuted,
                            onTap:
                                () => Navigator.of(context).pushNamed(
                                  AppRoutes.course,
                                  arguments: course.id,
                                ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        ActionTile(
                          icon: Icons.upload_file_rounded,
                          title:
                              courses.isEmpty
                                  ? 'Importer un cours'
                                  : 'Tous mes cours',
                          subtitle:
                              courses.isEmpty
                                  ? 'Un PDF devient un quiz par partie'
                                  : 'Importer un autre PDF',
                          color: AppColors.softBlue,
                          onTap:
                              () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.courses),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'Quiz personnalisé',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(color: AppColors.navy),
                        ),
                        const SizedBox(height: 12),
                        ActionTile(
                          icon: Icons.auto_awesome_rounded,
                          title: 'Quiz IA',
                          subtitle: 'Générer un quiz avec l’IA',
                          color: AppColors.softBlue,
                          onTap:
                              () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.aiQuiz),
                        ),
                        const SizedBox(height: 12),
                        ActionTile(
                          icon: Icons.edit_rounded,
                          title: 'Créer un quiz',
                          subtitle: 'Ajouter vos propres questions',
                          color: AppColors.softPink,
                          onTap:
                              () => Navigator.of(
                                context,
                              ).pushNamed(AppRoutes.create),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Bonjour" line and the avatar, which opens the profile.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.wb_sunny_outlined,
                    size: 20,
                    color: AppColors.button,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Bonjour',
                    style: TextStyle(
                      color: AppColors.button,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                name.isEmpty ? 'Prêt à jouer ?' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          tooltip: 'Mon profil',
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.profile),
          icon: InitialsAvatar(
            name: name,
            size: 56,
            background: const Color(0xFFF2B1AF),
          ),
        ),
      ],
    );
  }
}

/// Red and blue cards that stick out behind the featured quiz.
class _CardStack extends StatelessWidget {
  const _CardStack({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget layer(Color color, double top) => Positioned(
      top: top,
      left: 0,
      right: 0,
      height: 80,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );

    return Stack(
      children: [
        layer(AppColors.accent, 0),
        layer(AppColors.primary, 24),
        Padding(padding: const EdgeInsets.only(top: 48), child: child),
      ],
    );
  }
}
