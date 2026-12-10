import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/anime_model.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_overlay.dart';

class CardStudioScreen extends StatefulWidget {
  const CardStudioScreen({super.key});

  @override
  State<CardStudioScreen> createState() => _CardStudioScreenState();
}

class _CardStudioScreenState extends State<CardStudioScreen> {
  final TextEditingController _controller = TextEditingController();
  Anime? _anime;
  bool _isLoading = false;

  Future<void> _generate() async {
    if (_controller.text.isEmpty) return;
    setState(() => _isLoading = true);
    final data = await ApiService.searchAnime(_controller.text);
    setState(() {
      _isLoading = false;
      if (data.isNotEmpty) _anime = data.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('استوديو البطاقات', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(controller: _controller, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: 'اكتب اسم الأنمي...', hintStyle: const TextStyle(color: Colors.white54), filled: true, fillColor: Colors.white.withOpacity(0.1), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)))),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: _generate,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.cyanAccent.withOpacity(0.2), side: const BorderSide(color: Colors.cyanAccent, width: 2), padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15)),
                  child: const Text('صنع', style: TextStyle(color: Colors.white, fontSize: 20)),
                ),
                const SizedBox(height: 20),
                if (_anime != null)
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.cyanAccent, width: 2), boxShadow: [BoxShadow(color: Colors.cyanAccent.withOpacity(0.5), blurRadius: 20)]),
                      child: Column(
                        children: [
                          Expanded(flex: 3, child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(18)), child: CachedNetworkImage(imageUrl: _anime!.imageUrl, width: double.infinity, fit: BoxFit.cover))),
                          Expanded(flex: 2, child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Text(_anime!.title, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                Text('التقييم: ⭐ ${_anime!.score}  |  الحلقات: ${_anime!.episodes}', style: const TextStyle(color: Colors.cyanAccent)),
                                const Text('صُنع بواسطة تطبيقي', style: TextStyle(color: Colors.white54, fontSize: 12)),
                              ],
                            ),
                          ))
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (_isLoading) const LoadingOverlay(),
        ],
      ),
    );
  }
}