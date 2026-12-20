class SuccessStoryEntity {
  final int id;
  final String title;
  final String? imageUrl;

  const SuccessStoryEntity({
    required this.id,
    required this.title,
    this.imageUrl,
  });
}
