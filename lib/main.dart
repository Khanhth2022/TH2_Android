import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() async {
  // Đảm bảo các plugin đã được khởi tạo trước khi ứng dụng chạy.
  // Điều này rất quan trọng để đảm bảo dữ liệu được lưu một cách nhất quán.
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const SmartNoteApp());
}

class SmartNoteApp extends StatelessWidget {
  const SmartNoteApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Note',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}
