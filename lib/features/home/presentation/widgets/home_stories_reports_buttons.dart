import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeStoriesReportsButtons extends StatelessWidget {
  const HomeStoriesReportsButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            // أول عنصر = اليمين في RTL
            Expanded(
              child: _ActionButton(
                label: 'قصص النجاح',
                onTap: () => context.push('/home/stories'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionButton(
                label: 'التقارير السنوية',
                onTap: () => context.push('/home/reports'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _ActionButton({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE3E8EA)),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Color(0xFF1F2D3D),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}