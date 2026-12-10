import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/anime_model.dart';

class ApiService {
  static const String baseUrl = 'https://api.jikan.moe/v4';

  static Future<List<Anime>> fetchTopAnime() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/top/anime?limit=20'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List).map((e) => Anime.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<Anime>> searchAnime(String query) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/anime?q=$query&limit=20'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['data'] as List).map((e) => Anime.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }
}