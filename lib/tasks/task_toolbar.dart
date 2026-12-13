import 'package:material_ui/material_ui.dart';

import '../categories/category.dart';
import 'task.dart';
import 'task_dates.dart';
import 'task_filters.dart';

class TaskToolbar extends StatelessWidget {
  const TaskToolbar(
    this.filters,
    this.categories,
    this.update,
    this.reset, {
    super.key,
  });
  final TaskFilters filters;
  final List<TaskCategory> categories;
  final VoidCallback update, reset;

  // Dùng mã all vì PopupMenu coi null là hủy chọn.
  Widget menu<T>(T value, Map<T, String> options, ValueChanged<T> select) {
    return PopupMenuButton<T>(
      onSelected: (v) {
        select(v);
        update();
      },
      itemBuilder: (context) => [
        for (final entry in options.entries)
          CheckedPopupMenuItem(
            value: entry.key,
            checked: value == entry.key,
            child: Text(entry.value),
          ),
      ],
      child: Chip(
        label: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 165),
          child: Text(
            options[value] ?? 'Tất cả',
            overflow: TextOverflow.ellipsis,
          ),
        ),
        avatar: const Icon(Icons.expand_more, size: 18),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 8,
      children: [
        IconButton(
          tooltip: 'Xóa bộ lọc',
          onPressed: reset,
          icon: const Icon(Icons.filter_alt_off_outlined),
        ),
        menu(
          filters.status?.code ?? 'all',
          {
            'all': 'Trạng thái',
            for (final s in TaskStatus.values) s.code: s.label,
          },
          (v) => filters.status = TaskStatus.values
              .where((s) => s.code == v)
              .firstOrNull,
        ),
        menu(
          filters.priority?.name ?? 'all',
          {'all': 'Ưu tiên', for (final p in Priority.values) p.name: p.label},
          (v) => filters.priority = Priority.values
              .where((p) => p.name == v)
              .firstOrNull,
        ),
        menu(filters.category ?? 'all', {
          'all': 'Danh mục',
          '': 'Không có danh mục',
          for (final c in categories) c.id: c.name,
        }, (v) => filters.category = v == 'all' ? null : v),
        menu(filters.order, {
          for (final o in Order.values) o: o.label,
        }, (v) => filters.order = v),
      ],
    ),
  );
}

class WeekStrip extends StatelessWidget {
  const WeekStrip(this.group, this.now, this.selected, this.pick, {super.key});
  final List<Task> group;
  final DateTime now;
  final DateTime? selected;
  final ValueChanged<DateTime?> pick;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.only(top: 12),
    child: Row(
      spacing: 8,
      children: [
        for (final date in List.generate(7, (i) => calendarDay(now, i)))
          ChoiceChip(
            showCheckmark: false,
            selected: selected == date,
            onSelected: (on) => pick(on ? date : null),
            label: Text(
              '${date.weekday == 7 ? 'CN' : 'T${date.weekday + 1}'} · ${date.day}/${date.month}\n${group.where((t) => calendarDay(t.dueDate!) == date).length} việc',
              textAlign: TextAlign.center,
            ),
          ),
      ],
    ),
  );
}
