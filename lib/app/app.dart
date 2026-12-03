import 'package:flutter/material.dart';

import 'app_router.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Hand',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.light(),
      routerConfig: appRouter,
    );
  }
}
