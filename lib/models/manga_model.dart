class Manga {
  final String title;
  final String imageUrl;
  final int totalChapters;
  final double score;

  Manga({required this.title, required this.imageUrl, required this.totalChapters, required this.score});

  factory Manga.fromJson(Map<String, dynamic> json) {
    return Manga(
      title: json['title'] ?? 'غير معروف',
      imageUrl: json['images']?['jpg']?['large_image_url'] ?? '',
      totalChapters: json['chapters'] ?? 0,
      score: (json['score'] ?? 0.0).toDouble(),
    );
  }
}