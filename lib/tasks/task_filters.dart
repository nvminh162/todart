import 'task.dart';
import 'task_dates.dart';
import 'task_draft.dart';

enum Group {
  all('Tất cả công việc'),
  today('Hôm nay'),
  week('7 ngày tới'),
  starred('Đã đánh dấu'),
  overdueTasks('Quá hạn'),
  done('Đã hoàn thành');

  const Group(this.label);
  final String label;
}

enum Order {
  newest('Mới nhất'),
  due('Hạn gần nhất'),
  priority('Ưu tiên cao'),
  title('Tên A–Z');

  const Order(this.label);
  final String label;
}

// Giống selector React, lọc trên toàn bộ dữ liệu đã tải mà không lưu thêm bản sao trong state.
class TaskFilters {
  String query = '';
  String? category;
  Priority? priority;
  TaskStatus? status;
  Order order = Order.newest;

  List<Task> apply(Iterable<Task> tasks) {
    final key = query.trim().toLowerCase();
    bool match(String text) => text.toLowerCase().contains(key);
    final list = tasks
        .where(
          (t) =>
              (category == null || category == (t.categoryId ?? '')) &&
              (status == null || t.status == status) &&
              (priority == null || t.priority == priority) &&
              (key.isEmpty ||
                  match(t.title) ||
                  match(t.description ?? '') ||
                  t.steps.any((s) => match(s.title))),
        )
        .toList();
    list.sort((a, b) {
      final first = switch (order) {
        Order.newest => 0,
        Order.priority => a.priority.index.compareTo(b.priority.index),
        Order.title => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        Order.due =>
          a.dueDate == null
              ? (b.dueDate == null ? 0 : 1)
              : b.dueDate == null
              ? -1
              : a.dueDate!.compareTo(b.dueDate!),
      };
      return first != 0 ? first : b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }
}

List<Task> groupTasks(
  List<Task> all,
  Group group,
  DateTime now, {
  String? category,
}) => all.where((t) {
  if (category != null) return t.categoryId == category;
  final date = t.dueDate;
  return switch (group) {
    Group.all => true,
    Group.today => date != null && calendarDay(date) == calendarDay(now),
    Group.week =>
      date != null &&
          !date.isBefore(calendarDay(now)) &&
          date.isBefore(calendarDay(now, 7)),
    Group.starred => t.starred,
    Group.overdueTasks => overdue(t, now),
    Group.done => t.status == TaskStatus.done,
  };
}).toList();

TaskDraft newDraft(
  Group group,
  DateTime now, {
  String? category,
  DateTime? day,
}) => TaskDraft()
  ..categoryId = category
  ..starred = group == Group.starred
  ..dueDate = switch (group) {
    Group.today => endOfDay(now),
    Group.week => endOfDay(day ?? calendarDay(now, 1)),
    _ => null,
  };
