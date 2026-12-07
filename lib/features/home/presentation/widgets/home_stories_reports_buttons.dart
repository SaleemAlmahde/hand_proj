
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HomeStoriesReportsButtons extends StatelessWidget {
  const HomeStoriesReportsButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: _ActionButton(
                label: 'قصص النجاح',
                route: '/home/stories',
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _ActionButton(
                label: 'التقارير السنوية',
                route: '/home/reports',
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
  final String route;

  const _ActionButton({
    required this.label,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => context.push(route),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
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
      ),
    );
  }
}
