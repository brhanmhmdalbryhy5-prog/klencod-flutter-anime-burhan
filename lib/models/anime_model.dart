class Anime {
  final int id;
  final String title;
  final String imageUrl;
  final double score;
  final int episodes;
  final String year;

  Anime({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.score,
    required this.episodes,
    required this.year,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    return Anime(
      id: json['mal_id'] ?? 0,
      title: json['title'] ?? 'غير معروف',
      imageUrl: json['images']?['jpg']?['large_image_url'] ?? '',
      score: (json['score'] ?? 0.0).toDouble(),
      episodes: json['episodes'] ?? 0,
      year: json['year']?.toString() ?? 'غير محدد',
    );
  }
}