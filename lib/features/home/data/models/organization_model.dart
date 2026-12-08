import '../../../../core/network/api_endpoints.dart';
import 'package:hand_proj/features/home/domain/entities/organization_entity.dart';

class OrganizationModel {
  final String? about;
  final String? heroImageUrl;

  const OrganizationModel({this.about, this.heroImageUrl});

  factory OrganizationModel.fromJson(Map<String, dynamic> json) {
    return OrganizationModel(
      about: json['about'] as String?,
      heroImageUrl: ApiEndpoints.resolveUrl(
        (json['hero_image_url'] ?? json['heroImageUrl']) as String?,
      ),
    );
  }

  OrganizationEntity toEntity() {
    return OrganizationEntity(about: about, heroImageUrl: heroImageUrl);
  }
}
