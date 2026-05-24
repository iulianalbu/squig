import 'package:flutter/material.dart';
import 'package:squig/app/router.dart';

class SquigApp extends StatelessWidget {
  const SquigApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Squig',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
