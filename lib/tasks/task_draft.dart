import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter/foundation.dart';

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
  // Mỗi dòng có identity riêng để TextFormField vẫn giữ đúng chữ sau khi xóa dòng trước.
  late final steps = [
    for (final s in original?.steps ?? <TaskStep>[]) StepDraft(s.title, s.done),
  ];
  late DateTime? dueDate = original?.dueDate;
  late String? categoryId = original?.categoryId;
  final Task? original;

  TaskDraft copy() {
    const suffix = ' (bản sao)';
    var name = original!.title;
    while (name.length + suffix.length > 160) {
      name = name.characters.skipLast(1).toString();
    }
    final result = TaskDraft(original);
    return TaskDraft()
      ..title = name + suffix
      ..description = result.description
      ..priority = result.priority
      ..starred = result.starred
      ..categoryId = result.categoryId
      ..dueDate = result.dueDate
      ..steps.addAll([for (final s in result.steps) StepDraft(s.title, false)]);
  }

  String title, description;
  bool starred;
  TaskStatus status;
  Priority priority;

  // Giống Partial<Task> trong TS. Bỏ khóa để giữ nguyên, gửi null để xóa.
  Json fields() {
    final old = original;
    final text = description.trim().isEmpty ? null : description.trim();
    final checklist = [
      for (final s in steps) (title: s.title.trim(), done: s.done),
    ];
    return {
      if (!listEquals(checklist, old?.steps ?? []))
        'steps': [
          for (final s in checklist) {'title': s.title, 'done': s.done},
        ],
      if (dueDate != old?.dueDate)
        'dueDate': dueDate?.toUtc().toIso8601String(),
      if (categoryId != old?.categoryId) 'categoryId': categoryId,
      if (title.trim() != old?.title) 'title': title.trim(),
      if (text != old?.description) 'description': text,
      if (status != old?.status) 'status': status.code,
      if (priority != old?.priority) 'priority': priority.name,
      if (starred != old?.starred) 'starred': starred,
    };
  }
}

// Sao chép cả từng dòng để hủy sửa không làm thay đổi dữ liệu trong Riverpod.
class StepDraft {
  StepDraft(this.title, this.done);
  String title;
  bool done;
}
