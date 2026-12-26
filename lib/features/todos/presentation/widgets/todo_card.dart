import 'package:flutter/material.dart';

import '../../../../core/theme/card_palette.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/todo.dart';

class TodoCard extends StatelessWidget {
  const TodoCard({
    super.key,
    required this.todo,
    required this.onTap,
    required this.onToggle,
    required this.onDelete,
  });

  final Todo todo;
  final VoidCallback onTap;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = cardColorsFor(
      todo.id ?? todo.title,
      Theme.of(context).brightness,
    );
    final textTheme = Theme.of(context).textTheme;
    final mutedForeground = colors.foreground.withValues(alpha: 0.75);
    final reminder = todo.reminder;

    return Material(
      color: colors.background,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 6, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: todo.completed,
                onChanged: (_) => onToggle(),
                activeColor: const Color(0xFF2F5D7C),
                checkColor: Colors.white,
                side: BorderSide(
                  color: colors.foreground.withValues(alpha: 0.6),
                ),
                semanticLabel: todo.completed
                    ? 'Marquer la tâche comme à faire'
                    : 'Marquer la tâche comme terminée',
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todo.title,
                        style: textTheme.titleMedium?.copyWith(
                          color: todo.completed
                              ? mutedForeground
                              : colors.foreground,
                          fontWeight: FontWeight.w600,
                          decoration: todo.completed
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (todo.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          todo.description,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: mutedForeground,
                            decoration: todo.completed
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ],
                      if (reminder != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 1),
                              child: Icon(
                                Icons.alarm,
                                size: 16,
                                color: mutedForeground,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Rappel : ${formatDateTime(reminder)}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: mutedForeground,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Supprimer la tâche',
                icon: Icon(
                  Icons.delete_outline,
                  color: colors.foreground.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
