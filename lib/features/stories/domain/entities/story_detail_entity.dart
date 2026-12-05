class StoryDetailEntity {
  final int id;
  final String? title;
  final String? imageUrl;
  final String? body;

  const StoryDetailEntity({
    required this.id,
    this.title,
    this.imageUrl,
    this.body,
  });
}
