import 'package:material_ui/material_ui.dart';

class HomeMapCard extends StatelessWidget {
  const HomeMapCard({super.key});

  static const Color primary = Color(0xFF0E7C86);
  static const String _label = 'مواقع العمل';

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 130,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: const [
                _MapSlot(),
                _LocationsLabel(text: _label),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// مكان الخريطة. استبدل محتوى هذا الويدجيت بـ MapLibreMap لاحقاً.
class _MapSlot extends StatelessWidget {
  const _MapSlot();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8ECEB),
      alignment: Alignment.center,
      child: const Icon(
        Icons.map_outlined,
        size: 40,
        color: Color(0xFFB0BAB8),
      ),
    );
  }
}

class _LocationsLabel extends StatelessWidget {
  final String text;

  const _LocationsLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 10,
      bottom: 10,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: HomeMapCard.primary,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}