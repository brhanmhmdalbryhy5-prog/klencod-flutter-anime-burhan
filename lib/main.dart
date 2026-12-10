import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'الواجهة الرئيسية',
      // إجبار التطبيق على استخدام اللغة العربية (من اليمين لليسار)
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child!,
        );
      },
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A), // خلفية سوداء داكنة جداً لإبراز التوهج
        fontFamily: 'Cairo', // يفضل استخدام خط عربي جميل إن توفر
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 1. الصف الأول: زر الإعدادات (دائري) + النص الأسود المتوهج
              Row(
                children: [
                  _buildSettingsButton(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.purpleAccent, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purpleAccent.withOpacity(0.8),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'اللوحة الذكية التي تقدم لي المعلومات',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 2. الأزرار الكبيرة المتوهجة
              _buildNeonButton(
                text: 'نافذة كل ما هو متعلق\nبمعلومات الانمي',
                color: Colors.redAccent,
                height: 100,
              ),
              const SizedBox(height: 15),
              
              _buildNeonButton(
                text: 'نافذة الخاصة\nبالمانجا',
                color: Colors.blueAccent,
                height: 100,
              ),
              const SizedBox(height: 15),
              
              _buildNeonButton(
                text: 'النافذة الخاصة بتقييمات\nحلقات الانمي',
                color: Colors.cyanAccent,
                height: 100,
              ),
              const SizedBox(height: 15),

              // 3. الزرين الجانبيين (صنع بطاقة + الخدمات)
              Row(
                children: [
                  Expanded(
                    child: _buildNeonButton(
                      text: 'النافذة الخاصة\nبصنع بطاقة\nاحترافية',
                      color: Colors.greenAccent,
                      height: 140,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildNeonButton(
                      text: 'النافذة\nالخاصة\nبالخدمات',
                      color: Colors.orangeAccent,
                      height: 140,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 4. الشريط السفلي (هذه الصفحة الرئيسية)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(
                  color: Colors.yellow.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.yellow, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.yellow.withOpacity(0.8),
                      blurRadius: 20,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: const Text(
                  'هذه الصفحة الرئيسية',
                  style: TextStyle(
                    color: Colors.yellow,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // مكون مخصص لصنع زر دائري للإعدادات
  Widget _buildSettingsButton() {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.purpleAccent.withOpacity(0.2),
        border: Border.all(color: Colors.purpleAccent, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.purpleAccent.withOpacity(0.8),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: const Center(
        child: Text(
          'الاعدادات',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // مكون مخصص لصنع الأزرار المتوهجة (لتجنب تكرار الكود)
  Widget _buildNeonButton({
    required String text,
    required Color color,
    double height = 100,
  }) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1), // خلفية شفافة قليلاً لإبراز التوهج
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2), // إطار النيون
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.7), // لون التوهج
            blurRadius: 20, // درجة التمويه (كلما زاد زاد التوهج)
            spreadRadius: 2, // انتشار التوهج خارج الزر
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          height: 1.4, // المسافة بين الأسطر
          shadows: [
            Shadow(
              color: Colors.black45,
              offset: Offset(0, 1),
              blurRadius: 2,
            ),
          ],
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}