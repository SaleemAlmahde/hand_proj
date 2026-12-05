class StoryCardEntity {
  final int id;
  final String? title;
  final String? imageUrl;

  const StoryCardEntity({
    required this.id,
    this.title,
    this.imageUrl,
  });
}
