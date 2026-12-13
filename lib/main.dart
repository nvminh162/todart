import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'auth/auth_controller.dart';
import 'auth/login_screen.dart';
import 'core/api_client.dart';
import 'core/preferences.dart';
import 'profile/profile_screen.dart';

void main() => runApp(const ProviderScope(child: TodartApp()));

// ref.watch giống selector trong Redux, ref.read dùng trong callback sự kiện.
class TodartApp extends ConsumerWidget {
  const TodartApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final dark = ref.watch(preferencesProvider.select((s) => s.dark));
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff6554da),
      primary: dark ? const Color(0xffb0a4ff) : const Color(0xff6554da),
      brightness: dark ? Brightness.dark : Brightness.light,
      surface: dark ? const Color(0xff181925) : Colors.white,
      onSurface: dark ? const Color(0xfff3f3ff) : const Color(0xff20243a),
      error: dark ? const Color(0xffff8b8e) : const Color(0xffce474d),
    );
    final radius = BorderRadius.circular(11);
    return MaterialApp(
      // Đổi key để bỏ cả stack route và sheet riêng tư khi người dùng thoát.
      key: ValueKey(auth.value?.user.id),
      title: 'Todart',
      debugShowCheckedModeBanner: false,
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: scheme.surface,
        appBarTheme: AppBarThemeData(
          backgroundColor: scheme.surface,
          scrolledUnderElevation: 0,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
        ),
        inputDecorationTheme: InputDecorationThemeData(
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: OutlineInputBorder(borderRadius: radius),
          enabledBorder: OutlineInputBorder(
            borderRadius: radius,
            borderSide: BorderSide(color: scheme.outlineVariant),
          ),
        ),
      ),
      home: auth.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, _) => Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(messageOf(error)),
                TextButton(
                  onPressed: () => ref.invalidate(authProvider),
                  child: const Text('Thử lại'),
                ),
              ],
            ),
          ),
        ),
        data: (session) => session == null
            ? LoginScreen(notice: ref.read(authProvider.notifier).notice)
            : Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Xin chào, ${session.user.name}'),
                      Builder(
                        builder: (context) => TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<bool>(
                              builder: (_) => ProfileScreen(session.user),
                            ),
                          ),
                          child: const Text('Hồ sơ của bạn'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
