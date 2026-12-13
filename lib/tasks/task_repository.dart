import '../core/api_client.dart';
import 'task.dart';

class TaskRepository {
  const TaskRepository(this.api);
  final ApiClient api;

  // Backend đánh số từ 1. Map giữ thứ tự và tránh lặp khi dữ liệu đổi giữa hai trang.
  Future<List<Task>> all() async {
    final tasks = <String, Task>{};
    for (var page = 1; ; page++) {
      final response = await api.request('/tasks?page=$page&limit=100');
      for (final row in response['data'] as List) {
        final task = Task.fromJson(row);
        tasks[task.id] = task;
      }
      if (page >= (response['meta']['totalPages'] as int)) {
        return tasks.values.toList();
      }
    }
  }
}
