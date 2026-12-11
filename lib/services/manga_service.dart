import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/manga_model.dart';

class MangaService {
  static Future<List<Manga>> searchManga(String query) async {
    try {
      final response = await http.get(Uri.parse('https://api.jikan.moe/v4/manga?q=$query&limit=1'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List).map((e) => Manga.fromJson(e)).toList();
      }
      return [];
    } catch (e) { return []; }
  }

  static Future<List<Manga>> fetchTopManga() async {
    try {
      final response = await http.get(Uri.parse('https://api.jikan.moe/v4/top/manga?limit=20'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List).map((e) => Manga.fromJson(e)).toList();
      }
      return [];
    } catch (e) { return []; }
  }
}