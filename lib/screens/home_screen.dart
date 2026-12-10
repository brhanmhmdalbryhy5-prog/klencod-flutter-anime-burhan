import 'package:flutter/material.dart';
import '../services/news_service.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _hasNewNews = false;
  bool _isCheckingNews = true;

  @override
  void initState() {
    super.initState();
    _checkForNewNews();
  }

  Future<void> _checkForNewNews() async {
    await Future.delayed(const Duration(seconds: 2)); 
    setState(() {
      _isCheckingNews = false;
      _hasNewNews = true; 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen()));
                    },
                    child: Container(
                      width: 75,
                      height: 75,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.purpleAccent.withOpacity(0.2),
                        border: Border.all(color: Colors.purpleAccent, width: 2),
                        boxShadow: [
                          BoxShadow(color: Colors.purpleAccent.withOpacity(0.8), blurRadius: 15, spreadRadius: 2),
                        ],
                      ),
                      child: const Center(
                        child: Text(
                          'الاعدادات',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {},
                      child: Container(
                        height: 75,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: _hasNewNews ? Colors.redAccent : Colors.cyanAccent, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: (_hasNewNews ? Colors.redAccent : Colors.cyanAccent).withOpacity(0.7),
                              blurRadius: 15,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: _isCheckingNews 
                          ? const CircularProgressIndicator(color: Colors.cyanAccent)
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_hasNewNews) ...[
                                  const Icon(Icons.notifications_active, color: Colors.redAccent),
                                  const SizedBox(width: 8),
                                ],
                                Text(
                                  _hasNewNews ? 'يوجد أخبار أنمي جديدة!' : 'اللوحة الذكية',
                                  style: TextStyle(
                                    color: _hasNewNews ? Colors.redAccent : Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              
              _buildNeonButton(text: 'موسوعة الأنمي', color: Colors.redAccent, onTap: () {}),
              const SizedBox(height: 15),
              _buildNeonButton(text: 'مكتبة المانجا', color: Colors.blueAccent, onTap: () {}),
              const SizedBox(height: 15),
              _buildNeonButton(text: 'تقييمات الحلقات', color: Colors.cyanAccent, onTap: () {}),
              const SizedBox(height: 15),
              
              Row(
                children: [
                  Expanded(child: _buildNeonButton(text: 'استوديو\nالبطاقات', color: Colors.greenAccent, onTap: () {}, height: 120)),
                  const SizedBox(width: 15),
                  Expanded(child: _buildNeonButton(text: 'الخدمات', color: Colors.orangeAccent, onTap: () {}, height: 120)),
                ],
              ),
              const SizedBox(height: 20),
              
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.yellow.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.yellow, width: 2),
                  boxShadow: [BoxShadow(color: Colors.yellow.withOpacity(0.6), blurRadius: 15, spreadRadius: 2)],
                ),
                child: const Text(
                  'هذه الصفحة الرئيسية',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.yellow, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNeonButton({
    required String text,
    required Color color,
    required VoidCallback onTap,
    double height = 90,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 2),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.7), blurRadius: 20, spreadRadius: 2),
          ],
        ),
        alignment: Alignment.center,
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.2),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}