import 'package:flutter/material.dart';

import 'app.dart';
import 'core/services/app_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    assert(() {
      debugPrint('[FlutterError] ${details.exceptionAsString()}');
      return true;
    }());
  };
  ErrorWidget.builder = (details) {
    return Material(
      color: const Color(0xFFFFF4EC),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Widget build failed.\n${details.exception}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF7A3E2F),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  };
  final services = await AppServices.bootstrap();
  runApp(LikeALocalApp(services: services));
}
