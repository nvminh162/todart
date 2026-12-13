import 'task.dart';

// Dùng mốc lịch địa phương, tránh lấy ngày bằng cách cắt chuỗi UTC.
DateTime calendarDay(DateTime date, [int offset = 0]) =>
    DateTime(date.year, date.month, date.day + offset);
DateTime endOfDay(DateTime day) =>
    DateTime(day.year, day.month, day.day, 23, 59);
bool overdue(Task t, DateTime now) =>
    t.status != TaskStatus.done && (t.dueDate?.isBefore(now) ?? false);
String dueLabel(DateTime due, DateTime now) {
  String pair(int n) => n.toString().padLeft(2, '0');
  final date = calendarDay(due);
  final label = date == calendarDay(now)
      ? 'Hôm nay'
      : date == calendarDay(now, 1)
      ? 'Ngày mai'
      : '${pair(due.day)}/${pair(due.month)}/${due.year}';
  return '$label · ${pair(due.hour)}:${pair(due.minute)}';
}
