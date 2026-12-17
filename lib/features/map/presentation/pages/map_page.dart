import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/map_pin_painter.dart';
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
              error: (error, stackTrace) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(l10n.mapLoadError, textAlign: TextAlign.center),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(mapLocationsProvider),
                        child: Text(l10n.tryAgain),
                      ),
                    ],
                  ),
                ),
              ),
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
  final Map<int, Symbol> _symbolsByLocationId = {};

  ProjectLocationEntity? _selectedLocation;
  int _selectionRequestId = 0;
  bool _styleLoaded = false;

  static const String _mapStyle = 'assets/map/hihfad_map_style.json';
  static const double _defaultPinSize = 0.85;
  static const double _selectedPinSize = 1.05;
  static const double _locationFocusZoom = 16.0;

  @override
  void didUpdateWidget(covariant _LocationsMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_styleLoaded && oldWidget.locations != widget.locations) {
      _addMarkers();
    }
  }

  void _onMapCreated(MapLibreMapController controller) {
    _mapController = controller;
    controller.onSymbolTapped.add(_onSymbolTapped);
  }

  @override
  void dispose() {
    _mapController?.onSymbolTapped.remove(_onSymbolTapped);
    super.dispose();
  }

  Future<void> _onStyleLoaded() async {
    final controller = _mapController;
    if (controller == null) return;

    await controller.addImage(
      MapPinIcons.defaultId,
      await MapPinIcons.defaultPin(),
    );
    await controller.addImage(
      MapPinIcons.selectedId,
      await MapPinIcons.selectedPin(),
    );
    await controller.setSymbolIconAllowOverlap(true);
    await controller.setSymbolIconIgnorePlacement(true);

    if (!mounted) return;
    _styleLoaded = true;
    await _addMarkers();
  }

  Future<void> _addMarkers() async {
    final controller = _mapController;
    if (controller == null) return;

    final locations = widget.locations;

    await controller.clearSymbols();
    _symbolsByLocationId.clear();

    if (locations.isEmpty) {
      if (mounted && _selectedLocation != null) {
        setState(() => _selectedLocation = null);
      }
      return;
    }

    final symbolOptions = locations.map((location) {
      return SymbolOptions(
        geometry: LatLng(location.latitude, location.longitude),
        iconImage: MapPinIcons.defaultId,
        iconSize: _defaultPinSize,
        iconAnchor: 'bottom',
      );
    }).toList();

    final symbolData = locations.map((location) {
      return <String, dynamic>{'locationId': location.id};
    }).toList();

    final addedSymbols = await controller.addSymbols(symbolOptions, symbolData);
    if (!mounted) return;

    for (var i = 0; i < addedSymbols.length && i < locations.length; i++) {
      _symbolsByLocationId[locations[i].id] = addedSymbols[i];
    }

    // هل تم فتح الخريطة لاستهداف موقع معين من تفاصيل المشروع؟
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

    final selectedTarget = targetLocation;

    if (selectedTarget != null) {
      await _selectLocation(selectedTarget);
      await _zoomToLocation(selectedTarget);
    } else {
      if (mounted && _selectedLocation != null) {
        setState(() => _selectedLocation = null);
      }
      await _fitCameraToMarkers();
    }
  }

  Future<void> _selectLocation(ProjectLocationEntity? next) async {
    final controller = _mapController;
    final previous = _selectedLocation;

    if (controller != null && previous != null && previous.id != next?.id) {
      final prevSymbol = _symbolsByLocationId[previous.id];
      if (prevSymbol != null) {
        await controller.updateSymbol(
          prevSymbol,
          const SymbolOptions(
            iconImage: MapPinIcons.defaultId,
            iconSize: _defaultPinSize,
          ),
        );
      }
    }

    if (controller != null && next != null) {
      final nextSymbol = _symbolsByLocationId[next.id];
      if (nextSymbol != null) {
        await controller.updateSymbol(
          nextSymbol,
          const SymbolOptions(
            iconImage: MapPinIcons.selectedId,
            iconSize: _selectedPinSize,
          ),
        );
      }
    }

    if (mounted) {
      setState(() => _selectedLocation = next);
    }
  }

  /// زوم قريب للموقع المحدّد (عند القدوم من المشروع أو زر البوتم شيت)
  Future<void> _zoomToLocation(ProjectLocationEntity location) async {
    final controller = _mapController;
    if (controller == null) return;

    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(location.latitude, location.longitude),
        _locationFocusZoom,
      ),
      duration: const Duration(milliseconds: 600),
    );
  }

  /// تحريك ناعم للدبوس عند الضغط عليه مع الحفاظ على مستوى الزوم الحالي
  Future<void> _panToLocation(ProjectLocationEntity location) async {
    final controller = _mapController;
    if (controller == null) return;

    await controller.animateCamera(
      CameraUpdate.newLatLng(LatLng(location.latitude, location.longitude)),
      duration: const Duration(milliseconds: 400),
    );
  }

  /// ترسيت عام يعرض جميع مواقع العمل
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
        duration: const Duration(milliseconds: 600),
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

    if (minLat == maxLat && minLng == maxLng) {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(minLat, minLng), 12),
        duration: const Duration(milliseconds: 600),
      );
      return;
    }

    await controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        left: 50,
        top: 110,
        right: 50,
        bottom: _selectedLocation != null ? 210 : 60,
      ),
      duration: const Duration(milliseconds: 600),
    );
  }

  void _onSymbolTapped(Symbol symbol) {
    final locationId = symbol.data?['locationId'] as int?;
    if (locationId == null) return;

    for (final location in widget.locations) {
      if (location.id == locationId) {
        _handleLocationTap(location);
        return;
      }
    }
  }

  Future<void> _handleLocationTap(ProjectLocationEntity location) async {
    final requestId = ++_selectionRequestId;
    await _selectLocation(location);
    if (!mounted || requestId != _selectionRequestId) return;
    await _panToLocation(location);
  }

  void _clearSelection() {
    if (_selectedLocation != null) {
      _selectionRequestId++;
      _selectLocation(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedLocation;
    final l10n = AppLocalizations.of(context);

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

        if (widget.locations.isNotEmpty)
          PositionedDirectional(
            top: 12,
            start: 16,
            child: SafeArea(
              bottom: false,
              left: false,
              right: false,
              child: _ResetZoomButton(
                tooltip: l10n.resetMapZoom,
                onTap: _fitCameraToMarkers,
              ),
            ),
          ),

        Positioned(
          left: 16,
          right: 16,
          bottom: 16,
          child: SafeArea(
            top: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final slide = Tween<Offset>(
                  begin: const Offset(0, 0.25),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: selected == null
                  ? const SizedBox.shrink()
                  : MapLocationSheet(
                      key: ValueKey(selected.id),
                      locationName: selected.name ?? l10n.locationNotSelected,
                      projectName:
                          selected.project.title ?? l10n.projectWithoutName,
                      projectId: selected.project.id,
                      onViewProject: (projectId) =>
                          context.push('/projects/details/$projectId'),
                      onZoomToLocation: () => _zoomToLocation(selected),
                      onClose: _clearSelection,
                    ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ResetZoomButton extends StatelessWidget {
  final VoidCallback onTap;
  final String tooltip;

  const _ResetZoomButton({required this.onTap, required this.tooltip});

  static const Color _darkTeal = Color(0xFF167279);

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Tooltip(
      message: tooltip,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _darkTeal.withValues(alpha: 0.14),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: _darkTeal.withValues(alpha: 0.14),
              blurRadius: 16,
              offset: const Offset(0, 6),
              spreadRadius: -3,
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.zoom_out_map_rounded,
                color: _darkTeal,
                size: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
