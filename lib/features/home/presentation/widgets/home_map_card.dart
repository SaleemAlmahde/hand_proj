import 'package:go_router/go_router.dart';
import 'package:hand_proj/features/home/domain/entities/map_marker_entity.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

class HomeMapCard extends StatelessWidget {
  final List<MapMarkerEntity> locations;
  const HomeMapCard({super.key, required this.locations});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colors.surface, width: 2),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.10),
              blurRadius: 18,
              offset: const Offset(0, 8),
              spreadRadius: -4,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 165,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _MapSlot(locations: locations),
                _LocationsLabel(text: l10n.workLocations),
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
        circleColor: '#167279',
        circleStrokeWidth: 2.5,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Positioned(
      left: 12,
      bottom: 12,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.surface.withValues(alpha: 0.94),
          shape: const StadiumBorder(),
          shadows: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.14),
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: -2,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.map_outlined,
                size: 16,
                color: colors.primary,
              ),
              const SizedBox(width: 6),
              Text(
                text,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
