import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../models/course.dart';
import '../providers/ai_quiz_provider.dart';
import '../providers/course_provider.dart';
import '../widgets/ai_quiz_options.dart';
import '../widgets/empty_state.dart';
import '../widgets/qode_app_bar.dart';
import '../widgets/qode_button.dart';

/// One course: choose one part, several, or all of them, then generate a quiz.
class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key, required this.courseId});

  final String courseId;

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  final Set<CoursePart> _selected = {};

  @override
  void initState() {
    super.initState();
    // Providers cannot notify during a build: start clean just after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AiQuizProvider>().reset();
      }
    });
  }

  void _select(Course course, Iterable<CoursePart> parts, bool selected) {
    setState(() {
      selected ? _selected.addAll(parts) : _selected.removeAll(parts);
    });
    // Always in the order of the course, not in the order of the taps.
    context.read<AiQuizProvider>().selectCourseParts(
      course,
      course.parts.where(_selected.contains).toList(),
    );
  }

  void _generate() {
    final ai = context.read<AiQuizProvider>();
    // On a double tap, the first tap already started the generation.
    if (!ai.canGenerate) {
      return;
    }
    // Do not wait here: the generating screen follows the progress.
    unawaited(ai.generate());
    Navigator.of(context).pushNamed(AppRoutes.aiGenerating);
  }

  Future<void> _delete(Course course) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            title: const Text('Supprimer ce cours ?'),
            content: Text(
              '« ${course.title} » sera supprimé du téléphone. Les quiz déjà '
              'générés restent dans « Vos quiz ».',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text(
                  'Supprimer',
                  style: TextStyle(color: AppColors.error),
                ),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    Navigator.of(context).pop();
    await context.read<CourseProvider>().remove(course.id);
  }

  @override
  Widget build(BuildContext context) {
    final ai = context.watch<AiQuizProvider>();
    final course = context.watch<CourseProvider>().findById(widget.courseId);
    if (course == null) {
      return Scaffold(
        appBar: QodeAppBar(),
        body: const EmptyState(
          message: 'Ce cours est introuvable.',
          icon: Icons.menu_book_rounded,
        ),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final missing =
        _selected.isEmpty
            ? 'Choisissez au moins une partie.'
            : ai.level == null
            ? 'Choisissez un niveau.'
            : null;

    return Scaffold(
      appBar: QodeAppBar(title: const Text('Cours')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              course.title,
              style: textTheme.headlineSmall?.copyWith(color: AppColors.navy),
            ),
            const SizedBox(height: 4),
            Text(course.subject, style: textTheme.bodySmall),
            const SizedBox(height: 24),
            Text('Que voulez-vous réviser ?', style: textTheme.titleMedium),
            const SizedBox(height: 12),
            if (course.parts.length > 1)
              _PartTile(
                title: 'Tout le cours',
                selected: _selected.length == course.parts.length,
                color: AppColors.softBlue,
                onChanged:
                    (selected) => _select(course, course.parts, selected),
              ),
            for (final (index, part) in course.parts.indexed)
              _PartTile(
                title: '${index + 1}. ${part.title}',
                subtitle: part.summary,
                selected: _selected.contains(part),
                onChanged: (selected) => _select(course, [part], selected),
              ),
            const SizedBox(height: 16),
            const AiQuizOptions(),
            const SizedBox(height: 24),
            QodeButton(
              label: 'Générer mon quiz',
              icon: Icons.auto_awesome_outlined,
              onPressed: ai.canGenerate ? _generate : null,
            ),
            if (missing != null) ...[
              const SizedBox(height: 8),
              Text(
                missing,
                textAlign: TextAlign.center,
                style: textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () => _delete(course),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Supprimer ce cours'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PartTile extends StatelessWidget {
  const _PartTile({
    required this.title,
    required this.selected,
    required this.onChanged,
    this.subtitle = '',
    this.color = AppColors.surface,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final ValueChanged<bool> onChanged;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: color,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: CheckboxListTile(
          value: selected,
          onChanged: (value) => onChanged(value ?? false),
          activeColor: AppColors.primary,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          title: Text(
            title,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle:
              subtitle.isEmpty
                  ? null
                  : Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
        ),
      ),
    );
  }
}
