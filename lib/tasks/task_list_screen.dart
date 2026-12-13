import '../categories/category.dart';
import '../categories/categories_screen.dart';
import 'task_editor.dart';
import 'task_draft.dart';
import 'task_card.dart';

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
  final busy = <String>{};
  Future<void> _act(String id, Future<void> Function() action) async {
    if (!busy.add(id)) return;
    setState(() {});
    try {
      await action();
    } catch (error) {
      _notify(messageOf(error));
      if (mounted && error is ApiError && error.status == 404) await _refresh();
    } finally {
      if (mounted) setState(() => busy.remove(id));
    }
  }

  Future<void> _edit([Task? task]) => _act(task?.id ?? 'new', () async {
    final controller = ref.read(tasksProvider.notifier);
    final draft = TaskDraft(
      task == null ? null : await controller.repository.get(task.id),
    );
    if (!mounted) return;
    final result = await showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: false,
      isDismissible: false,
      builder: (_) => TaskEditor(
        draft,
        controller,
        ref.read(categoriesProvider).value ?? [],
      ),
    );
    if (!mounted) return;
    if (result is ApiError) throw result;
    if (result is String) _notify(result);
    if (result is Task) {
      _notify('Đã lưu công việc');
    }
  });

  Future<void> _change(Task task, TaskStatus? status) =>
      _act(task.id, () async {
        if (status == task.status) return;
        await ref
            .read(tasksProvider.notifier)
            .save(
              task.id,
              status == null
                  ? {'starred': !task.starred}
                  : {'status': status.code},
              statusOnly: status != null,
            );
      });
  Widget _card(Task task) => TaskCard(
    key: ValueKey(task.id),
    task: task,
    category: categories.where((c) => c.id == task.categoryId).firstOrNull,
    busy: busy.contains(task.id),
    edit: () => _edit(task),
    change: (s) => _change(task, s),
  );

  void _notify(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _refresh() async {
    try {
      await Future.wait([
        ref.read(tasksProvider.notifier).refresh(),
        ref.refresh(categoriesProvider.future),
      ]);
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

  List<TaskCategory> get categories => ref.read(categoriesProvider).value ?? [];
  void _categories() => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const CategoriesScreen()),
  );
  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Brand(),
        actions: [
          IconButton(
            tooltip: 'Danh mục',
            onPressed: _categories,
            icon: const Icon(Icons.folder_outlined),
          ),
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
      floatingActionButton: tasks.hasValue
          ? FloatingActionButton(
              tooltip: 'Thêm công việc',
              onPressed: () => _edit(),
              child: const Icon(Icons.add),
            )
          : null,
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
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ref.read(categoriesProvider).hasError)
                  TextButton(
                    onPressed: () => ref.invalidate(categoriesProvider),
                    child: const Text('Tải lại danh mục'),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    tasks.isEmpty
                        ? 'Danh sách đang trống'
                        : 'Công việc (${tasks.length})',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            );
          }
          final task = tasks[index - 2];
          return _card(task);
        },
      ),
    );
  }
}
