import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/manga_model.dart';

class MangaService {
  static const String baseUrl = 'https://api.mangadex.org';

  // 1. البحث عن مانجا
  static Future<List<Manga>> searchManga(String query) async {
    try {
      final response = await http.get(Uri.parse(
          '$baseUrl/manga?title=$query&limit=5&includes[]=cover_art'
      ));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List).map((e) => Manga.fromMangaDexJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("خطأ في البحث: $e");
      return [];
    }
  }

  // 2. جلب معرفات الفصول مرتبة تصاعدياً (من الفصل 1 إلى الأخير)
  static Future<List<Map<String, dynamic>>> getChaptersList(String mangaId) async {
    try {
      // order[chapter]=asc يضمن الترتيب الصحيح دون خلط
      final response = await http.get(Uri.parse(
          '$baseUrl/manga/$mangaId/feed?translatedLanguage[]=en&order[chapter]=asc&limit=500'
      ));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List<Map<String, dynamic>> chapters = [];
        for (var chapter in data['data']) {
          chapters.add({
            'id': chapter['id'],
            'chapter_number': chapter['attributes']?['chapter']?.toString() ?? '0',
            'title': chapter['attributes']?['title'] ?? '',
          });
        }
        return chapters;
      }
      return [];
    } catch (e) {
      print("خطأ في جلب الفصول: $e");
      return [];
    }
  }

  // 3. جلب روابط الصور الحقيقية لفصل معين
  static Future<List<String>> getChapterPages(String chapterId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/at-home/server/$chapterId'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final String baseUrlImg = data['baseUrl'];
        final String hash = data['chapter']['hash'];
        final List<String> pageFilenames = (data['chapter']['data'] as List).cast<String>();

        // بناء روابط الصور الكاملة
        return pageFilenames.map((filename) => '$baseUrlImg/data/$hash/$filename').toList();
      }
      return [];
    } catch (e) {
      print("خطأ في جلب الصور: $e");
      return [];
    }
  }

  // 4. جلب أفضل 20 مانجا (للنافذة الذكية)
  static Future<List<Manga>> fetchTopManga() async {
    try {
      final response = await http.get(Uri.parse(
          '$baseUrl/manga?limit=20&includes[]=cover_art&order[followedCount]=desc'
      ));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List).map((e) => Manga.fromMangaDexJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}