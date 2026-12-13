import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Chỉ lưu lựa chọn giao diện, tuyệt đối không lưu JWT trong preferences.
final preferencesProvider =
    NotifierProvider<Preferences, ({bool dark, bool board})>(Preferences.new);

class Preferences extends Notifier<({bool dark, bool board})> {
  @override
  ({bool dark, bool board}) build() {
    _load();
    return (dark: false, board: false);
  }

  bool _changed = false;
  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (ref.mounted && !_changed) {
        state = (
          dark: prefs.get('dark') == true,
          board: prefs.get('board') == true,
        );
      }
    } catch (_) {
      // Nếu thiết bị không đọc được tùy chọn, giữ mặc định sáng và danh sách.
    }
  }

  Future<void> change({bool? dark, bool? board}) async {
    _changed = true;
    state = (dark: dark ?? state.dark, board: board ?? state.board);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (dark != null) await prefs.setBool('dark', dark);
      if (board != null) await prefs.setBool('board', board);
    } catch (_) {
      // Vẫn cho dùng tùy chọn trong phiên hiện tại khi bộ nhớ không ghi được.
    }
  }
}

class ThemeButton extends ConsumerWidget {
  const ThemeButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(preferencesProvider).dark;
    return IconButton(
      tooltip: dark ? 'Giao diện sáng' : 'Giao diện tối',
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      onPressed: () =>
          ref.read(preferencesProvider.notifier).change(dark: !dark),
    );
  }
}
