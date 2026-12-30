import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/map_pin_painter.dart';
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
                IgnorePointer(child: _MapSlot(locations: locations)),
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

class _MapSlotState extends State<_MapSlot> with WidgetsBindingObserver {
  static const LatLng _defaultCenter = LatLng(34.7324, 36.7137);
  static const double _cardPinSize = 0.70;

  MapLibreMapController? _controller;
  ModalRoute<dynamic>? _route;

  bool _canShowMap = false;
  bool _styleLoaded = false;
  bool _isMapReady = false;
  bool _wasVisible = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final route = ModalRoute.of(context);
    if (route != _route) {
      _route?.animation?.removeStatusListener(_onRouteAnimationStatus);
      _route = route;
      final animation = route?.animation;
      if (animation == null || animation.status == AnimationStatus.completed) {
        _canShowMap = true;
      } else {
        _canShowMap = false;
        animation.addStatusListener(_onRouteAnimationStatus);
      }
    }

    final isCurrent = route?.isCurrent ?? true;
    final isVisible = isCurrent && TickerMode.of(context);
    if (isVisible && !_wasVisible && _styleLoaded) {
      _scheduleRedraw();
    }
    _wasVisible = isVisible;
  }

  void _onRouteAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && !_canShowMap) {
      setState(() => _canShowMap = true);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _styleLoaded && _wasVisible) {
      _scheduleRedraw();
    }
  }

  void _scheduleRedraw() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_styleLoaded) return;
      _applyCamera(animate: false);
    });
  }

  @override
  void didUpdateWidget(covariant _MapSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_styleLoaded &&
        !_hasSameLocations(oldWidget.locations, widget.locations)) {
      _syncMarkers(animate: true);
    }
  }

  bool _hasSameLocations(List<MapMarkerEntity> a, List<MapMarkerEntity> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].latitude != b[i].latitude || a[i].longitude != b[i].longitude) {
        return false;
      }
    }
    return true;
  }

  Future<void> _onStyleLoaded() async {
    final controller = _controller;
    if (controller == null || !mounted) return;

    try {
      await controller.addImage(
        MapPinIcons.defaultId,
        await MapPinIcons.defaultPin(),
      );
      if (!mounted) return;
      await controller.setSymbolIconAllowOverlap(true);
      await controller.setSymbolIconIgnorePlacement(true);
      if (!mounted) return;

      _styleLoaded = true;
      await _syncMarkers(animate: false);
      await Future<void>.delayed(const Duration(milliseconds: 120));
      if (!mounted) return;

      setState(() => _isMapReady = true);
    } catch (_) {
      if (mounted) {
        setState(() => _isMapReady = true);
      }
    }
  }

  Future<void> _syncMarkers({required bool animate}) async {
    final controller = _controller;
    if (controller == null || !mounted) return;

    final locations = widget.locations;

    try {
      await controller.clearSymbols();
      if (!mounted) return;

      if (locations.isNotEmpty) {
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
      }

      await _applyCamera(animate: animate);
    } catch (_) {
      // تجاهل أي استثناء إذا أُغلق الكنترولر أثناء التحديث
    }
  }

  Future<void> _applyCamera({required bool animate}) async {
    final controller = _controller;
    if (controller == null || !mounted) return;

    final locations = widget.locations;
    final CameraUpdate update;

    if (locations.isEmpty) {
      update = CameraUpdate.newLatLngZoom(_defaultCenter, 11);
    } else {
      final latitudes = locations.map((e) => e.latitude);
      final longitudes = locations.map((e) => e.longitude);

      final south = latitudes.reduce((a, b) => a < b ? a : b);
      final north = latitudes.reduce((a, b) => a > b ? a : b);
      final west = longitudes.reduce((a, b) => a < b ? a : b);
      final east = longitudes.reduce((a, b) => a > b ? a : b);

      if (south == north && west == east) {
        update = CameraUpdate.newLatLngZoom(LatLng(south, west), 12);
      } else {
        update = CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(south, west),
            northeast: LatLng(north, east),
          ),
          left: 28,
          top: 44,
          right: 28,
          bottom: 44,
        );
      }
    }

    try {
      if (animate) {
        await controller.animateCamera(
          update,
          duration: const Duration(milliseconds: 700),
        );
      } else {
        await controller.moveCamera(update);
      }
    } catch (_) {
      // تجاهل الخطأ إذا أُغلق الكنترولر أثناء الانتقال
    }
  }

  @override
  void dispose() {
    _route?.animation?.removeStatusListener(_onRouteAnimationStatus);
    WidgetsBinding.instance.removeObserver(this);
    _controller = null;
    _styleLoaded = false;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_canShowMap)
          MapLibreMap(
            styleString: 'assets/map/hihfad_map_style.json',
            initialCameraPosition: const CameraPosition(
              target: _defaultCenter,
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
          ),
        AnimatedOpacity(
          opacity: _isMapReady ? 0.0 : 1.0,
          duration: const Duration(milliseconds: 220),
          child: const _MapPlaceholder(),
        ),
      ],
    );
  }
}

class _MapPlaceholder extends StatelessWidget {
  const _MapPlaceholder();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: const Color(0xFFEAF4F4),
      child: Center(
        child: Icon(
          Icons.map_outlined,
          size: 32,
          color: colors.primary.withValues(alpha: 0.28),
        ),
      ),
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
              Icon(Icons.map_outlined, size: 16, color: colors.primary),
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
