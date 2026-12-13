import 'package:flutter/material.dart';
import '../../services/download_service.dart';
import 'chapter_reader_screen.dart';
import 'package:open_filex/open_filex.dart';

class DownloadedMangaScreen extends StatefulWidget {
  const DownloadedMangaScreen({super.key});
  @override
  State<DownloadedMangaScreen> createState() => _DownloadedMangaScreenState();
}

class _DownloadedMangaScreenState extends State<DownloadedMangaScreen> {
  List<Map<String, dynamic>> _mangas = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final data = await DownloadService.getDownloadedMangaList();
    setState(() { _mangas = data; _loading = false; });
  }

  Future<void> _convertToPdf(String mangaName, String chapter) async {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('جاري التحويل لـ PDF...')));
    final path = await DownloadService.convertChapterToPdf(mangaName, 'Chapter_$chapter');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم الحفظ في: $path')));
    OpenFilex.open(path);
  }

  Future<void> _deleteChapter(String mangaName, String chapter) async {
    // نافذة تأكيد الحذف
    bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text('حذف الفصل', style: TextStyle(color: Colors.white)),
        content: Text('هل أنت متأكد من حذف الفصل $chapter من $mangaName؟', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('حذف', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );

    if (confirm == true) {
      await DownloadService.deleteChapter(mangaName, chapter);
      _load(); // تحديث القائمة بعد الحذف
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حذف الفصل بنجاح')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(title: const Text('المانجات المنزلة', style: TextStyle(color: Colors.white)), backgroundColor: Colors.transparent, iconTheme: const IconThemeData(color: Colors.white)),
      body: _loading 
        ? const Center(child: CircularProgressIndicator(color: Colors.greenAccent)) 
        : _mangas.isEmpty 
          ? const Center(child: Text('لا توجد مانجات منزلة حتى الآن', style: TextStyle(color: Colors.white54)))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: _mangas.length,
              itemBuilder: (context, index) {
                final m = _mangas[index];
                return ExpansionTile(
                  title: Text(m['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  iconColor: Colors.greenAccent,
                  collapsedIconColor: Colors.white,
                  children: (m['chapters'] as List<String>).map((chapter) {
                    return ListTile(
                      title: Text('الفصل $chapter', style: const TextStyle(color: Colors.cyanAccent)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // زر القراءة
                          IconButton(
                            icon: const Icon(Icons.menu_book, color: Colors.green), 
                            tooltip: 'قراءة',
                            onPressed: () {
                              Navigator.push(context, MaterialPageRoute(builder: (context) => ChapterReaderScreen(mangaName: m['name'], chapter: chapter)));
                            }
                          ),
                          // زر التحويل لـ PDF
                          IconButton(
                            icon: const Icon(Icons.picture_as_pdf, color: Colors.redAccent), 
                            tooltip: 'تحويل لـ PDF',
                            onPressed: () => _convertToPdf(m['name'], chapter)
                          ),
                          // زر الحذف الجديد
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.white54), 
                            tooltip: 'حذف',
                            onPressed: () => _deleteChapter(m['name'], chapter)
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                );
              },
            ),
    );
  }
}