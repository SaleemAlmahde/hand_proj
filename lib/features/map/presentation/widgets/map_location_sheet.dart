import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class MapLocationSheet extends StatelessWidget {
  final String locationName;
  final String projectName;
  final int projectId;
  final ValueChanged<int>? onViewProject;
  final VoidCallback? onZoomToLocation;
  final VoidCallback? onClose;

  const MapLocationSheet({
    super.key,
    required this.locationName,
    required this.projectName,
    required this.projectId,
    this.onViewProject,
    this.onZoomToLocation,
    this.onClose,
  });

  static const Color _darkTeal = Color(0xFF167279);
  static const Color _turquoise = Color(0xFF00CBC4);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _darkTeal.withValues(alpha: 0.12), width: 1),
        boxShadow: [
          BoxShadow(
            color: _darkTeal.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // أيقونة الموقع بخلفية تركوازية ناعمة
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: _turquoise.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.location_on_rounded,
                  color: _darkTeal,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      locationName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: _darkTeal,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      projectName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClose != null) ...[
                const SizedBox(width: 4),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onClose,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: ElevatedButton(
                    onPressed: onViewProject == null
                        ? null
                        : () => onViewProject!(projectId),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _darkTeal,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _darkTeal.withValues(alpha: 0.5),
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(l10n.showProject),
                  ),
                ),
              ),
              if (onZoomToLocation != null) ...[
                const SizedBox(width: 10),
                Tooltip(
                  message: l10n.zoomToLocation,
                  child: SizedBox(
                    width: 46,
                    height: 46,
                    child: OutlinedButton(
                      onPressed: onZoomToLocation,
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.zero,
                        backgroundColor: _turquoise.withValues(alpha: 0.12),
                        foregroundColor: _darkTeal,
                        side: BorderSide(
                          color: _darkTeal.withValues(alpha: 0.18),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Icon(Icons.zoom_in_rounded, size: 22),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
