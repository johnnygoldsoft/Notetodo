import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_feedback.dart';
import '../../domain/entities/todo.dart';
import '../providers/todos_providers.dart';
import '../todo_error_message.dart';
import '../widgets/todo_card.dart';
import 'todo_editor_screen.dart';

class TodosScreen extends ConsumerWidget {
  const TodosScreen({super.key});

  Future<void> _openEditor(BuildContext context, [Todo? todo]) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TodoEditorScreen(todo: todo),
      ),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    Todo todo,
  ) async {
    try {
      await ref.read(todosProvider.notifier).toggle(todo);
    } catch (error) {
      if (!context.mounted) return;
      showAppSnackBar(context, todoErrorMessage(error), isError: true);
    }
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Todo todo,
  ) async {
    final confirmed = await confirmDeletion(
      context,
      title: 'Supprimer la tâche ?',
      message: 'La tâche « ${todo.title} » sera définitivement supprimée.',
    );
    if (!confirmed || !context.mounted) return;

    try {
      await ref.read(todosProvider.notifier).delete(todo);
      if (!context.mounted) return;
      showAppSnackBar(context, 'Tâche supprimée.');
    } catch (error) {
      if (!context.mounted) return;
      showAppSnackBar(context, todoErrorMessage(error), isError: true);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(todosProvider);
    final theme = Theme.of(context);

    return todosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => _TodosErrorState(
        onRetry: () => ref.read(todosProvider.notifier).reload(),
      ),
      data: (todos) {
        if (todos.isEmpty) {
          return const _TodosEmptyState();
        }

        final activeCount = todos.where((todo) => !todo.completed).length;
        final completedCount = todos.length - activeCount;

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '$activeCount en cours · $completedCount terminée${completedCount > 1 ? 's' : ''}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(todosProvider.notifier).reload(),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: todos.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final todo = todos[index];
                    return TodoCard(
                      todo: todo,
                      onTap: () => _openEditor(context, todo),
                      onToggle: () => _toggle(context, ref, todo),
                      onDelete: () => _delete(context, ref, todo),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TodosEmptyState extends StatelessWidget {
  const _TodosEmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.task_alt,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Aucune tâche pour le moment.',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Appuyez sur le bouton + pour ajouter votre première tâche.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodosErrorState extends StatelessWidget {
  const _TodosErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56),
            const SizedBox(height: 12),
            const Text(
              'Impossible de charger les tâches.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }
}
