import 'package:material_ui/material_ui.dart';

class MapLocationSheet extends StatelessWidget {
  final String locationName;
  final String projectName;
  final int projectId;
  final ValueChanged<int>? onViewProject;

  const MapLocationSheet({
    super.key,
    required this.locationName,
    required this.projectName,
    required this.projectId,
    this.onViewProject,
  });

  static const Color primary = Color(0xFF0E6B7C);
  static const Color titleColor = Color(0xFF1F2D3D);
  static const Color subtitleColor = Color(0xFF3B4756);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              locationName,
              style: const TextStyle(
                color: titleColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              projectName,
              style: const TextStyle(
                color: subtitleColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton(
                onPressed: onViewProject == null
                    ? null
                    : () => onViewProject!(projectId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: primary,
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('عرض المشروع'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
