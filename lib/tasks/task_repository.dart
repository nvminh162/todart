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

  Future<Task> get(String id) async =>
      Task.fromJson((await api.request('/tasks/$id'))['data']);

  Future<Task> save(String? id, Json fields, {bool statusOnly = false}) async {
    final path = id == null
        ? '/tasks'
        : '/tasks/$id${statusOnly ? '/status' : ''}';
    final result = await api.request(
      path,
      method: id == null ? 'POST' : 'PATCH',
      body: fields,
    );
    return Task.fromJson(result['data']);
  }

  Future<void> delete(String id) async {
    await api.request('/tasks/$id', method: 'DELETE');
  }
}
