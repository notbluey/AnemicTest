import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'screens/home_screen.dart';
import 'screens/screening_data_screen.dart';
import 'screens/photo_guide_screen.dart';
import 'screens/capture_screen.dart';
import 'screens/preview_screen.dart';
import 'screens/crop_screen.dart';
import 'screens/result_screen.dart';
import 'screens/history_screen.dart';

class AnemicTestApp extends StatelessWidget {
  const AnemicTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AnemicTest',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/home',
      routes: {
        '/home': (context) => const HomeScreen(),
        '/screening-data': (context) => const ScreeningDataScreen(),
        '/photo-guide': (context) => const PhotoGuideScreen(),
        '/capture': (context) => const CaptureScreen(),
        '/preview': (context) => const PreviewScreen(),
        '/crop': (context) => const CropScreen(),
        '/result': (context) => const ResultScreen(),
        '/history': (context) => const HistoryScreen(),
      },
    );
  }
}
