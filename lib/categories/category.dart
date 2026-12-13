import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../core/api_client.dart';

class TaskCategory {
  final String id, name, color;
  TaskCategory.fromJson(Json json)
    : id = json['id'],
      name = json['name'],
      color = json['color'];
  Color get tint => hexColor(color);
}

Color hexColor(String hex) =>
    Color(int.parse('ff${hex.substring(1)}', radix: 16));

class CategoryLabel extends StatelessWidget {
  const CategoryLabel(this.item, {super.key});
  final TaskCategory item;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, size: 11, color: item.tint),
      const SizedBox(width: 8),
      Flexible(child: Text(item.name, overflow: TextOverflow.ellipsis)),
    ],
  );
}

final categoriesProvider =
    AsyncNotifierProvider.autoDispose<CategoryController, List<TaskCategory>>(
      CategoryController.new,
      retry: (_, _) => null,
    );

class CategoryController extends AsyncNotifier<List<TaskCategory>> {
  late ApiClient api;
  @override
  Future<List<TaskCategory>> build() async {
    if (ref.watch(authProvider.select((s) => s.value?.credentials.token)) ==
        null) {
      return [];
    }
    api = ref.read(authProvider.notifier).api;
    final response = await api.request('/categories');
    return [for (final c in response['data']) TaskCategory.fromJson(c)];
  }

  Future<TaskCategory> get(String id) async =>
      TaskCategory.fromJson((await api.request('/categories/$id'))['data']);

  Future<void> save(TaskCategory? old, String name, String color) async {
    final fields = <String, dynamic>{
      if (name != old?.name) 'name': name,
      if (color != old?.color) 'color': color,
    };
    if (fields.isEmpty) return;
    await api.request(
      old == null ? '/categories' : '/categories/${old.id}',
      method: old == null ? 'POST' : 'PATCH',
      body: fields,
    );
    if (ref.mounted) ref.invalidateSelf();
  }

  // Backend gỡ liên kết trong cùng giao dịch. Chỉ tải lại sau khi DELETE thành công.
  Future<int> delete(String id) async {
    final result = await api.request('/categories/$id', method: 'DELETE');
    if (ref.mounted) ref.invalidateSelf();
    return result['data']['detached'] as int;
  }
}
