import 'package:flutter/material.dart';
import '../../widgets/neon_button.dart';
import 'anime_grid_screen.dart';

class AnimeMenuScreen extends StatelessWidget {
  const AnimeMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('معلومات الأنمي', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NeonButton(text: 'أنميات نزلت هذا الشهر', color: Colors.purpleAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AnimeGridScreen(title: 'أنميات هذا الشهر', isSearch: false)))),
            const SizedBox(height: 20),
            NeonButton(text: 'جميع أنميات السنة الحالية', color: Colors.purpleAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AnimeGridScreen(title: 'أنميات السنة', isSearch: false)))),
            const SizedBox(height: 20),
            NeonButton(text: 'توصيات ذكية', color: Colors.purpleAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AnimeGridScreen(title: 'التوصيات', isSearch: true)))),
            const SizedBox(height: 20),
            NeonButton(text: 'قائمة المشاهدة', color: Colors.purpleAccent, onTap: () {}),
          ],
        ),
      ),
    );
  }
}