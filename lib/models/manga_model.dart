class Manga {
  final String id;
  final String title;
  final String imageUrl;
  final int totalChapters;
  final double score;

  Manga({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.totalChapters,
    required this.score,
  });

  // تحديث دالة التحويل لتناسب بيانات MangaDex
  factory Manga.fromMangaDexJson(Map<String, dynamic> json) {
    String title = 'غير معروف';
    if (json['attributes']?['title'] != null && (json['attributes']['title'] as Map).isNotEmpty) {
      title = (json['attributes']['title'] as Map).values.first.toString();
    }

    String coverUrl = '';
    if (json['relationships'] != null) {
      final coverRel = (json['relationships'] as List).firstWhere(
        (rel) => rel['type'] == 'cover_art',
        orElse: () => null,
      );
      if (coverRel != null && coverRel['attributes'] != null) {
        final fileName = coverRel['attributes']['fileName'];
        coverUrl = 'https://uploads.mangadex.org/covers/${json['id']}/$fileName';
      }
    }

    return Manga(
      id: json['id'] ?? '',
      title: title,
      imageUrl: coverUrl,
      totalChapters: 0, // سنحصل عليه من طلب الفصول لاحقاً
      score: 0.0,
    );
  }
}