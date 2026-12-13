import 'package:flutter_test/flutter_test.dart';
import 'package:todo_app/core/api_client.dart';
import 'package:todo_app/tasks/task.dart';
import 'package:todo_app/tasks/task_repository.dart';

import 'fakes.dart';

Json row(String id) => {
  'id': id,
  'userId': 'alice',
  'title': 'Việc $id',
  'status': 'in_progress',
  'priority': 'medium',
  'createdAt': '2026-01-01T00:00:00Z',
  'updatedAt': '2026-01-01T00:00:00Z',
};

void main() {
  test('Hai trang trùng ID chỉ hiện một thẻ, đọc được hạn null', () async {
    final server = FakeApi((r) {
      final page = int.parse(r.uri.queryParameters['page']!);
      return (
        200,
        <String, dynamic>{
          'data': [row('1'), if (page == 2) row('2')],
          'meta': {'totalPages': 2},
        },
      );
    });
    final api = server.create();
    addTearDown(api.close);
    final tasks = await TaskRepository(api).all();
    expect(tasks.map((t) => t.id), ['1', '2']);
    expect(tasks.first.status, TaskStatus.inProgress);
    expect(tasks.first.dueDate, isNull);
    expect(server.requests.length, 2);
  });
}
