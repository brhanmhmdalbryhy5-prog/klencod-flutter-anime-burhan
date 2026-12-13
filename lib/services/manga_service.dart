import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/manga_model.dart';

class MangaService {
  static const String baseUrl = 'https://api.mangadex.org';

  // 1. البحث عن مانجا (معدل لضمان النتائج)
  static Future<List<Manga>> searchManga(String query) async {
    try {
      // استخدام معاملات بحث أكثر دقة
      final url = Uri.parse(
        '$baseUrl/manga?title=$query&limit=10&includes[]=cover_art&hasAvailableChapters=true&order[relevance]=desc'
      );
      
      print('URL: $url'); // طباعة الرابط للتأكد منه
      final response = await http.get(url);

      // طباعة حالة الاستجابة (200 تعني نجاح)
      print('Status Code: ${response.statusCode}');
      // طباعة أول 200 حرف من الاستجابة لمعرفة شكل البيانات
      print('Response Body: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['data'] != null && data['data'] is List) {
          return (data['data'] as List).map((e) => Manga.fromMangaDexJson(e)).toList();
        }
      }
      return [];
    } catch (e) {
      print("خطأ في البحث: $e");
      return [];
    }
  }

  // ... بقية الدوال (getChaptersList, getChapterPages, fetchTopManga) تبقى كما هي
  static Future<List<Map<String, dynamic>>> getChaptersList(String mangaId) async {
    try {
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

  static Future<List<String>> getChapterPages(String chapterId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/at-home/server/$chapterId'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final String baseUrlImg = data['baseUrl'];
        final String hash = data['chapter']['hash'];
        final List<String> pageFilenames = (data['chapter']['data'] as List).cast<String>();
        return pageFilenames.map((filename) => '$baseUrlImg/data/$hash/$filename').toList();
      }
      return [];
    } catch (e) {
      print("خطأ في جلب الصور: $e");
      return [];
    }
  }

  static Future<List<Manga>> fetchTopManga() async {
    try {
      final response = await http.get(Uri.parse(
          '$baseUrl/manga?limit=20&includes[]=cover_art&order[followedCount]=desc&hasAvailableChapters=true'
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