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
  int _totalPages = 0; 
  int _remainingSeconds = 0;

  // دالة البحث المحدثة
  Future<void> _search() async {
    if (_nameController.text.isEmpty) return;
    
    setState(() => _isSearching = true);
    
    try {
      final results = await MangaService.searchManga(_nameController.text);
      setState(() {
        _result = results.isNotEmpty ? results.first : null;
      });
      
      if (results.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('لم يتم العثور على نتائج. تأكد من كتابة الاسم بالإنجليزية (مثل: Berserk)'))
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء البحث: $e'))
      );
    } finally {
      // إغلاق شاشة التحميل دائماً حتى لو حدث خطأ
      if (mounted) setState(() => _isSearching = false);
    }
  }

  // دالة التنزيل
  Future<void> _download() async {
    if (_result == null || _chapterController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى كتابة رقم الفصل أولاً')));
      return;
    }
    
    setState(() { 
      _isDownloading = true; 
      _downloadedPages = 0; 
      _totalPages = 0;
    });
    
    try {
      final chapters = await MangaService.getChaptersList(_result!.id);
      final chapterNum = _chapterController.text;
      
      final chapterData = chapters.firstWhere(
        (c) => c['chapter_number'] == chapterNum,
        orElse: () => throw Exception('الفصل $chapterNum غير موجود أو غير متوفر باللغة الإنجليزية'),
      );

      await DownloadService.downloadChapter(
        mangaName: _result!.title,
        chapterId: chapterData['id'],
        chapterNumber: chapterNum,
        onProgress: (downloaded, total, remaining) {
          setState(() {
            _downloadedPages = downloaded;
            _totalPages = total;
            _remainingSeconds = remaining;
          });
        }
      );
      
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تنزيل الفصل بنجاح! يمكنك قراءته دون إنترنت.')));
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
      appBar: AppBar(
        title: const Text('جلب وتنزيل المانجا', style: TextStyle(color: Colors.white)), 
        backgroundColor: Colors.transparent, 
        iconTheme: const IconThemeData(color: Colors.white)
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _nameController, 
                  style: const TextStyle(color: Colors.white), 
                  decoration: _inputDeco('اسم المانجا بالإنجليزية (مثل: Berserk)...')
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _chapterController, 
                  keyboardType: TextInputType.number, 
                  style: const TextStyle(color: Colors.white), 
                  decoration: _inputDeco('رقم الفصل...')
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: _isSearching ? null : _search, 
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, minimumSize: const Size(double.infinity, 50)), 
                  child: const Text('بحث', style: TextStyle(fontSize: 18))
                ),
                const SizedBox(height: 20),
                
                if (_result != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white10, 
                      borderRadius: BorderRadius.circular(15), 
                      border: Border.all(color: Colors.cyanAccent)
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: _result!.imageUrl, 
                            width: 100, 
                            height: 140, 
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.white54, size: 50),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_result!.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 5),
                              const Text('المصدر: MangaDex', style: TextStyle(color: Colors.white54, fontSize: 12)),
                              const SizedBox(height: 15),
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
                    decoration: BoxDecoration(
                      color: Colors.black, 
                      border: Border.all(color: Colors.green), 
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Column(
                      children: [
                        Text(
                          _totalPages == 0 
                            ? 'جاري جلب بيانات الفصل...' 
                            : 'تم تنزيل: $_downloadedPages / $_totalPages صفحة', 
                          style: const TextStyle(color: Colors.white)
                        ),
                        const SizedBox(height: 10),
                        LinearProgressIndicator(
                          value: _totalPages == 0 ? null : _downloadedPages / _totalPages, 
                          backgroundColor: Colors.white24, 
                          color: Colors.green, 
                          minHeight: 10
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _totalPages == 0 
                            ? 'الرجاء الانتظار...' 
                            : 'الوقت المتبقي: $_remainingSeconds ثانية', 
                          style: const TextStyle(color: Colors.yellowAccent)
                        ),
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
    return InputDecoration(
      hintText: hint, 
      hintStyle: const TextStyle(color: Colors.white54), 
      filled: true, 
      fillColor: Colors.white.withOpacity(0.1), 
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.blueAccent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.cyanAccent, width: 2),
      ),
    );
  }
}