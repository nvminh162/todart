import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_controller.dart';
import '../auth/session.dart';
import '../core/api_client.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen(this.user, {super.key});
  final Profile user;
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  late String _name = widget.user.name;
  late String _bio = widget.user.bio ?? '';
  bool _busy = false;
  String? _error;

  // Lưu trên server trước. Pop chỉ trả kết quả cho màn hình vẫn còn mở.
  Future<void> _submit({bool logout = false}) async {
    if (_busy || (!logout && !_form.currentState!.validate())) return;
    setState(() => _busy = true);
    final auth = ref.read(authProvider.notifier);
    try {
      if (logout) {
        await auth.logout();
        return;
      }
      await auth.updateProfile(
        _name.trim(),
        _bio.trim().isEmpty ? null : _bio.trim(),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (mounted) setState(() => _error = messageOf(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Hồ sơ của bạn')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(22),
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 34,
                  child: Icon(Icons.person_outline, size: 36),
                ),
              ),
              const SizedBox(height: 14),
              Text(widget.user.email, textAlign: TextAlign.center),
              const SizedBox(height: 30),
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Tên hiển thị'),
                onChanged: (v) => _name = v,
                validator: (v) => v!.trim().isEmpty || v.trim().length > 80
                    ? 'Tên cần từ 1 đến 80 ký tự'
                    : null,
              ),
              const SizedBox(height: 18),
              TextFormField(
                initialValue: _bio,
                maxLines: 4,
                maxLength: 300,
                validator: (v) =>
                    v!.trim().length > 300 ? 'Tối đa 300 ký tự' : null,
                decoration: const InputDecoration(labelText: 'Giới thiệu'),
                onChanged: (v) => _bio = v,
              ),
              if (_error != null)
                Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              FilledButton(
                onPressed: _busy ? null : () => _submit(),
                child: const Text('Lưu hồ sơ'),
              ),
              TextButton.icon(
                onPressed: _busy ? null : () => _submit(logout: true),
                icon: const Icon(Icons.logout),
                label: const Text('Đăng xuất'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
