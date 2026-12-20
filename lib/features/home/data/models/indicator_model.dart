import 'package:hand_proj/features/home/domain/entities/indicator_entity.dart';

class IndicatorModel {
  final int id;
  final String? label;
  final String? value;

  const IndicatorModel({
    required this.id,
    this.label,
    required this.value,
  });

  factory IndicatorModel.fromJson(Map<String, dynamic> json) {
    return IndicatorModel(
      id: json['id'] as int,
      label: json['label'] as String?,
      value: json['value']?.toString(),
    );
  }

  IndicatorEntity toEntity() {
    return IndicatorEntity(
      id: id,
      label: label,
      value: value,
    );
  }
}
