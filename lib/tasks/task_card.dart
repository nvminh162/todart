import 'package:material_ui/material_ui.dart';

import 'task.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.busy,
    required this.edit,
    required this.change,
  });
  final Task task;
  final bool busy;
  final VoidCallback edit;
  final void Function(TaskStatus?) change;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final done = task.status == TaskStatus.done;
    final accent = switch (task.priority) {
      Priority.high => colors.error,
      Priority.medium => colors.primary,
      Priority.low => colors.onSurfaceVariant,
    };
    return AbsorbPointer(
      absorbing: busy,
      child: Card.outlined(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(bottom: 10),
        child: InkWell(
          onTap: edit,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  tooltip: done ? 'Mở lại' : 'Hoàn thành công việc',
                  onPressed: () =>
                      change(done ? TaskStatus.todo : TaskStatus.done),
                  icon: Icon(
                    done ? Icons.check_circle : Icons.radio_button_unchecked,
                    color: done ? colors.primary : colors.outline,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      Text(
                        task.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          decoration: done ? TextDecoration.lineThrough : null,
                          color: done ? colors.onSurfaceVariant : null,
                        ),
                      ),
                      if (task.description != null)
                        Text(
                          task.description!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                      Wrap(
                        spacing: 10,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          PopupMenuButton<TaskStatus>(
                            tooltip: 'Đổi trạng thái',
                            initialValue: task.status,
                            onSelected: change,
                            itemBuilder: (_) => [
                              for (final s in TaskStatus.values)
                                PopupMenuItem(value: s, child: Text(s.label)),
                            ],
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                '${task.status.label} ▾',
                                style: TextStyle(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            '● ${task.priority.label}',
                            style: TextStyle(color: accent, fontSize: 13),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: task.starred ? 'Bỏ đánh dấu' : 'Đánh dấu',
                  onPressed: () => change(null),
                  icon: Icon(
                    task.starred ? Icons.star : Icons.star_border,
                    color: task.starred
                        ? Colors.amber.shade700
                        : colors.outline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
