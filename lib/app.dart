import 'package:flutter/material.dart';

import 'screens/graphing_calculator_screen.dart';

class GcApp extends StatelessWidget {
  const GcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'gc',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Avenir',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00A9D8),
          brightness: Brightness.light,
        ),
      ),
      home: const GraphingCalculatorScreen(),
    );
  }
}
