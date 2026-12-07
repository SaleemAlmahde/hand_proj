import 'package:go_router/go_router.dart';
import 'package:hand_proj/features/home/domain/entities/map_marker_entity.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

class HomeMapCard extends StatelessWidget {
  final List<MapMarkerEntity> locations;
  const HomeMapCard({super.key, required this.locations});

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
              children: [
                _MapSlot(locations: locations),
                const _LocationsLabel(text: _label),
                Positioned.fill(
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(onTap: () => context.push('/home/map')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// مكان الخريطة. استبدل محتوى هذا الويدجيت بـ MapLibreMap لاحقاً.

class _MapSlot extends StatefulWidget {
  final List<MapMarkerEntity> locations;

  const _MapSlot({required this.locations});

  @override
  State<_MapSlot> createState() => _MapSlotState();
}

class _MapSlotState extends State<_MapSlot> {
  MapLibreMapController? _controller;

  Future<void> _addCircles() async {
    final controller = _controller;
    final locations = widget.locations;

    if (controller == null || locations.isEmpty) {
      return;
    }

    await controller.clearCircles();

    final circles = locations.map((location) {
      return CircleOptions(
        geometry: LatLng(location.latitude, location.longitude),
        circleRadius: 7,
        circleColor: '#00C3B4',
        circleStrokeWidth: 2,
        circleStrokeColor: '#FFFFFF',
      );
    }).toList();

    await controller.addCircles(circles);

    final latitudes = locations.map((e) => e.latitude).toList();
    final longitudes = locations.map((e) => e.longitude).toList();

    final south = latitudes.reduce((a, b) => a < b ? a : b);
    final north = latitudes.reduce((a, b) => a > b ? a : b);
    final west = longitudes.reduce((a, b) => a < b ? a : b);
    final east = longitudes.reduce((a, b) => a > b ? a : b);

    // إذا كانت جميع النقاط في الموقع نفسه
    if (south == north && west == east) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(south, west), 12),
      );
      return;
    }

    final bounds = LatLngBounds(
      southwest: LatLng(south, west),
      northeast: LatLng(north, east),
    );

    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        bounds,
        left: 25,
        top: 25,
        right: 25,
        bottom: 40,
      ),
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MapLibreMap(
      styleString: 'https://tiles.openfreemap.org/styles/liberty',
      initialCameraPosition: const CameraPosition(
        target: LatLng(34.7324, 36.7137),
        zoom: 11,
      ),
      onMapCreated: (controller) {
        _controller = controller;
      },
      onStyleLoadedCallback: _addCircles,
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
