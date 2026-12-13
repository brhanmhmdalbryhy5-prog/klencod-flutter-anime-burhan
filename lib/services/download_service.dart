import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'manga_service.dart'; // استيراد خدمة المانجا

class DownloadService {
  static Future<Directory> getMangaDirectory() async {
    final dir = await getApplicationDocumentsDirectory();
    final mangaDir = Directory('${dir.path}/MangaApp');
    if (!await mangaDir.exists()) await mangaDir.create(recursive: true);
    return mangaDir;
  }

  // دالة التنزيل المعدلة (تستقبل chapterId)
  static Future<void> downloadChapter({
    required String mangaName,
    required String chapterId,
    required String chapterNumber,
    required Function(int downloadedPages, int totalPages, int remainingSeconds) onProgress,
  }) async {
    final baseDir = await getMangaDirectory();
    final chapterDir = Directory('${baseDir.path}/$mangaName/Chapter_$chapterNumber');
    if (!await chapterDir.exists()) await chapterDir.create(recursive: true);

    // 1. جلب روابط الصور الحقيقية
    final List<String> imageUrls = await MangaService.getChapterPages(chapterId);
    if (imageUrls.isEmpty) throw Exception('لم يتم العثور على صور لهذا الفصل');

    final int totalPages = imageUrls.length;

    // 2. تنزيل الصور بالترتيب
    for (int i = 0; i < totalPages; i++) {
      final response = await http.get(Uri.parse(imageUrls[i]));
      // حفظ الصورة برقم الصفحة لضمان الترتيب
      final file = File('${chapterDir.path}/page_${(i + 1).toString().padLeft(3, '0')}.jpg');
      await file.writeAsBytes(response.bodyBytes);

      int remainingSeconds = (totalPages - (i + 1)) * 1; // تقدير الوقت
      onProgress(i + 1, totalPages, remainingSeconds);
    }
  }

  // ... (بقية الدوال الأخرى: convertChapterToPdf, getDownloadedMangaList, deleteChapter) تبقى كما هي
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

  static Future<void> deleteChapter(String mangaName, String chapterNum) async {
    final baseDir = await getMangaDirectory();
    final chapterDir = Directory('${baseDir.path}/$mangaName/Chapter_$chapterNum');
    if (await chapterDir.exists()) {
      await chapterDir.delete(recursive: true);
    }
  }
}