import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'controllers/teach_controller.dart';
import 'services/analytics_service.dart';
import 'services/audio_service.dart';
import 'services/tts_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait on mobile
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Pre-warm TTS (non-blocking)
  TtsService.instance.stop().catchError((_) {});

  // Log app start
  AnalyticsService.instance.sessionStarted(sessionCount: 0);

  runApp(
    MultiProvider(
      providers: [
        Provider<AudioService>(
          create: (_) => AudioService(),
          dispose: (_, service) => service.dispose(),
        ),
        ChangeNotifierProvider(create: (_) => TeachController()),
      ],
      child: const SproutApp(),
    ),
  );
}
