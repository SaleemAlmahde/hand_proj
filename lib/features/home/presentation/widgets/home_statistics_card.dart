import 'package:hand_proj/features/home/domain/entities/indicator_entity.dart';
import 'package:material_ui/material_ui.dart';

class HomeStatisticsCard extends StatelessWidget {
  final List<IndicatorEntity> indicators;
  final VoidCallback? onReportsTap;

  const HomeStatisticsCard({
    super.key,
    required this.indicators,
    this.onReportsTap,
  });

  @override
  Widget build(BuildContext context) {
    final items = indicators.take(4).toList();
    if (items.isEmpty && onReportsTap == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isAr = Localizations.localeOf(context).languageCode == 'ar';
    final isCompact = items.length == 4;
    final gap = isCompact ? 6.0 : 10.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (items.isNotEmpty) ...[
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      isAr ? 'مؤشرات الأثر' : 'Our Impact',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ),
                ),
                if (onReportsTap != null) const SizedBox(width: 12),
              ],
              if (onReportsTap != null)
                _ReportsPillButton(
                  label: isAr ? 'التقارير السنوية' : 'Annual Reports',
                  onTap: onReportsTap!,
                ),
            ],
          ),
          if (items.isNotEmpty) ...[
            const SizedBox(height: 12),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < items.length; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    Expanded(
                      child: _StatCard(
                        value: items[i].value ?? '',
                        label: items[i].label ?? '',
                        compact: isCompact,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReportsPillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _ReportsPillButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      type: MaterialType.transparency,
      child: Ink(
        decoration: ShapeDecoration(
          color: colors.surface,
          shape: StadiumBorder(
            side: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          shadows: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: -2,
            ),
          ],
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 34),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 6, 8, 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: colors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final bool compact;

  const _StatCard({
    required this.value,
    required this.label,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        vertical: compact ? 12 : 16,
        horizontal: compact ? 6 : 10,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(compact ? 16 : 20),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.7),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: -4,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: compact ? 16 : 20,
            height: 3,
            decoration: BoxDecoration(
              color: colors.secondary.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          SizedBox(height: compact ? 8 : 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontSize: compact ? 18 : 22,
                color: colors.primary,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ),
          SizedBox(height: compact ? 4 : 6),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: compact ? 11 : 12,
              color: colors.onSurfaceVariant,
              fontWeight: FontWeight.w500,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}
