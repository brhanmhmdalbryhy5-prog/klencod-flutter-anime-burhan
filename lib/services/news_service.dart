class NewsService {
  static Future<String?> fetchLatestNewsTitle() async {
    await Future.delayed(const Duration(seconds: 2));
    return "خبر جديد: أنمي One Piece متاح الآن!";
  }
}