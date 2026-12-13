// Flutter lấy các giá trị const lúc biên dịch từ --dart-define-from-file.
// Tương tự EXPO_PUBLIC_* trong Expo, chỉ dùng cho dữ liệu công khai.
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');

  // Google Sign-In dùng Web Client ID mà backend kiểm tra khi nhận ID token.
  static const googleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
}
