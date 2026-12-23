import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../providers/course_provider.dart';
import '../widgets/course_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';

/// The courses of the user, and the import of a new PDF.
class CoursesScreen extends StatelessWidget {
  const CoursesScreen({super.key});

  Future<void> _import(BuildContext context) async {
    final course = await context.read<CourseProvider>().importPdf();
    // The user may have left the page during the analysis.
    if (course == null ||
        !context.mounted ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    await Navigator.of(
      context,
    ).pushNamed(AppRoutes.course, arguments: course.id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CourseProvider>();
    final courses = provider.courses;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: QodeAppBar(title: const Text('Mes cours')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            'Importez un cours en PDF : l’IA le découpe en parties, puis vous '
            'vous entraînez sur celles de votre choix.',
            style: textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          if (provider.isImporting)
            _ImportProgress(onCancel: provider.cancel)
          else
            QodeButton(
              label: 'Importer un PDF',
              icon: Icons.upload_file_rounded,
              onPressed: () => _import(context),
            ),
          if (provider.error case final error?) ...[
            const SizedBox(height: 12),
            Text(
              error,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.error),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            'Le texte du cours est envoyé à l’IA pour préparer vos quiz.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          if (courses.isEmpty && !provider.isImporting)
            const EmptyState(
              message: 'Aucun cours pour le moment.',
              icon: Icons.menu_book_rounded,
            ),
          for (final course in courses)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CourseCard(
                course: course,
                onTap:
                    () => Navigator.of(
                      context,
                    ).pushNamed(AppRoutes.course, arguments: course.id),
              ),
            ),
        ],
      ),
    );
  }
}

class _ImportProgress extends StatelessWidget {
  const _ImportProgress({required this.onCancel});

  final VoidCallback onCancel;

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
      child: Column(
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            'L’IA analyse votre cours…',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          TextButton(onPressed: onCancel, child: const Text('Annuler')),
        ],
      ),
    );
  }
}
