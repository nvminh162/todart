import '../core/api_client.dart';
import 'task.dart';

// Bản nháp thuộc riêng form. Đóng sheet sẽ bỏ mọi thay đổi chưa lưu.
class TaskDraft {
  TaskDraft([this.original])
    : title = original?.title ?? '',
      description = original?.description ?? '',
      starred = original?.starred ?? false,
      status = original?.status ?? TaskStatus.todo,
      priority = original?.priority ?? Priority.medium;
  final Task? original;
  String title, description;
  bool starred;
  TaskStatus status;
  Priority priority;

  // Giống Partial<Task> trong TS. Bỏ khóa để giữ nguyên, gửi null để xóa.
  Json fields() {
    final old = original;
    final text = description.trim().isEmpty ? null : description.trim();
    return {
      if (title.trim() != old?.title) 'title': title.trim(),
      if (text != old?.description) 'description': text,
      if (status != old?.status) 'status': status.code,
      if (priority != old?.priority) 'priority': priority.name,
      if (starred != old?.starred) 'starred': starred,
    };
  }
}
