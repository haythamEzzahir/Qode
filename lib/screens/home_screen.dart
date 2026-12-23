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

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: const MainTabsBar(currentIndex: 0),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            QodeBottomBar.bottomSpace(context),
          ),
          children: [
            _Greeting(name: name),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Quiz à la une',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed:
                      () => Navigator.of(context).pushNamed(AppRoutes.join),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    minimumSize: const Size(64, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: const Text('Code quiz'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (featured == null)
              const EmptyState(message: 'Aucun quiz disponible pour le moment.')
            else
              FeaturedQuizCard(
                quiz: featured,
                questionCount: catalog.questionCountOf(featured.id),
                onStart: () => startQuiz(context, featured),
              ),
            const SizedBox(height: 32),
            Text(
              'Technologies',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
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
                  (technology) => catalog.builtInQuizzesOf(technology).length,
              onSelected:
                  (technology) => Navigator.of(
                    context,
                  ).pushNamed(AppRoutes.technology, arguments: technology),
            ),
            const SizedBox(height: 24),
            Text(
              'Mes cours',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            for (final course in courses.take(3)) ...[
              CourseCard(
                course: course,
                onTap:
                    () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.course, arguments: course.id),
              ),
              const SizedBox(height: 10),
            ],
            ActionTile(
              icon: Icons.upload_file_rounded,
              title: courses.isEmpty ? 'Importer un cours' : 'Tous mes cours',
              subtitle:
                  courses.isEmpty
                      ? 'Un PDF devient un quiz par partie'
                      : 'Importer un autre PDF',
              foreground: AppColors.primary,
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.courses),
            ),
            const SizedBox(height: 28),
            Text(
              'Quiz personnalisé',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            ActionTile(
              icon: Icons.auto_awesome_rounded,
              title: 'Quiz IA',
              subtitle: 'Générer un quiz avec l’IA',
              foreground: AppColors.primary,
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.aiQuiz),
            ),
            const SizedBox(height: 10),
            ActionTile(
              icon: Icons.edit_rounded,
              title: 'Créer un quiz',
              subtitle: 'Ajouter vos propres questions',
              foreground: AppColors.navy,
              onTap: () => Navigator.of(context).pushNamed(AppRoutes.create),
            ),
          ],
        ),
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
                    size: 18,
                    color: AppColors.primary,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Bonjour',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                name.isEmpty ? 'Prêt à jouer ?' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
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
            size: 52,
            background: AppColors.softPink,
          ),
        ),
      ],
    );
  }
}
