class FeedItem {
  final String id;
  final String imageUrl;
  final List<String>? images;
  final String title;
  final String subtitle;
  final int score;
  final String views;
  final String likes;
  final double aspectRatio;
  final String? author;
  final String? avatar;

  FeedItem({
    required this.id,
    required this.imageUrl,
    this.images,
    required this.title,
    required this.subtitle,
    required this.score,
    required this.views,
    required this.likes,
    required this.aspectRatio,
    this.author,
    this.avatar,
  });
}
