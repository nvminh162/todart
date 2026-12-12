// title là tham số theo vị trí và bắt buộc. priority nằm trong {} nên
// truyền theo tên, gần giống options object trong TypeScript. Bỏ qua thì dùng
// 'medium'. Dấu => trả về kết quả của một biểu thức, giống arrow của TS.
String buildTaskLabel(String title, {String priority = 'medium'}) =>
    '$title [priority: $priority]';

// [] đánh dấu tham số theo vị trí có thể bỏ qua. prefix đứng sau label
// và nhận 'Task' nếu vắng. void cho biết hàm chỉ in, không trả dữ liệu.
void printTaskResult(String label, [String prefix = 'Task']) {
  print('$prefix: $label');
}

// required buộc nơi gọi truyền các đối số theo tên. void Function(String)
// tương đương (message: string) => void của TS. Kiểu Function chung không
// mô tả tham số và kiểu trả về, nên khó phát hiện lời gọi sai kiểu.
void completeTask({
  required String title,
  required void Function(String) onCompleted,
}) {
  final completedLabel = '${buildTaskLabel(title)} - Done';
  // Gọi callback sau khi tạo nhãn hoàn thành để nơi gọi tự chọn cách báo.
  onCompleted(completedLabel);
}

void main() {
  const title = 'Review Todo API';

  final defaultLabel = buildTaskLabel(title);
  assert(defaultLabel == '$title [priority: medium]');
  printTaskResult(defaultLabel);
  printTaskResult(buildTaskLabel(title, priority: 'high'), 'Urgent');

  // Truyền một hàm để completeTask gọi sau. Dart suy ra message là String
  // từ chữ ký onCompleted, tương tự truyền callback vào một component React.
  completeTask(
    title: title,
    onCompleted: (message) => printTaskResult(message, 'Callback'),
  );
}
