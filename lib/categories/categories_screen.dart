import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api_client.dart';
import '../core/confirm.dart';
import '../tasks/task_controller.dart';
import 'category.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});
  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesState();
}

class _CategoriesState extends ConsumerState<CategoriesScreen> {
  bool busy = false;
  Future<void> edit([String? id]) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final controller = ref.read(categoriesProvider.notifier);
      final category = id == null ? null : await controller.get(id);
      if (!mounted) return;
      final count = await showDialog<int>(
        context: context,
        barrierDismissible: false,
        builder: (_) => _CategoryForm(category, controller),
      );
      if (mounted && count != null) {
        // Không lặp lại DELETE khi mạng lỗi lúc tải danh sách sau đó.
        ref.invalidate(tasksProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã xóa danh mục và giữ lại $count công việc.'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;
      if (error is ApiError && error.status == 404) {
        ref.invalidate(categoriesProvider);
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(messageOf(error))));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh mục'),
        actions: [
          IconButton(
            tooltip: 'Tải lại',
            onPressed: () => ref.invalidate(categoriesProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: categories.when(
          skipLoadingOnRefresh: false,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: TextButton(
              onPressed: () => ref.invalidate(categoriesProvider),
              child: Text('${messageOf(e)} Thử lại'),
            ),
          ),
          data: (items) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final item in items)
                ListTile(
                  title: CategoryLabel(item),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => edit(item.id),
                ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: busy ? null : () => edit(),
                icon: const Icon(Icons.add),
                label: const Text('Thêm danh mục'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryForm extends StatefulWidget {
  const _CategoryForm(this.category, this.controller);
  final TaskCategory? category;
  final CategoryController controller;
  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  static const colors = [
    '#7063eb',
    '#e56d51',
    '#19a38b',
    '#3386e5',
    '#d75696',
    '#eea71d',
    '#8a94a8',
  ];
  late String name = widget.category?.name ?? '';
  late String color = widget.category?.color ?? colors.first;
  String? error;
  bool busy = false;

  Future<void> save({bool delete = false}) async {
    if (busy) return;
    if (delete) {
      if (!await confirmDelete(
            context,
            'Xóa danh mục?',
            'Chỉ xóa danh mục. Các công việc vẫn còn và chuyển sang Không có danh mục.',
          ) ||
          !mounted) {
        return;
      }
    } else if (name.trim().isEmpty || name.trim().length > 60) {
      setState(() => error = 'Tên cần từ 1 đến 60 ký tự.');
      return;
    }
    setState(() => busy = true);
    try {
      int? count;
      if (delete) {
        count = await widget.controller.delete(widget.category!.id);
      } else {
        await widget.controller.save(widget.category, name.trim(), color);
      }
      if (mounted) Navigator.pop(context, count);
    } catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = messageOf(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: AlertDialog(
      title: Text(widget.category == null ? 'Thêm danh mục' : 'Sửa danh mục'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: name,
            enabled: !busy,
            decoration: const InputDecoration(labelText: 'Tên danh mục'),
            onChanged: (v) => name = v,
          ),
          const SizedBox(height: 12),
          Wrap(
            children: [
              for (final hex in {...colors, color.toLowerCase()})
                IconButton(
                  tooltip: hex,
                  onPressed: busy ? null : () => setState(() => color = hex),
                  icon: CircleAvatar(
                    backgroundColor: hexColor(hex),
                    radius: 15,
                    child: color.toLowerCase() == hex
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                ),
            ],
          ),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
      actions: [
        if (widget.category != null)
          IconButton(
            tooltip: 'Xóa danh mục',
            onPressed: busy ? null : () => save(delete: true),
            icon: Icon(
              Icons.delete_outline,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: busy ? null : () => save(),
          child: const Text('Lưu'),
        ),
      ],
    ),
  );
}
