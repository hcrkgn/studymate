import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/study_note.dart';

/// Reusable row card for a group study note/task.
class NoteTile extends StatelessWidget {
  final StudyNote note;
  final bool canToggle;
  final bool canDelete;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const NoteTile({
    super.key,
    required this.note,
    required this.canToggle,
    required this.canDelete,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: Checkbox(
          value: note.isCompleted,
          onChanged: canToggle ? (_) => onToggle() : null,
          activeColor: AppTheme.successColor,
        ),
        title: Text(
          note.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: note.isCompleted ? TextDecoration.lineThrough : null,
            color: note.isCompleted ? AppTheme.textSecondary : AppTheme.textPrimary,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (note.content.isNotEmpty) ...[
              const SizedBox(height: 3),
              Text(
                note.content,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
            ],
            const SizedBox(height: 4),
            Text(
              'Added by ${note.authorName}',
              style: TextStyle(
                fontSize: 11.5,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
        trailing: canDelete
            ? IconButton(
                tooltip: 'Delete note',
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppTheme.errorColor,
                  size: 20,
                ),
              )
            : null,
      ),
    );
  }
}
