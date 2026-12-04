class SocialPostEntity {
  final int id;
  final String platform;
  final String? title;
  final String url;
  final DateTime publishedAt;

  const SocialPostEntity({
    required this.id,
    required this.platform,
    this.title,
    required this.url,
    required this.publishedAt,
  });
}
