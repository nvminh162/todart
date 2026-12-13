import '../core/api_client.dart';

enum TaskStatus {
  todo('todo', 'Chưa làm'),
  inProgress('in_progress', 'Đang làm'),
  done('done', 'Hoàn thành');

  const TaskStatus(this.code, this.label);
  final String code, label;
}

enum Priority {
  high('Cao'),
  medium('Vừa'),
  low('Thấp');

  const Priority(this.label);
  final String label;
}

// Record so sánh theo giá trị, tiện phát hiện checklist đã thay đổi.
typedef TaskStep = ({String title, bool done});

class Task {
  final String id, userId, title;
  final String? description, categoryId;
  final DateTime createdAt, updatedAt;
  final DateTime? dueDate, completedAt;
  final TaskStatus status;
  final Priority priority;
  final bool starred;
  final List<TaskStep> steps;

  // Giữ thời gian theo giờ máy khi hiển thị, chuyển về UTC lúc gửi.
  Task.fromJson(Json json)
    : id = json['id'],
      userId = json['userId'],
      title = json['title'],
      description = json['description'],
      categoryId = json['categoryId'],
      status = TaskStatus.values.firstWhere((s) => s.code == json['status']),
      priority = Priority.values.byName(json['priority']),
      starred = json['starred'] ?? false,
      steps = List.unmodifiable([
        for (final step in (json['steps'] as List? ?? []))
          (title: step['title'] as String, done: step['done'] as bool),
      ]),
      createdAt = DateTime.parse(json['createdAt']).toLocal(),
      updatedAt = DateTime.parse(json['updatedAt']).toLocal(),
      dueDate = _date(json['dueDate']),
      completedAt = _date(json['completedAt']);

  static DateTime? _date(String? value) =>
      value == null ? null : DateTime.parse(value).toLocal();
}
