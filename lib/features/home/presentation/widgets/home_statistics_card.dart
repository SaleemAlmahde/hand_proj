import 'package:hand_proj/features/home/domain/entities/indicator_entity.dart';
import 'package:material_ui/material_ui.dart';

class HomeStatisticsCard extends StatelessWidget {
  final List<IndicatorEntity> indicators;
  const HomeStatisticsCard({super.key, required this.indicators});

  @override
  Widget build(BuildContext context) {
    final items = indicators.take(4).toList();
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    final isCompact = items.length == 4;
    final gap = isCompact ? 6.0 : 10.0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                child: _StatCard(
                  value: items[i].value.toString(),
                  label: items[i].label ?? '',
                  compact: isCompact,
                ),
              ),
            ],
          ],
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
