class ProjectLocationEntity {
  final int id;
  final String? name;
  final double lat;
  final double lng;

  const ProjectLocationEntity({
    required this.id,
    this.name,
    required this.lat,
    required this.lng,
  });
}
