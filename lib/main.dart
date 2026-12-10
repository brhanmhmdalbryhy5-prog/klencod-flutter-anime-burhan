import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'تطبيق الأنمي والمانجا',
      // إجبار التطبيق على اللغة العربية (من اليمين لليسار)
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A), // الخلفية الداكنة للتطبيق
        // يمكنك تغيير الخط هنا لاحقاً من الإعدادات
      ),
      home: const HomeScreen(),
    );
  }
}