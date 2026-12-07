import 'package:hand_proj/features/home/domain/entities/indicator_entity.dart';
import 'package:material_ui/material_ui.dart';

class HomeStatisticsCard extends StatelessWidget {
  final List<IndicatorEntity> indicators;
  const HomeStatisticsCard({super.key, required this.indicators});

  static const Color numberColor = Color(0xFF123B4A);
  static const Color labelColor = Color(0xFF1F2D3D);
  static const Color borderColor = Color(0xFFE3E8EA);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Row(
            children: List.generate(indicators.length, (index) {
              final indicator = indicators[index];

              return Expanded(
                child: _StatItem(
                  value: indicator.value.toString(),
                  label: indicator.label ?? '',
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatItem({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: HomeStatisticsCard.numberColor,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: HomeStatisticsCard.labelColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
