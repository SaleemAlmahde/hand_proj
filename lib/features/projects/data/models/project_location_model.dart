import '../../domain/entities/project_location_entity.dart';

class ProjectLocationModel {
  final int id;
  final String? name;
  final double lat;
  final double lng;

  const ProjectLocationModel({
    required this.id,
    this.name,
    required this.lat,
    required this.lng,
  });

  factory ProjectLocationModel.fromJson(Map<String, dynamic> json) {
    return ProjectLocationModel(
      id: json['id'] as int,
      name: json['name'] as String?,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  ProjectLocationEntity toEntity() {
    return ProjectLocationEntity(
      id: id,
      name: name,
      lat: lat,
      lng: lng,
    );
  }
}
