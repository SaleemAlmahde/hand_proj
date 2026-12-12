import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_refresh.dart';

class AppRefreshIndicator extends ConsumerWidget {
  const AppRefreshIndicator({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () {
        return ref.read(appRefreshProvider.notifier).refresh();
      },
      child: child,
    );
  }
}
