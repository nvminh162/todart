// dart run gọi main() để bắt đầu chương trình, tương tự chạy entry file bằng Node.js.
void main() {
  // var để Dart suy ra String từ giá trị đầu tiên, giống let trong TypeScript.
  // Có thể chuẩn hóa tiêu đề bằng cách gán lại một String cùng kiểu.
  var title = '  Review Todo API  ';
  title = title.trim();

  // const cần giá trị biết trước khi biên dịch. Dùng cho mặc định cố định.
  const String defaultCategory = 'Uncategorized';
  const int minutesPerHour = 60;

  // final chỉ gán một lần và nhận được giá trị tính lúc chạy, giống const của TS.
  // DateTime.now() phụ thuộc thời điểm tạo task nên dùng final.
  final createdAt = DateTime.now();

  // int lưu số phút nguyên, double lưu số giờ có phần lẻ. Phép / luôn trả double.
  // TS dùng number cho cả hai. Trong Dart, num nhận được cả int lẫn double.
  int estimatedMinutes = 45;
  assert(estimatedMinutes >= 0, 'Estimated minutes must be non-negative.');
  double estimatedHours = estimatedMinutes / minutesPerHour;

  // bool biểu diễn trạng thái hoàn thành như boolean trong TS.
  // num cho phép thời gian còn lại là 0 hoặc một số giờ có phần lẻ.
  bool isCompleted = false;
  num remainingHours = isCompleted ? 0 : estimatedHours;
  String status = isCompleted ? 'Done' : 'Todo';

  // Metadata cũ có thể dùng ID số hoặc tên. Object nhận cả hai giá trị khác null.
  // Kiểm tra is String giúp Dart thu hẹp kiểu như typeof trong TS.
  // Object? dùng được cả với null, gần với cách nhận dữ liệu unknown của TS.
  final Object categoryMetadata = isCompleted ? 42 : 'backend';
  final categoryName = categoryMetadata is String
      ? categoryMetadata.toUpperCase()
      : defaultCategory;

  // dynamic trì hoãn kiểm tra kiểu tới runtime, gần giống any trong TS.
  // Ở đây giá trị là String. Giá trị khác kiểu có thể không có thuộc tính length.
  dynamic legacyLabel = 'api';

  // $name chèn biến vào chuỗi, ${expression} chèn kết quả của biểu thức.
  // Giống template string trong TS. Làm tròn ở lúc hiển thị thay vì lúc tính.
  print('$title [$status]');
  print(
    'Estimate: $estimatedMinutes min (${estimatedHours.toStringAsFixed(2)} h)',
  );
  print('Remaining: $remainingHours h | Category: $categoryName');
  print('Created at: $createdAt | Legacy label length: ${legacyLabel.length}');
}
