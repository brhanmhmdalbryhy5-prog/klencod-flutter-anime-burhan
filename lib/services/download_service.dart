import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class DownloadService {
  // 1. الحصول على مجلد التطبيق
  static Future<Directory> getMangaDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final mangaDir = Directory('${dir.path}/MangaApp');
    if (!await mangaDir.exists()) await mangaDir.create(recursive: true);
    return mangaDir;
  }

  // 2. تنزيل الفصل
  static Future<void> downloadChapter({
    required String mangaName,
    required int chapterNum,
    required int totalPages,
    required Function(int downloadedPages, int remainingSeconds) onProgress,
  }) async {
    final baseDir = await getMangaDirectory();
    final chapterDir = Directory('${baseDir.path}/$mangaName/Chapter_$chapterNum');
    if (!await chapterDir.exists()) await chapterDir.create(recursive: true);

    for (int i = 1; i <= totalPages; i++) {
      // رابط صورة تجريبي (يمكنك استبداله برابط مانجا حقيقي لاحقاً)
      final imageUrl = 'https://picsum.photos/800/1200?random=$i';
      final response = await http.get(Uri.parse(imageUrl));
      
      final file = File('${chapterDir.path}/page_$i.jpg');
      await file.writeAsBytes(response.bodyBytes);

      // محاكاة الوقت المتبقي
      await Future.delayed(const Duration(milliseconds: 500)); 
      int remainingPages = totalPages - i;
      int remainingSeconds = remainingPages * 1; 
      onProgress(i, remainingSeconds);
    }
  }

  // 3. تحويل الفصل إلى PDF
  static Future<String> convertChapterToPdf(String mangaName, String chapterName) async {
    final baseDir = await getMangaDirectory();
    final chapterDir = Directory('${baseDir.path}/$mangaName/$chapterName');
    final pdf = pw.Document();

    final files = chapterDir.listSync().whereType<File>().where((f) => f.path.endsWith('.jpg')).toList();
    files.sort((a, b) => a.path.compareTo(b.path)); 

    for (var file in files) {
      final image = pw.MemoryImage(file.readAsBytesSync());
      pdf.addPage(pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) => pw.Center(child: pw.Image(image)),
      ));
    }

    final pdfFile = File('${chapterDir.path}/$chapterName.pdf');
    await pdfFile.writeAsBytes(await pdf.save());
    return pdfFile.path;
  }

  // 4. جلب قائمة المانجات المحملة
  static Future<List<Map<String, dynamic>>> getDownloadedMangaList() async {
    final baseDir = await getMangaDirectory();
    final List<Map<String, dynamic>> result = [];
    
    await for (var entity in baseDir.list()) {
      if (entity is Directory) {
        final mangaName = entity.path.split('/').last;
        final chapters = await entity.list().where((e) => e is Directory).map((e) => e.path.split('/').last.replaceAll('Chapter_', '')).toList();
        if (chapters.isNotEmpty) {
          result.add({'name': mangaName, 'chapters': chapters});
        }
      }
    }
    return result;
  }

  // 5. حذف فصل (الميزة الجديدة)
  static Future<void> deleteChapter(String mangaName, String chapterNum) async {
    final baseDir = await getMangaDirectory();
    final chapterDir = Directory('${baseDir.path}/$mangaName/Chapter_$chapterNum');
    if (await chapterDir.exists()) {
      await chapterDir.delete(recursive: true);
    }
  }
}