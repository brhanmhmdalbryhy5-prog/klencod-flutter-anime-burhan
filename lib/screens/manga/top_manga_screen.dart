import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/manga_model.dart';
import '../../services/manga_service.dart';
import '../../widgets/loading_overlay.dart';

class TopMangaScreen extends StatefulWidget {
  const TopMangaScreen({super.key});
  @override
  State<TopMangaScreen> createState() => _TopMangaScreenState();
}

class _TopMangaScreenState extends State<TopMangaScreen> {
  List<Manga> _list = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final data = await MangaService.fetchTopManga();
    setState(() { _list = data; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('أفضل 20 مانجا عالمياً', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: Stack(
        children: [
          GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.65, crossAxisSpacing: 10, mainAxisSpacing: 10),
            itemCount: _list.length,
            itemBuilder: (context, index) {
              final manga = _list[index];
              return Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.purpleAccent.withOpacity(0.5))),
                child: Column(
                  children: [
                    Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(10)), child: CachedNetworkImage(imageUrl: manga.imageUrl, width: double.infinity, fit: BoxFit.cover))),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Text(manga.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          Text('⭐ ${manga.score}', style: const TextStyle(color: Colors.yellowAccent)),
                        ],
                      ),
                    )
                  ],
                ),
              );
            },
          ),
          if (_loading) const LoadingOverlay(message: 'جاري جلب أفضل المانجات...'),
        ],
      ),
    );
  }
}