import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api_client.dart';

import '../core/brand.dart';
import '../core/preferences.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.apiClient, this.notice});
  final String? notice;

  // Test truyền client giả, ứng dụng tạo client khi người dùng nhấn nút.
  final ApiClient? apiClient;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Như useRef, key giữ liên kết đến FormState qua nhiều lần build.
  final _formKey = GlobalKey<FormState>();

  // Controller giữ nội dung và vị trí con trỏ. Với controlled input trong RN,
  // ta thường phải đồng bộ value và onChangeText qua state sau mỗi lần gõ.
  final _emailController = TextEditingController();
  final _passwordFocus = FocusNode();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _register = false, _busy = false;
  late String? _error = widget.notice;

  ApiClient? _localClient;
  bool _checking = false;
  HealthStatus? _health;

  // Giống useState(false). Khai báo trong build sẽ làm mất lựa chọn khi dựng lại.
  bool _passwordVisible = false;

  // Chỉ gọi từ sự kiện nhấn nút. Gọi trong build sẽ gửi lại khi form đổi.
  Future<void> _checkConnection() async {
    if (_checking) return;
    setState(() {
      _checking = true;
      _health = null;
    });

    final client = widget.apiClient ?? (_localClient ??= ApiClient());
    final result = await client.checkHealth();
    // Màn hình có thể đã đóng khi Future hoàn thành.
    if (!mounted) return;
    setState(() {
      _checking = false;
      _health = result;
    });
  }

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

  // Giữ form và bản nháp khi lỗi. Khóa cả nút và phím Done trong lúc chờ.
  Future<void> _submit({bool google = false}) async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (!google) {
      _emailController.text = _emailController.text.trim();
      if (!_formKey.currentState!.validate()) return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final auth = ref.read(authProvider.notifier);
      if (google) {
        await auth.google();
      } else {
        await auth.signIn(
          email: _emailController.text,
          password: _password.text,
          name: _register ? _name.text : null,
        );
      }
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Tương tự cleanup của useEffect, giải phóng các đối tượng do State tạo.
  @override
  void dispose() {
    _localClient?.close();
    _emailController.dispose();
    _password.dispose();
    _name.dispose();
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
    final retry = _health != null && _health != HealthStatus.ok;
    final action = retry ? 'Thử lại kết nối' : 'Kiểm tra kết nối';

    final title = _register ? 'Tạo tài khoản' : 'Chào mừng trở lại';
    final actionText = _register ? 'Đăng ký' : 'Đăng nhập';
    // Khi mở bàn phím, cuộn cả banner để có đủ chỗ trên Galaxy.
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Landscape(
                rounded: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Brand()),
                        ThemeButton(),
                      ],
                    ),
                    SizedBox(height: 22),
                    Text(
                      'Mỗi ngày,\nmột bước tiến.',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        letterSpacing: -1,
                      ),
                    ),
                    SizedBox(height: 38),
                  ],
                ),
              ),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 448),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 30, 24, 18),
                    child: Form(
                      key: _formKey,
                      autovalidateMode:
                          AutovalidateMode.onUserInteractionIfError,
                      onChanged: () {
                        if (_error != null) setState(() => _error = null);
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _register
                                ? 'Bắt đầu kế hoạch đầu tiên của bạn.'
                                : 'Đăng nhập để tiếp tục với Todart.',
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 24),
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              foregroundColor: theme.colorScheme.onSurface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(11),
                              ),
                            ),
                            onPressed: _busy
                                ? null
                                : () => _submit(google: true),
                            icon: SvgPicture.asset(
                              'assets/google.svg',
                              width: 20,
                            ),
                            label: const Text('Tiếp tục với Google'),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Row(
                              children: [
                                Expanded(child: Divider()),
                                Text('   hoặc   '),
                                Expanded(child: Divider()),
                              ],
                            ),
                          ),
                          if (_register) ...[
                            TextFormField(
                              controller: _name,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Tên hiển thị',
                                hintText: 'Tên của bạn',
                              ),
                              validator: (value) =>
                                  value!.trim().isEmpty ||
                                      value.trim().length > 80
                                  ? 'Tên cần từ 1 đến 80 ký tự'
                                  : null,
                            ),
                            const SizedBox(height: 20),
                          ],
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

                          TextFormField(
                            focusNode: _passwordFocus,
                            validator: _validatePassword,
                            textInputAction: TextInputAction.done,
                            controller: _password,
                            onFieldSubmitted: (_) => _submit(),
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

                          if (_error != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Semantics(
                                liveRegion: true,
                                child: Text(
                                  _error!,
                                  style: TextStyle(
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            ),
                          FilledButton.icon(
                            onPressed: _busy ? null : () => _submit(),
                            label: Text(_busy ? 'Đang xử lý…' : actionText),
                            icon: const Icon(Icons.arrow_forward, size: 18),
                            iconAlignment: IconAlignment.end,
                          ),
                          Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                _register
                                    ? 'Đã có tài khoản?'
                                    : 'Chưa có tài khoản?',
                              ),
                              TextButton(
                                onPressed: _busy
                                    ? null
                                    : () {
                                        FocusScope.of(context).unfocus();
                                        _formKey.currentState!.clearError();
                                        _password.clear();
                                        setState(() {
                                          _register = !_register;
                                          _error = null;
                                        });
                                      },
                                child: Text(
                                  _register ? 'Đăng nhập' : 'Đăng ký ngay',
                                ),
                              ),
                            ],
                          ),
                          // Collection if loại bỏ cả phần kiểm tra API khỏi bản release.
                          if (kDebugMode) ...[
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _checking ? null : _checkConnection,
                              icon: Icon(
                                retry ? Icons.refresh : Icons.wifi_tethering,
                              ),
                              label: Text(_checking ? 'Đang kết nối…' : action),
                            ),
                            if (_health case final status?)
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  switch (status) {
                                    HealthStatus.ok => 'Kết nối thành công',
                                    HealthStatus.invalidConfig => 'API_BASE_URL thiếu hoặc sai. Sửa cấu hình rồi chạy lại ứng dụng.',
                                    HealthStatus.offline => 'Không thể kết nối. Kiểm tra mạng hoặc adb reverse.',
                                    HealthStatus.timeout =>
                                      'Hết thời gian chờ. Vui lòng thử lại.',
                                    HealthStatus.serverError => 'Máy chủ trả về lỗi hoặc dữ liệu không hợp lệ.',
                                  },
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: status == HealthStatus.ok
                                        ? theme.colorScheme.primary
                                        : theme.colorScheme.error,
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
