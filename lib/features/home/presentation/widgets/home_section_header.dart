import 'package:material_ui/material_ui.dart';

class HomeSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final VoidCallback? onViewAll;
  final EdgeInsetsGeometry padding;

  const HomeSectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onViewAll,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
  }) : assert(
         trailing == null || onViewAll == null,
         'Use either trailing or onViewAll, not both.',
       );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final baseStyle = theme.textTheme.titleLarge;

    final Widget? action =
        trailing ??
        (onViewAll != null
            ? InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: onViewAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Directionality.of(context) == TextDirection.rtl
                            ? 'عرض الكل'
                            : 'View all',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              )
            : null);

    return Padding(
      padding: padding,
      child: Row(
        children: [
          Container(
            width: 3.5,
            height: 20,
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: baseStyle?.copyWith(
                  color: colors.primary,
                  fontSize: (baseStyle.fontSize ?? 20) + 1,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ),
          ),
          if (action != null) ...[const SizedBox(width: 12), action],
        ],
      ),
    );
  }
}
