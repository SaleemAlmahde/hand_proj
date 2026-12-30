import 'package:flutter/rendering.dart';
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/app_bottom_navigation_bar.dart';
import 'package:material_ui/material_ui.dart';

class MainShell extends StatefulWidget {
  final StatefulNavigationShell navigationShell;

  const MainShell({super.key, required this.navigationShell});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  bool _isCollapsed = false;

  void _onTap(int index) {
    if (_isCollapsed) {
      setState(() => _isCollapsed = false);
    }
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  bool _onUserScroll(UserScrollNotification notification) {
    if (notification.metrics.axis != Axis.vertical) {
      return false;
    }

    if (notification.direction == ScrollDirection.reverse && !_isCollapsed) {
      setState(() => _isCollapsed = true);
    } else if (notification.direction == ScrollDirection.forward &&
        _isCollapsed) {
      setState(() => _isCollapsed = false);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const fadeHeight = 56.0;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          NotificationListener<UserScrollNotification>(
            onNotification: _onUserScroll,
            child: widget.navigationShell,
          ),
          if (bottomInset > 0)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: bottomInset + fadeHeight,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      stops: [
                        0.0,
                        bottomInset / (bottomInset + fadeHeight),
                        1.0,
                      ],
                      colors: [
                        bgColor,
                        bgColor,
                        bgColor.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: _onTap,
        isCollapsed: _isCollapsed,
      ),
    );
  }
}
