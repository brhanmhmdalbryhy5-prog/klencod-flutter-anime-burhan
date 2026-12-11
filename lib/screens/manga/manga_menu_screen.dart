import 'package:flutter/material.dart';
import '../../widgets/neon_button.dart';
import 'manga_search_screen.dart';
import 'downloaded_manga_screen.dart';
import 'top_manga_screen.dart';

class MangaMenuScreen extends StatelessWidget {
  const MangaMenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('مكتبة المانجا', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            NeonButton(text: 'بحث وتنزيل مانجا', color: Colors.blueAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const MangaSearchScreen()))),
            const SizedBox(height: 15),
            NeonButton(text: 'المانجات التي تم تنزيلها', color: Colors.greenAccent, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DownloadedMangaScreen()))),
            const SizedBox(height: 15),
            Expanded(
              child: NeonButton(
                text: 'جلب البيانات\n(الأكثر تقييماً وشهرة)', 
                color: Colors.purpleAccent, 
                height: 200,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const TopMangaScreen())),
              ),
            ),
          ],
        ),
      ),
    );
  }
}