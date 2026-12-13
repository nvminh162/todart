import '../core/api_client.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import 'task.dart';
import 'task_repository.dart';

final tasksProvider =
    AsyncNotifierProvider.autoDispose<TaskController, List<Task>>(
      TaskController.new,
      retry: (_, _) => null,
    );

// Tương tự cache của TanStack Query. Đổi phiên làm mất hiệu lực lần tải trước.
class TaskController extends AsyncNotifier<List<Task>> {
  late TaskRepository repository;
  int _revision = 0;

  @override
  Future<List<Task>> build() async {
    final token = ref.watch(
      authProvider.select((s) => s.value?.credentials.token),
    );
    _revision++;
    if (token == null) return [];
    repository = TaskRepository(ref.read(authProvider.notifier).api);
    return repository.all();
  }

  // Không xóa danh sách hiện tại nếu kéo làm mới bị lỗi.
  Future<void> refresh() async {
    final revision = ++_revision;
    final result = await repository.all();
    if (ref.mounted && revision == _revision) state = AsyncData(result);
  }

  // Chỉ công bố kết quả server xác nhận. Đọc state sau await để không ghi đè
  // thay đổi vừa hoàn tất của một thẻ khác, kể cả khi hai request về ngược thứ tự.
  Future<Task> save(String? id, Json fields, {bool statusOnly = false}) async {
    final source = repository;
    final saved = await source.save(id, fields, statusOnly: statusOnly);
    if (ref.mounted && identical(source, repository)) {
      _revision++;
      final tasks = [...?state.value];
      final index = tasks.indexWhere((t) => t.id == saved.id);
      if (index < 0) {
        tasks.insert(0, saved);
      } else {
        tasks[index] = saved;
      }
      state = AsyncData(tasks);
    }
    return saved;
  }

  Future<void> delete(String id) async {
    final source = repository;
    await source.delete(id);
    if (ref.mounted && identical(source, repository)) {
      _revision++;
      state = AsyncData(state.requireValue.where((t) => t.id != id).toList());
    }
  }
}
