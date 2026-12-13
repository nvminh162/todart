import 'package:material_ui/material_ui.dart';

import 'task.dart';

class TaskBoard extends StatelessWidget {
  const TaskBoard(this.tasks, this.card, this.move, this.add, {super.key});
  final List<Task> tasks;
  final Widget Function(Task) card;
  final void Function(Task, TaskStatus) move;
  final ValueChanged<TaskStatus> add;

  // Cột rộng vừa đủ để chừa một phần cột kế bên làm đích thả trên Galaxy.
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = (box.maxWidth * .8).clamp(215.0, 345.0);
      final colors = Theme.of(context).colorScheme;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              for (final status in TaskStatus.values)
                DragTarget<Task>(
                  onWillAcceptWithDetails: (details) =>
                      details.data.status != status,
                  onAcceptWithDetails: (details) => move(details.data, status),
                  builder: (context, candidates, rejected) {
                    final column = tasks
                        .where((t) => t.status == status)
                        .toList();
                    return Container(
                      width: width.toDouble(),
                      constraints: const BoxConstraints(minHeight: 290),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: candidates.isEmpty
                            ? colors.surfaceContainerLow
                            : colors.primaryContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  '${status.label} · ${column.length}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Thêm vào ${status.label}',
                                onPressed: () => add(status),
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                          for (final t in column)
                            LongPressDraggable<Task>(
                              key: ValueKey(t.id),
                              data: t,
                              maxSimultaneousDrags: 1,
                              feedback: Material(
                                elevation: 5,
                                color: colors.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                                child: SizedBox(
                                  width: 180,
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Text(
                                      t.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ),
                              childWhenDragging: const SizedBox(height: 90),
                              child: card(t),
                            ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      );
    },
  );
}
