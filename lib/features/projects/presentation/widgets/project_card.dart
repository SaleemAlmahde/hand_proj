import 'package:hand_proj/features/home/domain/entities/project_card_entity.dart';
import 'package:hand_proj/features/home/domain/entities/project_status.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ProjectCard extends StatelessWidget {
  final ProjectCardEntity project;
  final VoidCallback onTap;

  /// true في سلايدر الرئيسية (حالة عائمة فوق الصورة + عنوان وسهم أسفل).
  /// false في صفحة المشاريع (غلاف كامل بالتدرج السفلي).
  final bool isHomeCard;

  const ProjectCard({
    super.key,
    required this.project,
    required this.onTap,
    this.isHomeCard = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final imageUrl = project.coverImageUrl;

    final statusLabel = switch (project.status) {
      ProjectStatus.ongoing => l10n.statusOngoing,
      ProjectStatus.completed => l10n.statusCompleted,
      ProjectStatus.seasonal => l10n.statusSeasonal,
    };

    final (badgeBg, badgeFg) = switch (project.status) {
      ProjectStatus.ongoing => (colors.primary, colors.onPrimary),
      ProjectStatus.completed => (colors.secondary, colors.onPrimary),
      ProjectStatus.seasonal => (colors.tertiary, colors.onTertiary),
    };

    final badge = _StatusBadge(
      label: statusLabel,
      backgroundColor: badgeBg,
      foregroundColor: badgeFg,
    );

    final radius = isHomeCard ? 20.0 : 22.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.7),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: isHomeCard
            ? _buildHomeCard(context, imageUrl, badge)
            : _buildProjectsCard(context, imageUrl, badge),
      ),
    );
  }

  /// تصميم سلايدر الرئيسية
  Widget _buildHomeCard(
    BuildContext context,
    String? imageUrl,
    Widget badge,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              SizedBox(
                height: 132,
                width: double.infinity,
                child: _ProjectImage(imageUrl: imageUrl),
              ),
              PositionedDirectional(
                top: 12,
                start: 12,
                child: badge,
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    project.title ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.primary.withValues(alpha: 0.35),
                      width: 1.2,
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: colors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// تصميم صفحة المشاريع (الغلاف الكامل بالتدرج السفلي)
  Widget _buildProjectsCard(
    BuildContext context,
    String? imageUrl,
    Widget badge,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final darkScrim = Color.lerp(colors.primary, Colors.black, 0.48)!;

    return SizedBox(
      height: 205,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _ProjectImage(imageUrl: imageUrl),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0.30, 0.65, 1.0],
                colors: [
                  Colors.transparent,
                  darkScrim.withValues(alpha: 0.45),
                  darkScrim.withValues(alpha: 0.92),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            top: 14,
            start: 14,
            child: badge,
          ),
          PositionedDirectional(
            start: 16,
            end: 16,
            bottom: 16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    project.title ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onPrimary,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: colors.onPrimary.withValues(alpha: 0.20),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.onPrimary.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 17,
                    color: colors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(onTap: onTap),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProjectImage extends StatelessWidget {
  final String? imageUrl;

  const _ProjectImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildPlaceholder(colors);
    }

    return Image.network(
      imageUrl!,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return ColoredBox(
          color: colors.surfaceContainerLow,
          child: const Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder(colors);
      },
    );
  }

  Widget _buildPlaceholder(ColorScheme colors) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.secondaryContainer,
            colors.surfaceContainerLow,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 32,
          color: colors.primary.withValues(alpha: 0.45),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const _StatusBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: ShapeDecoration(
        color: backgroundColor,
        shape: const StadiumBorder(),
      ),
      child: Text(
        label,
        maxLines: 1,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: foregroundColor,
        ),
      ),
    );
  }
}
