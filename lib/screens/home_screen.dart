import 'package:flutter/material.dart';
import '../widgets/neon_button.dart';
import '../services/news_service.dart';
import 'settings_screen.dart';
import 'anime/anime_menu_screen.dart';
import 'manga/manga_menu_screen.dart';
import 'ratings/ratings_screen.dart';
import 'cards/card_studio_screen.dart';
import 'services/services_menu_screen.dart';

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
    final news = await NewsService.fetchLatestNewsTitle();
    setState(() {
      _isCheckingNews = false;
      _hasNewNews = news != null;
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
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
                    child: Container(
                      width: 75, height: 75,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.purpleAccent.withOpacity(0.2), border: Border.all(color: Colors.purpleAccent, width: 2), boxShadow: [BoxShadow(color: Colors.purpleAccent.withOpacity(0.8), blurRadius: 15, spreadRadius: 2)]),
                      child: const Center(child: Text('الاعدادات', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14))),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 75,
                      decoration: BoxDecoration(
                        color: Colors.black, borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: _hasNewNews ? Colors.redAccent : Colors.cyanAccent, width: 2),
                        boxShadow: [BoxShadow(color: (_hasNewNews ? Colors.redAccent : Colors.cyanAccent).withOpacity(0.7), blurRadius: 15, spreadRadius: 2)],
                      ),
                      alignment: Alignment.center,
                      child: _isCheckingNews ? const CircularProgressIndicator(color: Colors.cyanAccent) : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_hasNewNews) ...[const Icon(Icons.notifications_active, color: Colors.redAccent), const SizedBox(width: 8)],
                          Text(_hasNewNews ? 'يوجد أخبار أنمي جديدة!' : 'اللوحة الذكية', style: TextStyle(color: _hasNewNews ? Colors.redAccent : Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 25),
              NeonButton(text: 'موسوعة الأنمي', color: Colors.redAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AnimeMenuScreen()))),
              const SizedBox(height: 15),
              NeonButton(text: 'مكتبة المانجا', color: Colors.blueAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MangaMenuScreen()))),
              const SizedBox(height: 15),
              NeonButton(text: 'تقييمات الحلقات', color: Colors.cyanAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RatingsScreen()))),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: NeonButton(text: 'استوديو\nالبطاقات', color: Colors.greenAccent, height: 120, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CardStudioScreen())))),
                  const SizedBox(width: 15),
                  Expanded(child: NeonButton(text: 'الخدمات', color: Colors.orangeAccent, height: 120, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ServicesMenuScreen())))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}