import 'package:go_router/go_router.dart';
import 'package:hand_proj/features/home/domain/entities/map_marker_entity.dart';
import 'package:hand_proj/core/widgets/map_pin_painter.dart'; // عدّل المسار حسب مكان الملف عندك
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
                IgnorePointer(
                  child: _MapSlot(locations: locations),
                ),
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
  bool _styleLoaded = false;

  static const double _cardPinSize = 0.70;

  @override
  void didUpdateWidget(covariant _MapSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_styleLoaded && oldWidget.locations != widget.locations) {
      _addMarkers();
    }
  }

  Future<void> _onStyleLoaded() async {
    final controller = _controller;
    if (controller == null) return;

    await controller.addImage(
      MapPinIcons.defaultId,
      await MapPinIcons.defaultPin(),
    );
    await controller.setSymbolIconAllowOverlap(true);
    await controller.setSymbolIconIgnorePlacement(true);

    if (!mounted) return;
    _styleLoaded = true;
    await _addMarkers();
  }

  Future<void> _addMarkers() async {
    final controller = _controller;
    final locations = widget.locations;

    if (controller == null) return;

    await controller.clearSymbols();
    if (locations.isEmpty || !mounted) return;

    final symbols = locations.map((location) {
      return SymbolOptions(
        geometry: LatLng(location.latitude, location.longitude),
        iconImage: MapPinIcons.defaultId,
        iconSize: _cardPinSize,
        iconAnchor: 'bottom',
      );
    }).toList();

    await controller.addSymbols(symbols);
    if (!mounted) return;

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
        left: 28,
        top: 44,
        right: 28,
        bottom: 44,
      ),
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MapLibreMap(
      styleString: 'assets/map/hihfad_map_style.json',
      initialCameraPosition: const CameraPosition(
        target: LatLng(34.7324, 36.7137),
        zoom: 11,
      ),
      compassEnabled: false,
      scrollGesturesEnabled: false,
      zoomGesturesEnabled: false,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      doubleClickZoomEnabled: false,
      onMapCreated: (controller) {
        _controller = controller;
      },
      onStyleLoadedCallback: _onStyleLoaded,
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
