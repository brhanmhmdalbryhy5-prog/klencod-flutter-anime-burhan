import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/manga_model.dart';

class MangaService {
  static const String baseUrl = 'api.mangadex.org';
  
  static const Map<String, String> headers = {
    'User-Agent': 'AnimeApp/1.0 (contact@example.com)',
    'Accept': 'application/json',
  };

  static Future<List<Manga>> searchManga(String query) async {
    try {
      // استخدام Uri.https لضمان ترميز اسم المانجا والمسافات بشكل صحيح
      final uri = Uri.https(baseUrl, '/manga', {
        'title': query.trim(),
        'limit': '10',
        'includes[]': 'cover_art',
      });

      final response = await http.get(uri, headers: headers);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['data'] != null && data['data'] is List) {
          return (data['data'] as List).map((e) => Manga.fromMangaDexJson(e)).toList();
        }
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> getChaptersList(String mangaId) async {
    try {
      final uri = Uri.https(baseUrl, '/manga/$mangaId/feed', {
        'translatedLanguage[]': 'en',
        'order[chapter]': 'asc',
        'limit': '500',
      });
      final response = await http.get(uri, headers: headers);
      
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
      return [];
    }
  }

  static Future<List<String>> getChapterPages(String chapterId) async {
    try {
      final uri = Uri.https(baseUrl, '/at-home/server/$chapterId');
      final response = await http.get(uri, headers: headers);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final String baseUrlImg = data['baseUrl'];
        final String hash = data['chapter']['hash'];
        final List<String> pageFilenames = (data['chapter']['data'] as List).cast<String>();
        return pageFilenames.map((filename) => '$baseUrlImg/data/$hash/$filename').toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<Manga>> fetchTopManga() async {
    try {
      final uri = Uri.https(baseUrl, '/manga', {
        'limit': '20',
        'includes[]': 'cover_art',
        'order[followedCount]': 'desc',
      });
      final response = await http.get(uri, headers: headers);
      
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