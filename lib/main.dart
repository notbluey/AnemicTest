import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'models/screening_result.dart';
import 'providers/screening_provider.dart';
import 'services/history_service.dart';
import 'services/tflite_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(ScreeningResultAdapter());
  await Hive.openBox<ScreeningResult>('screening_history');

  // Initialize History service
  await HistoryService.instance.init();

  // Warm up the model once so the first screening attempt doesn't block
  // on asset loading. Ignore errors because the bundled model can still be a
  // placeholder during UI development.
  unawaited(TfliteService.instance.loadModel().catchError((_) {}));

  runApp(
    ChangeNotifierProvider(
      create: (_) => ScreeningProvider(),
      child: const AnemicTestApp(),
    ),
  );
}
