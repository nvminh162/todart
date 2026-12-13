import 'package:material_ui/material_ui.dart';

// Flutter giữ State khi dựng lại cùng loại widget ở cùng vị trí trong cây.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Giống useState(false). Khai báo trong build sẽ làm mất lựa chọn khi dựng lại.
  bool _passwordVisible = false;

  // setState chạy callback ngay rồi yêu cầu Flutter gọi lại build để cập nhật UI.
  void _togglePassword() {
    setState(() {
      _passwordVisible = !_passwordVisible;
    });
  }

  // build giống phần render của React. Dùng context để lấy theme từ widget cha.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Scaffold thu hẹp vùng hiển thị khi bàn phím mở. Cho cuộn nếu thiếu chỗ.
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 390),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const _Brand(),
                  const SizedBox(height: 40),
                  Text(
                    'Chào mừng trở lại',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Đăng nhập để tiếp tục với Todart.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: const Color(0xFF697189),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const TextField(
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autocorrect: false,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      hintText: 'ban@example.com',
                    ),
                  ),
                  const SizedBox(height: 22),
                  // Như secureTextEntry của RN, obscureText chỉ đổi cách hiển thị.
                  // Giữ một TextField để nội dung đang nhập không bị khởi tạo lại.
                  TextField(
                    obscureText: !_passwordVisible,
                    autocorrect: false,
                    enableSuggestions: false,
                    decoration: InputDecoration(
                      labelText: 'Mật khẩu',
                      hintText: 'Ít nhất 8 ký tự',
                      suffixIcon: IconButton(
                        tooltip: _passwordVisible
                            ? 'Ẩn mật khẩu'
                            : 'Hiện mật khẩu',
                        onPressed: _togglePassword,
                        icon: Icon(
                          _passwordVisible
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Tách logo tĩnh như một component con để dễ đọc bố cục màn hình.
class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Transform.rotate(
          angle: -0.12,
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF9383FF), Color(0xFF5642CE)],
              ),
            ),
            child: const Icon(Icons.check_rounded, color: Colors.white),
          ),
        ),
        const SizedBox(width: 10),
        const Flexible(
          child: Text(
            'Todart',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
            ),
          ),
        ),
      ],
    );
  }
}
