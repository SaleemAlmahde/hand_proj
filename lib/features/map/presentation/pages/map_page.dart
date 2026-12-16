import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/page_app_bar.dart';
import 'package:hand_proj/features/map/domain/entities/project_location_entity.dart';
import 'package:hand_proj/features/map/presentation/widgets/map_location_sheet.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/map_providers.dart';

class MapPage extends ConsumerWidget {
  const MapPage({super.key, this.targetLocationId, this.targetProjectId});

  final int? targetLocationId;
  final int? targetProjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationsAsync = ref.watch(mapLocationsProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: SubPageAppBar(title: l10n.map, floating: true),
      body: Column(
        children: [
          Expanded(
            child: locationsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text('Error: $error')),
              data: (locations) {
                return _LocationsMap(
                  locations: locations,
                  targetLocationId: targetLocationId,
                  targetProjectId: targetProjectId,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationsMap extends StatefulWidget {
  final List<ProjectLocationEntity> locations;
  final int? targetLocationId;
  final int? targetProjectId;

  const _LocationsMap({
    required this.locations,
    this.targetLocationId,
    this.targetProjectId,
  });

  @override
  State<_LocationsMap> createState() => _LocationsMapState();
}

class _LocationsMapState extends State<_LocationsMap> {
  MapLibreMapController? _mapController;

  ProjectLocationEntity? _selectedLocation;

  static const String _mapStyle =
      'https://tiles.openfreemap.org/styles/liberty';

  void _onMapCreated(MapLibreMapController controller) {
    _mapController = controller;
    controller.onCircleTapped.add(_onCircleTapped);
  }

  @override
  void dispose() {
    _mapController?.onCircleTapped.remove(_onCircleTapped);
    super.dispose();
  }

  Future<void> _onStyleLoaded() async {
    await _addMarkers();
  }

  Future<void> _addMarkers() async {
    final controller = _mapController;

    if (controller == null || widget.locations.isEmpty) return;

    final locations = widget.locations;

    final circleOptions = locations.map((location) {
      return CircleOptions(
        geometry: LatLng(location.latitude, location.longitude),
        circleRadius: 7,
        circleColor: '#00C3B4',
        circleStrokeWidth: 2,
        circleStrokeColor: '#FFFFFF',
      );
    }).toList();

    final circleData = locations.map((location) {
      return <String, dynamic>{'locationId': location.id};
    }).toList();

    await controller.addCircles(circleOptions, circleData);

    // هل تم فتح الخريطة لاستهداف موقع معين؟
    ProjectLocationEntity? targetLocation;

    if (widget.targetLocationId != null && widget.targetProjectId != null) {
      for (final location in locations) {
        if (location.id == widget.targetLocationId &&
            location.project.id == widget.targetProjectId) {
          targetLocation = location;
          break;
        }
      }
    }

    // إذا وجدنا الموقع المطلوب
    final selectedTarget = targetLocation;

    if (selectedTarget != null) {
      // إظهار بطاقة تفاصيل الموقع
      if (mounted) {
        setState(() {
          _selectedLocation = selectedTarget;
        });
      }

      // تكبير الخريطة والانتقال إلى الموقع
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(selectedTarget.latitude, selectedTarget.longitude),
          18,
        ),
      );
    } else {
      // السلوك الطبيعي عند فتح الخريطة دون تحديد موقع
      await _fitCameraToMarkers();
    }
  }

  Future<void> _fitCameraToMarkers() async {
    final controller = _mapController;
    final locations = widget.locations;

    if (controller == null || locations.isEmpty) return;

    if (locations.length == 1) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(locations.first.latitude, locations.first.longitude),
          12,
        ),
      );
      return;
    }

    double minLat = locations.first.latitude;
    double maxLat = locations.first.latitude;
    double minLng = locations.first.longitude;
    double maxLng = locations.first.longitude;

    for (final location in locations) {
      if (location.latitude < minLat) minLat = location.latitude;
      if (location.latitude > maxLat) maxLat = location.latitude;
      if (location.longitude < minLng) minLng = location.longitude;
      if (location.longitude > maxLng) maxLng = location.longitude;
    }

    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        left: 50,
        top: 50,
        right: 50,
        bottom: 50,
      ),
    );
  }

  void _onCircleTapped(Circle circle) {
    final locationId = circle.data?['locationId'] as int?;

    if (locationId == null) return;

    for (final location in widget.locations) {
      if (location.id == locationId) {
        setState(() => _selectedLocation = location);
        return;
      }
    }
  }

  void _clearSelection() {
    if (_selectedLocation != null) {
      setState(() => _selectedLocation = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedLocation;

    return Stack(
      children: [
        MapLibreMap(
          styleString: _mapStyle,
          initialCameraPosition: const CameraPosition(
            target: LatLng(34.7324, 36.7137),
            zoom: 10,
          ),
          onMapCreated: _onMapCreated,
          onStyleLoadedCallback: _onStyleLoaded,
          onMapClick: (point, latLng) => _clearSelection(),
        ),

        if (selected != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: SafeArea(
              child: MapLocationSheet(
                locationName: selected.name ?? 'موقع غير محدد',
                projectName: selected.project.title ?? 'مشروع بدون اسم',
                projectId: selected.project.id,
                onViewProject: (projectId) =>
                    context.push('/projects/details/$projectId'),
              ),
            ),
          ),
      ],
    );
  }
}
