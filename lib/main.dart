import 'package:material_ui/material_ui.dart';

import 'auth/login_screen.dart';

// runApp gắn widget gốc vào cây giao diện, tương tự đăng ký App trong React Native.
void main() {
  runApp(const TodartApp());
}

// Widget tree giống cây JSX: TodartApp → MaterialApp → LoginScreen.
// Phần gốc chỉ cấu hình giao diện, nên dùng StatelessWidget.
class TodartApp extends StatelessWidget {
  const TodartApp({super.key});

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFF6554DA);

    return MaterialApp(
      title: 'Todart',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: purple,
          primary: purple,
          onSurface: const Color(0xFF20243A),
        ),
        inputDecorationTheme: InputDecorationThemeData(
          floatingLabelBehavior: FloatingLabelBehavior.always,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
      home: const LoginScreen(),
    );
  }
}
