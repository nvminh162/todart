import '../stats/summary_screen.dart';
import 'task_board.dart';

import 'dart:async';

import 'task_toolbar.dart';
import 'task_dates.dart';
import 'task_filters.dart';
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
  final search = TextEditingController();
  final scroll = ScrollController();
  late final AppLifecycleListener lifecycle;
  late final Timer clock;
  TaskFilters filters = TaskFilters();
  Group group = Group.all;
  String? folder;
  DateTime? day;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onResume: _tick);
    clock = Timer.periodic(const Duration(minutes: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      if (day?.isBefore(calendarDay(DateTime.now())) ?? false) {
        day = null;
      }
    });
  }

  @override
  void dispose() {
    lifecycle.dispose();
    clock.cancel();
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void _top() {
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void _select(Group next, [String? category]) {
    search.clear();
    setState(() {
      group = next;
      folder = category;
      filters = TaskFilters();
      day = null;
    });
    _top();
  }

  List<Task> _visible(List<Task> items) => filters.apply(
    items.where(
      (t) =>
          day == null || (t.dueDate != null && calendarDay(t.dueDate!) == day),
    ),
  );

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

  Future<void> _edit([Task? task, TaskStatus? preset]) =>
      _act(task?.id ?? 'new', () async {
        final controller = ref.read(tasksProvider.notifier);
        final draft = task == null
            ? newDraft(group, DateTime.now(), category: folder, day: day)
            : TaskDraft(await controller.repository.get(task.id));
        if (preset != null) draft.status = preset;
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
          if (task?.id != result.id &&
              _visible(
                groupTasks([result], group, DateTime.now(), category: folder),
              ).isEmpty) {
            _select(Group.all);
          }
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
  Widget _drawer(List<Task> tasks) {
    final now = DateTime.now();
    const icons = [
      Icons.inbox_outlined,
      Icons.today_outlined,
      Icons.calendar_month,
      Icons.star_outline,
      Icons.schedule,
      Icons.check_circle_outline,
    ];
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(14),
          children: [
            const Padding(padding: EdgeInsets.all(16), child: Brand()),
            for (final g in Group.values)
              ListTile(
                selected: folder == null && group == g,
                selectedTileColor: Theme.of(context)
                    .colorScheme
                    .primaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                leading: Icon(icons[g.index]),
                title: Text(g.label),
                trailing: Text('${groupTasks(tasks, g, now).length}'),
                onTap: () {
                  Navigator.pop(context);
                  _select(g);
                },
              ),
            ListTile(
              leading: const Icon(Icons.bar_chart_rounded),
              title: const Text('Thống kê'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SummaryScreen()),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: const Text('Quản lý danh mục'),
              onTap: () {
                Navigator.pop(context);
                _categories();
              },
            ),
            for (final c in categories)
              ListTile(
                selected: folder == c.id,
                title: CategoryLabel(c),
                trailing: Text(
                  '${tasks.where((t) => t.categoryId == c.id).length}',
                ),
                onTap: () {
                  Navigator.pop(context);
                  _select(Group.all, c.id);
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(widget.user.name),
              subtitle: Text(widget.user.email),
              onTap: () {
                Navigator.pop(context);
                _profile();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(preferencesProvider.select((s) => s.board));
    final tasks = ref.watch(tasksProvider);
    final groups = ref.watch(categoriesProvider);
    if (groups.hasValue && !groups.isLoading) {
      final ids = groups.requireValue.map((c) => c.id).toSet();
      if (!ids.contains(folder)) folder = null;
      if (filters.category != '' && !ids.contains(filters.category)) {
        filters.category = null;
      }
    }
    return Scaffold(
      drawer: _drawer(tasks.value ?? []),
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: search,
          textInputAction: TextInputAction.search,
          onChanged: (v) {
            setState(() => filters.query = v);
            _top();
          },
          decoration: InputDecoration(
            isDense: true,
            prefixIcon: const Icon(Icons.search),
            hintText: 'Tìm công việc...',
            suffixIcon: search.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Xóa tìm kiếm',
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      search.clear();
                      setState(() => filters.query = '');
                    },
                  ),
          ),
        ),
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

  Widget _content(List<Task> all) {
    final now = DateTime.now();
    final tasks = groupTasks(all, group, now, category: folder);
    final name =
        categories.where((c) => c.id == folder).firstOrNull?.name ??
        group.label;
    final visible = _visible(tasks);
    final board = ref.read(preferencesProvider).board;
    final done = tasks.where((t) => t.status == TaskStatus.done).length;
    final ratio = tasks.isEmpty ? 0.0 : done / tasks.length;
    // Như FlatList, chỉ dựng những thẻ cần hiển thị. Header cuộn cùng danh sách.
    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        controller: scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 90),
        itemCount: board ? 3 : visible.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Landscape(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(MaterialLocalizations.of(context).formatFullDate(now)),
                  const SizedBox(height: 8),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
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
                  const SizedBox(height: 66),
                ],
              ),
            );
          }
          if (index == 1) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (group == Group.week)
                  WeekStrip(
                    tasks,
                    now,
                    day,
                    (date) => setState(() => day = date),
                  ),
                if (ref.read(categoriesProvider).hasError)
                  TextButton(
                    onPressed: () => ref.invalidate(categoriesProvider),
                    child: const Text('Tải lại danh mục'),
                  ),
                const SizedBox(height: 12),
                TaskToolbar(
                  filters,
                  categories,
                  () => setState(() {}),
                  () => _select(group, folder),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Công việc (${visible.length})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: board ? 'Danh sách' : 'Bảng',
                        icon: Icon(
                          board
                              ? Icons.view_list_outlined
                              : Icons.view_kanban_outlined,
                        ),
                        onPressed: () => ref
                            .read(preferencesProvider.notifier)
                            .change(board: !board),
                      ),
                    ],
                  ),
                ),
                if (visible.isEmpty && !board)
                  Center(
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        Icon(
                          Icons.task_alt,
                          size: 44,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          tasks.isEmpty
                              ? 'Danh sách đang trống'
                              : 'Không tìm thấy công việc',
                        ),
                        if (tasks.isNotEmpty)
                          TextButton(
                            onPressed: () => _select(group, folder),
                            child: const Text('Xóa bộ lọc'),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          }
          if (board) {
            return TaskBoard(
              visible,
              _card,
              _change,
              (status) => _edit(null, status),
            );
          }
          return _card(visible[index - 2]);
        },
      ),
    );
  }
}
