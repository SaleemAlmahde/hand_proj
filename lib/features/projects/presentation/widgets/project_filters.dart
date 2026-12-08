import 'package:hand_proj/features/home/domain/entities/project_status.dart';
import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class ProjectsFilter extends StatelessWidget {
  final ProjectStatus? selectedStatus;
  final ValueChanged<ProjectStatus?> onChanged;

  const ProjectsFilter({
    super.key,
    required this.selectedStatus,
    required this.onChanged,
  });

  static const Color primary = Color(0xFF0E7C86);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final filters = <({String label, ProjectStatus? status})>[
      (label: l10n.all, status: null),
      (label: l10n.statusOngoing, status: ProjectStatus.ongoing),
      (label: l10n.statusCompleted, status: ProjectStatus.completed),
      (label: l10n.statusSeasonal, status: ProjectStatus.seasonal),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (int i = 0; i < filters.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),

            Expanded(
              child: _FilterButton(
                label: filters[i].label,
                selected: selectedStatus == filters[i].status,
                onTap: () => onChanged(filters[i].status),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  static const Color primary = Color(0xFF0E7C86);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? primary : Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: primary),
          ),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: selected ? Colors.white : primary,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
