import '../categories/category.dart';
import 'task_dates.dart';

import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';
import '../core/confirm.dart';
import 'task.dart';
import 'task_controller.dart';
import 'task_draft.dart';

class TaskEditor extends StatefulWidget {
  const TaskEditor(this.initial, this.controller, this.categories, {super.key});
  final List<TaskCategory> categories;
  final TaskDraft initial;
  final TaskController controller;
  @override
  State<TaskEditor> createState() => _TaskEditorState();
}

class _TaskEditorState extends State<TaskEditor> {
  late TaskDraft draft = widget.initial;
  final form = GlobalKey<FormState>();
  bool busy = false;
  String? error;

  Future<void> pickDate() async {
    final initial = draft.dueDate ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (!mounted || date == null) return;
    final old = draft.dueDate;
    setState(
      () => draft.dueDate = old == null
          ? endOfDay(date)
          : DateTime(date.year, date.month, date.day, old.hour, old.minute),
    );
  }

  Future<void> pickTime() async {
    final date = draft.dueDate!;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(date),
    );
    if (mounted && time != null) {
      setState(
        () => draft.dueDate = DateTime(
          date.year,
          date.month,
          date.day,
          time.hour,
          time.minute,
        ),
      );
    }
  }

  Future<void> submit({bool delete = false}) async {
    if (busy) return;
    final id = draft.original?.id;
    if (delete) {
      if (!await confirmDelete(
            context,
            'Xóa công việc?',
            'Công việc và tất cả các bước sẽ bị xóa vĩnh viễn.',
          ) ||
          !mounted) {
        return;
      }
    } else if (!form.currentState!.validate()) {
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      Task? result;
      if (delete) {
        await widget.controller.delete(id!);
      } else {
        final fields = draft.fields();
        result = fields.isEmpty
            ? draft.original
            : await widget.controller.save(id, fields);
      }
      if (mounted) Navigator.pop(context, result ?? 'Đã xóa công việc');
    } catch (e) {
      if (!mounted) return;
      if (e is ApiError && e.status == 404 && id != null) {
        Navigator.pop(context, e);
        return;
      }
      setState(() {
        busy = false;
        error = messageOf(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = draft.original != null;
    return PopScope(
      canPop: !busy,
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: AbsorbPointer(
              absorbing: busy,
              child: Form(
                key: form,
                child: Column(
                  key: ObjectKey(draft),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            editing ? 'Sửa công việc' : 'Thêm công việc',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Đánh dấu',
                          onPressed: () =>
                              setState(() => draft.starred = !draft.starred),
                          icon: Icon(
                            draft.starred ? Icons.star : Icons.star_border,
                            color: draft.starred ? Colors.amber.shade700 : null,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Đóng',
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: draft.title,
                      decoration: const InputDecoration(
                        labelText: 'Tiêu đề',
                        hintText: 'Bạn cần làm gì?',
                      ),
                      onChanged: (v) => draft.title = v,
                      validator: (v) =>
                          draft.title.trim().isEmpty ||
                              draft.title.trim().length > 160
                          ? 'Nhập từ 1 đến 160 ký tự'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      initialValue: draft.description,
                      minLines: 2,
                      maxLines: 5,
                      decoration: const InputDecoration(labelText: 'Mô tả'),
                      onChanged: (v) => draft.description = v,
                      validator: (_) => draft.description.trim().length > 4000
                          ? 'Tối đa 4000 ký tự'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField(
                      initialValue: draft.status,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Trạng thái',
                      ),
                      items: [
                        for (final s in TaskStatus.values)
                          DropdownMenuItem(value: s, child: Text(s.label)),
                      ],
                      onChanged: (s) => draft.status = s!,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField(
                      initialValue: draft.priority,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Ưu tiên'),
                      items: [
                        for (final p in Priority.values)
                          DropdownMenuItem(value: p, child: Text(p.label)),
                      ],
                      onChanged: (p) => draft.priority = p!,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      isExpanded: true,
                      initialValue: draft.categoryId ?? '',
                      decoration: const InputDecoration(labelText: 'Danh mục'),
                      items: [
                        const DropdownMenuItem(
                          value: '',
                          child: Text('Không có danh mục'),
                        ),
                        if (draft.categoryId != null &&
                            !widget.categories.any(
                              (c) => c.id == draft.categoryId,
                            ))
                          DropdownMenuItem(
                            value: draft.categoryId,
                            child: const Text('Danh mục chưa tải được'),
                          ),
                        for (final item in widget.categories)
                          DropdownMenuItem(
                            value: item.id,
                            child: CategoryLabel(item),
                          ),
                      ],
                      onChanged: (v) => draft.categoryId = v == '' ? null : v,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: pickDate,
                          icon: const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                          ),
                          label: Text(
                            draft.dueDate == null
                                ? 'Thêm hạn'
                                : dueLabel(draft.dueDate!, DateTime.now()),
                          ),
                        ),
                        if (draft.dueDate != null) ...[
                          IconButton(
                            tooltip: 'Chọn giờ',
                            onPressed: pickTime,
                            icon: const Icon(Icons.schedule),
                          ),
                          IconButton(
                            tooltip: 'Gỡ hạn',
                            onPressed: () =>
                                setState(() => draft.dueDate = null),
                            icon: const Icon(Icons.clear),
                          ),
                        ],
                      ],
                    ),
                    for (final s in draft.steps)
                      Padding(
                        key: ObjectKey(s),
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            Checkbox(
                              value: s.done,
                              onChanged: (v) => setState(() => s.done = v!),
                            ),
                            Expanded(
                              child: TextFormField(
                                initialValue: s.title,
                                onChanged: (text) => s.title = text,
                                decoration: const InputDecoration(
                                  hintText: 'Tên bước',
                                  isDense: true,
                                ),
                                validator: (_) =>
                                    s.title.trim().isEmpty ||
                                        s.title.trim().length > 160
                                    ? 'Nhập 1–160 ký tự'
                                    : null,
                              ),
                            ),
                            IconButton(
                              tooltip: 'Bỏ bước',
                              onPressed: () =>
                                  setState(() => draft.steps.remove(s)),
                              icon: const Icon(Icons.close),
                            ),
                          ],
                        ),
                      ),
                    TextButton.icon(
                      onPressed: draft.steps.length >= 30
                          ? null
                          : () => setState(
                              () => draft.steps.add(StepDraft('', false)),
                            ),
                      icon: const Icon(Icons.add),
                      label: Text('Thêm bước (${draft.steps.length}/30)'),
                    ),
                    if (editing)
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          TextButton.icon(
                            onPressed: () => setState(() {
                              draft = draft.copy();
                              error = null;
                            }),
                            icon: const Icon(Icons.copy),
                            label: const Text('Nhân bản'),
                          ),
                          TextButton.icon(
                            onPressed: () => submit(delete: true),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text('Xóa'),
                            style: TextButton.styleFrom(
                              foregroundColor: Theme.of(context)
                                  .colorScheme
                                  .error,
                            ),
                          ),
                        ],
                      ),
                    if (error != null)
                      Text(
                        error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: busy ? null : () => submit(),
                      child: Text(busy ? 'Đang lưu…' : 'Lưu'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
