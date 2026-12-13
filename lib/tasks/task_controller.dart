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
}
