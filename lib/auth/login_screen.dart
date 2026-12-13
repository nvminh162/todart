import 'package:material_ui/material_ui.dart';

// Flutter giữ State khi dựng lại cùng loại widget ở cùng vị trí trong cây.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Như useRef, key giữ liên kết đến FormState qua nhiều lần build.
  final _formKey = GlobalKey<FormState>();

  // Controller giữ nội dung và vị trí con trỏ. Với controlled input trong RN,
  // ta thường phải đồng bộ value và onChangeText qua state sau mỗi lần gõ.
  final _emailController = TextEditingController();
  final _passwordFocus = FocusNode();
  bool _isValid = false;

  // Giống useState(false). Khai báo trong build sẽ làm mất lựa chọn khi dựng lại.
  bool _passwordVisible = false;

  // Giữ cùng quy tắc email với Zod của Todart, kể cả địa chỉ có dấu +.
  static final _emailPattern = RegExp(
    r"^(?:[a-z0-9_'+-]+\.)*[a-z0-9_'+-]*[a-z0-9_+-]@(?:[a-z0-9][a-z0-9-]*\.)+[a-z]{2,}$",
    caseSensitive: false,
  );

  // Validator trả null khi hợp lệ, hoặc chuỗi lỗi ngay dưới ô nhập.
  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Vui lòng nhập email';
    if (email.length > 254 || !_emailPattern.hasMatch(email)) {
      return 'Email không đúng định dạng';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    // Khoảng trắng có thể là một phần mật khẩu, nên không gọi trim().
    final length = value?.length ?? 0;
    if (length < 8 || length > 128) {
      return 'Mật khẩu phải có từ 8 đến 128 ký tự';
    }
    return null;
  }

  void _checkInput() {
    FocusScope.of(context).unfocus();
    // Chỉ sửa nội dung khi kiểm tra để con trỏ không nhảy trong lúc gõ.
    _emailController.text = _emailController.text.trim();
    final valid = _formKey.currentState!.validate();
    setState(() => _isValid = valid);
  }

  // Tương tự cleanup của useEffect, giải phóng các đối tượng do State tạo.
  @override
  void dispose() {
    _emailController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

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
              child: Form(
                key: _formKey,
                // Chỉ kiểm tra lại khi đang sửa lỗi, tránh báo lỗi lúc mới gõ.
                autovalidateMode: AutovalidateMode.onUserInteractionIfError,
                onChanged: () {
                  if (_isValid) setState(() => _isValid = false);
                },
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
                    TextFormField(
                      controller: _emailController,
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      // Giống passwordRef.current.focus() khi nhấn Next trong RN.
                      onEditingComplete: _passwordFocus.requestFocus,
                      autocorrect: false,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'ban@example.com',
                      ),
                    ),
                    const SizedBox(height: 22),
                    // Như secureTextEntry của RN, obscureText chỉ đổi cách hiển thị.
                    // TextFormField tự quản lý controller khi ta chỉ cần validator.
                    TextFormField(
                      focusNode: _passwordFocus,
                      validator: _validatePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _checkInput(),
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
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _checkInput,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(11),
                        ),
                      ),
                      child: const Text('Kiểm tra thông tin'),
                    ),
                    if (_isValid) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: const Text(
                          'Thông tin hợp lệ',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF11826B)),
                        ),
                      ),
                    ],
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
