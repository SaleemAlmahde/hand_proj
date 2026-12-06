import 'package:flutter/material.dart';

class HomeStatisticsCard extends StatelessWidget {
  const HomeStatisticsCard({super.key});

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
          child: const Row(
            children: [
              // أول عنصر = اليمين في RTL
              Expanded(child: _StatItem(value: '900 ألف', label: 'زيارة')),
              Expanded(child: _StatItem(value: '32 ألف', label: 'مستفيد')),
              Expanded(child: _StatItem(value: '15', label: 'منشأة')),
            ],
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