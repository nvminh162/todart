import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/session.dart';
import '../core/api_client.dart';
import '../core/brand.dart';
import '../core/preferences.dart';
import '../profile/profile_screen.dart';
import 'task.dart';
import 'task_controller.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen(this.user, {super.key});
  final Profile user;
  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  void _notify(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _refresh() async {
    try {
      await ref.read(tasksProvider.notifier).refresh();
    } catch (error) {
      _notify(messageOf(error));
    }
  }

  Future<void> _profile() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ProfileScreen(widget.user)),
    );
    if (saved == true) _notify('Đã lưu hồ sơ');
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Brand(),
        actions: [
          const ThemeButton(),
          IconButton(
            tooltip: 'Hồ sơ của bạn',
            onPressed: _profile,
            icon: CircleAvatar(
              radius: 16,
              child: Text(widget.user.name.characters.first.toUpperCase()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: tasks.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(messageOf(error)),
                TextButton(
                  onPressed: () => ref.invalidate(tasksProvider),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
          data: _content,
        ),
      ),
    );
  }

  Widget _content(List<Task> tasks) {
    final now = DateTime.now();
    final done = tasks.where((t) => t.status == TaskStatus.done).length;
    final ratio = tasks.isEmpty ? 0.0 : done / tasks.length;
    // Như FlatList, chỉ dựng những thẻ cần hiển thị. Header cuộn cùng danh sách.
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
        itemCount: tasks.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Landscape(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(MaterialLocalizations.of(context).formatFullDate(now)),
                  const SizedBox(height: 8),
                  const Text(
                    'Tất cả công việc',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  FractionallySizedBox(
                    widthFactor: .53,
                    child: LinearProgressIndicator(
                      value: ratio,
                      borderRadius: BorderRadius.circular(8),
                      minHeight: 7,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(ratio * 100).round()}%  ·  $done/${tasks.length} hoàn thành',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 18),
                ],
              ),
            );
          }
          if (index == 1) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                tasks.isEmpty
                    ? 'Danh sách đang trống'
                    : 'Công việc (${tasks.length})',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            );
          }
          final task = tasks[index - 2];
          return TaskCard(key: ValueKey(task.id), task: task);
        },
      ),
    );
  }
}

class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task});
  final Task task;
  @override
  Widget build(BuildContext context) => Card.outlined(
    margin: const EdgeInsets.only(bottom: 10),
    child: ListTile(
      title: Text(task.title),
      subtitle: Text('${task.status.label} · ${task.priority.label}'),
    ),
  );
}
