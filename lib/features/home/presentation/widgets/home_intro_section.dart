import 'package:hand_proj/core/widgets/app_network_image.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class HomeIntroSection extends StatelessWidget {
  final String imagePath;

  const HomeIntroSection({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.organizationSubtitle,
            style: theme.textTheme.headlineMedium?.copyWith(
              color: colors.primary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.organizationDescription,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 16),
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.10),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                  spreadRadius: -4,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 1.75,
                child: _IntroImage(
                  imagePath: imagePath,
                  semanticLabel: l10n.organizationName,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroImage extends StatelessWidget {
  final String imagePath;
  final String semanticLabel;

  const _IntroImage({required this.imagePath, required this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final path = imagePath.trim();

    if (path.isEmpty || path.startsWith('http')) {
      return AppNetworkImage(
        imageUrl: path,
        kind: ImageKind.generic,
        retryable: true,
        semanticLabel: semanticLabel,
        enablePreview: true,
      );
    }

    return Image.asset(
      path,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) =>
          const AppNetworkImage(imageUrl: null, kind: ImageKind.generic,),
    );
  }
}
