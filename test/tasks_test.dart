import 'package:todo_app/tasks/task_draft.dart';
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

  test('PATCH chỉ gửi thay đổi, xóa mô tả bằng null', () {
    final draft = TaskDraft(
      Task.fromJson({...row('1'), 'description': 'abc', 'starred': true}),
    );
    expect(draft.fields(), isEmpty);
    draft.description = ' ';
    expect(draft.fields(), {'description': null});
  });
  test('Ghi dữ liệu đúng đường dẫn và phương thức', () async {
    final server = FakeApi((r) => (200, <String, dynamic>{'data': row('1')}));
    final api = server.create();
    addTearDown(api.close);
    final repo = TaskRepository(api);
    await repo.save(null, {'title': 'A'});
    await repo.get('1');
    await repo.save('1', {'starred': true});
    await repo.save('1', {'status': 'done'}, statusOnly: true);
    await repo.delete('1');
    expect(server.requests.map((r) => '${r.method} ${r.path}'), [
      'POST /tasks',
      'GET /tasks/1',
      'PATCH /tasks/1',
      'PATCH /tasks/1/status',
      'DELETE /tasks/1',
    ]);
  });
}
