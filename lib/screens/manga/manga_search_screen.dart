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
          const SnackBar(content: Text('لم يتم العثور على نتائج. اكتب الاسم بالإنجليزية.'))
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  Future<void> _download() async {
    if (_result == null || _chapterController.text.isEmpty) return;
    setState(() { _isDownloading = true; _downloadedPages = 0; _totalPages = 0; });
    
    try {
      final chapters = await MangaService.getChaptersList(_result!.id);
      final chapterNum = _chapterController.text;
      final chapterData = chapters.firstWhere(
        (c) => c['chapter_number'] == chapterNum,
        orElse: () => throw Exception('الفصل $chapterNum غير متوفر'),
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تنزيل الفصل بنجاح!')));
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // حقول الإدخال
                TextField(
                  controller: _nameController, 
                  style: const TextStyle(color: Colors.white), 
                  decoration: _inputDeco('اسم المانجا (Berserk)...')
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
                const SizedBox(height: 25),

                // نافذة النتائج (كما في رسمتك)
                if (_result != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    decoration: const BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
                    ),
                    child: const Text('النتائج', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white10, 
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(15)), 
                      border: Border.all(color: Colors.white24)
                    ),
                    child: Row(
                      children: [
                        // صورة المانجا
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CachedNetworkImage(
                            imageUrl: _result!.imageUrl, 
                            width: 100, height: 140, fit: BoxFit.cover,
                            errorWidget: (context, url, error) => const Icon(Icons.broken_image, color: Colors.white54, size: 50),
                          ),
                        ),
                        const SizedBox(width: 15),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // اسم المانجا
                              Text(_result!.title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 10),
                              // رقم الفصل الذي تم العثور عليه
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(color: Colors.cyanAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(5), border: Border.all(color: Colors.cyanAccent)),
                                child: Text('الفصل: ${_chapterController.text}', style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold)),
                              ),
                              const SizedBox(height: 15),
                              // زر التنزيل
                              ElevatedButton.icon(
                                onPressed: _isDownloading ? null : _download, 
                                icon: const Icon(Icons.download, color: Colors.white), 
                                label: const Text('تنزيل', style: TextStyle(color: Colors.white)), 
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 40))
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ],

                // شاشة التحميل الذكية (كما في رسمتك)
                if (_isDownloading) ...[
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.black, 
                      border: Border.all(color: Colors.yellow, width: 2), 
                      borderRadius: BorderRadius.circular(10)
                    ),
                    child: Column(
                      children: [
                        const Text('شاشة ذكية تحسب تقدم تنزيل الفصل', style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            // مربع عدد الصفحات
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                                child: Column(
                                  children: [
                                    const Text('عدد الصفحات', style: TextStyle(color: Colors.black, fontSize: 12)),
                                    const SizedBox(height: 5),
                                    Text(
                                      _totalPages == 0 ? '...' : '$_downloadedPages | $_totalPages', 
                                      style: const TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold)
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // مربع الوقت المتبقي
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.purple, borderRadius: BorderRadius.circular(10)),
                                child: Column(
                                  children: [
                                    const Text('الوقت المتبقي', style: TextStyle(color: Colors.white, fontSize: 12)),
                                    const SizedBox(height: 5),
                                    Text(
                                      _totalPages == 0 ? 'جاري...' : '$_remainingSeconds ثانية', 
                                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        // شريط التقدم
                        Row(
                          children: [
                            const Text('شريط تحميل', style: TextStyle(color: Colors.white)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: LinearProgressIndicator(
                                value: _totalPages == 0 ? null : _downloadedPages / _totalPages, 
                                backgroundColor: Colors.white24, 
                                color: Colors.green, 
                                minHeight: 15
                              ),
                            ),
                          ],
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
    );
  }
}