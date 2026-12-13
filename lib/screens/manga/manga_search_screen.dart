import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../models/manga_model.dart';
import '../../services/manga_service.dart';
import '../../services/download_service.dart';
import '../../widgets/loading_overlay.dart';

class MangaSearchScreen extends StatefulWidget {
  const MangaSearchScreen({super.key});
  @override
  State<MangaSearchScreen> createState() => _MangaSearchScreenState();
}

class _MangaSearchScreenState extends State<MangaSearchScreen> {
  final _nameController = TextEditingController();
  final _chapterController = TextEditingController();
  Manga? _result;
  bool _isSearching = false;
  bool _isDownloading = false;
  
  int _downloadedPages = 0;
  int _totalPages = 30; 
  int _remainingSeconds = 0;

  Future<void> _search() async {
    if (_nameController.text.isEmpty) return;
    setState(() => _isSearching = true);
    final results = await MangaService.searchManga(_nameController.text);
    setState(() {
      _isSearching = false;
      _result = results.isNotEmpty ? results.first : null;
    });
  }

  Future<void> _download() async {
    if (_result == null || _chapterController.text.isEmpty) return;
    setState(() { _isDownloading = true; _downloadedPages = 0; });
    
    try {
      await DownloadService.downloadChapter(
        mangaName: _result!.title,
        chapterNum: int.parse(_chapterController.text),
        totalPages: _totalPages,
        onProgress: (downloaded, remaining) {
          setState(() {
            _downloadedPages = downloaded;
            _remainingSeconds = remaining;
          });
        }
      );
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تنزيل الفصل بنجاح! يمكنك قراءته بدون إنترنت.')));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('جلب وتنزيل المانجا', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(controller: _nameController, style: const TextStyle(color: Colors.white), decoration: _inputDeco('اسم المانجا...')),
                const SizedBox(height: 10),
                TextField(controller: _chapterController, keyboardType: TextInputType.number, style: const TextStyle(color: Colors.white), decoration: _inputDeco('رقم الفصل...')),
                const SizedBox(height: 15),
                ElevatedButton(onPressed: _search, style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, minimumSize: const Size(double.infinity, 50)), child: const Text('بحث', style: TextStyle(fontSize: 18))),
                const SizedBox(height: 20),
                if (_result != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.cyanAccent)),
                    child: Row(
                      children: [
                        CachedNetworkImage(imageUrl: _result!.imageUrl, width: 100, height: 140, fit: BoxFit.cover),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_result!.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              Text('عدد الفصول الكلي: ${_result!.totalChapters}', style: const TextStyle(color: Colors.cyanAccent)),
                              const SizedBox(height: 10),
                              ElevatedButton.icon(
                                onPressed: _isDownloading ? null : _download, 
                                icon: const Icon(Icons.download), 
                                label: const Text('تحميل الفصل'), 
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green)
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ],
                if (_isDownloading) ...[
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(color: Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(10)),
                    child: Column(
                      children: [
                        Text('تم تنزيل: $_downloadedPages / $_totalPages صفحة', style: const TextStyle(color: Colors.white)),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(value: _downloadedPages / _totalPages, backgroundColor: Colors.white24, color: Colors.green, minHeight: 10),
                        const SizedBox(height: 10),
                        Text('الوقت المتبقي: $_remainingSeconds ثانية', style: const TextStyle(color: Colors.yellowAccent)),
                      ],
                    ),
                  )
                ]
              ],
            ),
          ),
          if (_isSearching) const LoadingOverlay(message: 'جاري البحث...'),
        ],
      ),
    );
  }

  InputDecoration _inputDeco(String hint) {
    return InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Colors.white54), filled: true, fillColor: Colors.white.withOpacity(0.1), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)));
  }
}