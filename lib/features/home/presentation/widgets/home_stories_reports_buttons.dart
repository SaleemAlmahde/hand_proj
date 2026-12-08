
import 'package:go_router/go_router.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class HomeStoriesReportsButtons extends StatelessWidget {
  const HomeStoriesReportsButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _ActionButton(
              label: l10n.successStories,
              route: '/home/stories',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionButton(
              label: l10n.yearlyReports,
              route: '/home/reports',
            ),
          ),
        ],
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
            border: Border.all(
              color: const Color(0xFFE3E8EA),
            ),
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
