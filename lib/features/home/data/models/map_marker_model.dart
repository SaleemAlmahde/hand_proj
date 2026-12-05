import 'package:hand_proj/features/home/domain/entities/map_marker_entity.dart';

class MapMarkerModel {
  final int id;
  final double latitude;
  final double longitude;

  const MapMarkerModel({
    required this.id,
    required this.latitude,
    required this.longitude,
  });

  factory MapMarkerModel.fromJson(Map<String, dynamic> json) {
    return MapMarkerModel(
      id: json['id'] as int,
      latitude: ((json['lat'] ?? json['latitude']) as num).toDouble(),
      longitude: ((json['lng'] ?? json['longitude']) as num).toDouble(),
    );
  }

  MapMarkerEntity toEntity() {
    return MapMarkerEntity(id: id, latitude: latitude, longitude: longitude);
  }
}
