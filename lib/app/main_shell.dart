import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart'; // بدّله إلى material_ui إذا وحّدت المشروع عليها
import 'package:go_router/go_router.dart';
import 'package:hand_proj/core/widgets/app_bottom_navigation_bar.dart';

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
    return Scaffold(
      extendBody: true,
      body: NotificationListener<UserScrollNotification>(
        onNotification: _onUserScroll,
        child: widget.navigationShell,
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: widget.navigationShell.currentIndex,
        onTap: _onTap,
        isCollapsed: _isCollapsed,
      ),
    );
  }
}
