import 'dart:ui' show ImageFilter;

import 'package:hand_proj/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

class AppBottomNavigation extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool isCollapsed;

  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.isCollapsed = false,
  }) : assert(currentIndex >= 0 && currentIndex < 4);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 16),
        child: Center(
          heightFactor: 1,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOutCubic,
            constraints: BoxConstraints(maxWidth: isCollapsed ? 220 : 350),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                shadows: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.18),
                    offset: const Offset(0, 14),
                    blurRadius: 34,
                    spreadRadius: -8,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.all(Radius.circular(999)),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                  child: Material(
                    color: colors.surface.withValues(alpha: 0.65),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: colors.outlineVariant.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.all(5),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          return FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth: constraints.maxWidth,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _NavTab(
                                    label: l10n.home,
                                    icon: Icons.home_outlined,
                                    selected: currentIndex == 0,
                                    isCollapsed: isCollapsed,
                                    onTap: () => onTap(0),
                                  ),
                                  _NavTab(
                                    label: l10n.projects,
                                    icon: Icons.volunteer_activism_outlined,
                                    selected: currentIndex == 1,
                                    isCollapsed: isCollapsed,
                                    onTap: () => onTap(1),
                                  ),
                                  _NavTab(
                                    label: l10n.donate,
                                    icon: Icons.favorite_border,
                                    selected: currentIndex == 2,
                                    isCollapsed: isCollapsed,
                                    onTap: () => onTap(2),
                                  ),
                                  _NavTab(
                                    label: l10n.myChannel,
                                    icon: Icons.play_circle_outline,
                                    selected: currentIndex == 3,
                                    isCollapsed: isCollapsed,
                                    onTap: () => onTap(3),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isCollapsed,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool isCollapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = selected ? colors.primary : colors.onSurfaceVariant;
    final horizontalPadding = selected ? 12.0 : 8.0;

    return Semantics(
      selected: selected,
      button: true,
      child: Ink(
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: selected ? colors.secondary.withValues(alpha: 0.20) : null,
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              horizontalPadding,
              8,
              horizontalPadding,
              8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 20, color: foreground),
                AnimatedSize(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeInOutCubic,
                  child: isCollapsed
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsetsDirectional.only(start: 4),
                          child: Text(
                            label,
                            maxLines: 1,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: foreground,
                            ),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
