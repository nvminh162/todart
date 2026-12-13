import 'package:todo_app/stats/summary_screen.dart';
import 'package:todo_app/tasks/task_filters.dart';
import 'package:todo_app/tasks/task_dates.dart';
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

  test('Hạn lúc 00:15 giữ ngày khi đi qua UTC, việc xong không quá hạn', () {
    final now = DateTime(2026, 2, 1, 1);
    final due = DateTime(2026, 2, 1, 0, 15);
    final draft = TaskDraft()..dueDate = due;
    final task = Task.fromJson({
      ...row('1'),
      'dueDate': draft.fields()['dueDate'],
      'status': 'done',
    });
    expect(task.dueDate, due);
    expect(dueLabel(task.dueDate!, now), 'Hôm nay · 00:15');
    expect(overdue(task, now), isFalse);
    expect((TaskDraft(task)..dueDate = null).fields(), {'dueDate': null});
  });
  test('Nhân bản và xóa checklist không sửa bản gốc', () {
    final task = Task.fromJson({
      ...row('1'),
      'status': 'done',
      'title': 'A' * 160,
      'categoryId': 'work',
      'starred': true,
      'steps': [
        {'title': 'B', 'done': true},
      ],
    });
    final draft = TaskDraft(task);
    expect(draft.fields(), isEmpty);
    final copy = draft.copy();
    expect(copy.title.length, 160);
    expect(copy.original, isNull);
    expect(copy.status, TaskStatus.todo);
    expect(copy.steps.single.done, isFalse);
    expect(copy.fields()['categoryId'], 'work');
    expect(copy.starred, isTrue);
    draft.steps.clear();
    expect(draft.fields(), {'steps': []});
    expect(task.steps.single.done, isTrue);
  });

  test('Lọc kết hợp, không đổi mảng nguồn và xếp hạn trống cuối', () {
    final tasks = [
      Task.fromJson(row('1')),
      Task.fromJson({
        ...row('2'),
        'dueDate': '2026-01-05T00:00:00Z',
        'categoryId': 'a',
        'steps': [
          {'title': 'Mua GIẤY', 'done': false},
        ],
      }),
    ];
    final filter = TaskFilters()..order = Order.due;
    expect(filter.apply(tasks).first.id, '2');
    expect(tasks.first.id, '1');
    filter
      ..query = 'giấy'
      ..category = 'a'
      ..priority = Priority.medium;
    expect(filter.apply(tasks).single.id, '2');
    filter.category = '';
    expect(filter.apply(tasks), isEmpty);
  });
  test('Lịch qua tháng, tính cả việc đã xong và điền đúng ngày tạo', () {
    final now = DateTime(2026, 1, 30, 15);
    final tasks = [
      for (final i in [0, 6, 7])
        Task.fromJson({
          ...row('$i'),
          'dueDate': calendarDay(now, i).toUtc().toIso8601String(),
          'status': 'done',
        }),
      Task.fromJson(row('4')),
    ];
    expect(groupTasks(tasks, Group.week, now).length, 2);
    expect(groupTasks(tasks, Group.today, now).single.id, '0');
    expect(groupTasks(tasks, Group.done, now).length, 3);
    expect(
      newDraft(Group.week, now, day: calendarDay(now, 2)).dueDate,
      DateTime(2026, 2, 1, 23, 59),
    );
  });

  test('Tiến độ rỗng và hoàn thành qua nửa đêm', () {
    expect(completionRatio(0, 0), 0);
    final now = DateTime(2026, 1, 2);
    final tasks = [
      for (final minute in [-1, 1])
        Task.fromJson({
          ...row('$minute'),
          'status': 'done',
          'completedAt': now
              .add(Duration(minutes: minute))
              .toUtc()
              .toIso8601String(),
        }),
      Task.fromJson({...row('3'), 'status': 'done'}),
    ];
    final week = completionWeek(tasks, now);
    expect(week.length, 7);
    expect(week[now], 1);
    expect(week[calendarDay(now, -1)], 1);
  });
}
