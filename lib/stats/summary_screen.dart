import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_controller.dart';
import '../categories/category.dart';
import '../core/api_client.dart';
import '../tasks/task.dart';
import '../tasks/task_controller.dart';
import '../tasks/task_dates.dart';

// Mỗi lần vào màn thống kê lấy tổng mới, hoàn toàn độc lập với bộ lọc.
final summaryProvider = FutureProvider.autoDispose<Json>((ref) async {
  final token = ref.watch(
    authProvider.select((s) => s.value?.credentials.token),
  );
  if (token == null) throw const ApiError('Phiên đăng nhập đã hết hạn.');
  final response = await ref
      .read(authProvider.notifier)
      .api
      .request('/dashboard/summary');
  return response['data'] as Json;
}, retry: (_, _) => null);

double completionRatio(int done, int total) => total == 0 ? 0 : done / total;

// Tính theo ngày máy. Không suy đoán thời điểm hoàn thành từ updatedAt.
Map<DateTime, int> completionWeek(List<Task> tasks, DateTime now) {
  final days = {for (int i = -6; i <= 0; i++) calendarDay(now, i): 0};
  for (final t in tasks) {
    if (t.status != TaskStatus.done || t.completedAt == null) continue;
    final date = calendarDay(t.completedAt!);
    if (days.containsKey(date)) days[date] = days[date]! + 1;
  }
  return days;
}

class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(summaryProvider);
    final tasks = ref.watch(tasksProvider);
    final categories = ref.watch(categoriesProvider);
    Future<void> reload() async {
      try {
        await Future.wait<Object>([
          ref.refresh(summaryProvider.future),
          ref.refresh(tasksProvider.future),
          ref.refresh(categoriesProvider.future),
        ]);
      } catch (_) {
        // Các provider giữ lỗi để hiển thị bên dưới khi tải lại thất bại.
      }
    }

    final error = summary.error ?? tasks.error ?? categories.error;
    final waiting =
        summary.isLoading || tasks.isLoading || categories.isLoading;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thống kê'),
        actions: [
          IconButton(
            tooltip: 'Làm mới',
            onPressed: waiting ? null : reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: waiting
            ? const Center(child: CircularProgressIndicator())
            : error != null
            ? Center(
                child: TextButton(
                  onPressed: reload,
                  child: Text('${messageOf(error)} Thử lại'),
                ),
              )
            : RefreshIndicator(
                onRefresh: reload,
                child: _report(
                  context,
                  summary.requireValue,
                  tasks.requireValue,
                  categories.requireValue,
                ),
              ),
      ),
    );
  }

  Widget _report(
    BuildContext context,
    Json data,
    List<Task> tasks,
    List<TaskCategory> categories,
  ) {
    final colors = Theme.of(context).colorScheme;
    final heading = Theme.of(context).textTheme.titleMedium;
    final ratio = completionRatio(data['done'], data['total']);
    final week = completionWeek(tasks, DateTime.now());
    final peak = week.values.fold(1, (a, b) => a > b ? a : b);
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(18),
      children: [
        Card.filled(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${(100 * ratio).round()}% hoàn thành',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: ratio,
                  borderRadius: BorderRadius.circular(6),
                  minHeight: 8,
                ),
                const SizedBox(height: 8),
                Text('${data['done']}/${data['total']} công việc'),
              ],
            ),
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final (key, name) in const [
              ('total', 'Tổng số'),
              ('todo', 'Chưa làm'),
              ('inProgress', 'Đang làm'),
              ('done', 'Hoàn thành'),
              ('overdue', 'Quá hạn'),
            ])
              Card.outlined(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${data[key]}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 22,
                          color: key == 'overdue'
                              ? colors.error
                              : colors.primary,
                        ),
                      ),
                      Text(name),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        Text('Hoàn thành trong 7 ngày qua', style: heading),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final e in week.entries)
                  SizedBox(
                    width: (box.maxWidth / 7)
                        .clamp(
                          MediaQuery.textScalerOf(context).scale(44),
                          double.infinity,
                        )
                        .toDouble(),
                    child: Column(
                      children: [
                        Text('${e.value}'),
                        Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          height: 100 * e.value / peak,
                          width: 20,
                          decoration: BoxDecoration(
                            color: colors.primary,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                        Text(
                          '${e.key.day}/${e.key.month}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text('Theo danh mục', style: heading),
        for (final c in categories) _category(c, tasks),
        _category(null, tasks),
      ],
    );
  }

  Widget _category(TaskCategory? item, List<Task> tasks) {
    final group = tasks.where((t) => t.categoryId == item?.id);
    final done = group.where((t) => t.status == TaskStatus.done).length;
    final total = group.length;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: item == null
                    ? const Text('Không có danh mục')
                    : CategoryLabel(item),
              ),
              Text('$done/$total'),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: completionRatio(done, total),
            color: item?.tint,
          ),
        ],
      ),
    );
  }
}
