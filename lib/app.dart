import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'screens/home_screen.dart';

class ResquatApp extends StatelessWidget {
  const ResquatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ReSquat AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeScreen(),
    );
  }
}
