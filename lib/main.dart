import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MatangApp());
}

class MatangApp extends StatelessWidget {
  const MatangApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MATANG · IN',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
