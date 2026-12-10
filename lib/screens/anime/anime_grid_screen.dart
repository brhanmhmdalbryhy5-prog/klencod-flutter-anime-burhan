import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/anime_model.dart';
import '../../services/api_service.dart';
import '../../widgets/loading_overlay.dart';

class AnimeGridScreen extends StatefulWidget {
  final String title;
  final bool isSearch;
  const AnimeGridScreen({super.key, required this.title, required this.isSearch});

  @override
  State<AnimeGridScreen> createState() => _AnimeGridScreenState();
}

class _AnimeGridScreenState extends State<AnimeGridScreen> {
  List<Anime> _animeList = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    List<Anime> data;
    if (widget.isSearch && _searchController.text.isNotEmpty) {
      data = await ApiService.searchAnime(_searchController.text);
    } else {
      data = await ApiService.fetchTopAnime();
    }
    setState(() {
      _animeList = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: Text(widget.title, style: const TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: Stack(
        children: [
          Column(
            children: [
              if (widget.isSearch)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'ابحث عن أنمي...', hintStyle: const TextStyle(color: Colors.white54),
                      filled: true, fillColor: Colors.white.withOpacity(0.1),
                      suffixIcon: IconButton(icon: const Icon(Icons.search, color: Colors.cyanAccent), onPressed: _loadData),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.7, crossAxisSpacing: 10, mainAxisSpacing: 10),
                  itemCount: _animeList.length,
                  itemBuilder: (context, index) {
                    final anime = _animeList[index];
                    return Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.cyanAccent.withOpacity(0.5))),
                      child: Column(
                        children: [
                          Expanded(child: ClipRRect(borderRadius: const BorderRadius.vertical(top: Radius.circular(15)), child: CachedNetworkImage(imageUrl: anime.imageUrl, width: double.infinity, fit: BoxFit.cover, placeholder: (c, u) => const Center(child: CircularProgressIndicator(color: Colors.cyanAccent)), errorWidget: (c, u, e) => const Icon(Icons.error, color: Colors.white)))),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              children: [
                                Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                Text('⭐ ${anime.score}', style: const TextStyle(color: Colors.yellowAccent)),
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          if (_isLoading) const LoadingOverlay(),
        ],
      ),
    );
  }
}