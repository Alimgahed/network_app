import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:network_app/app.dart';
import 'package:network_app/core/di/injection_container.dart';
import 'package:network_app/core/services/ping_monitor_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const ProviderScope(child: NetworkMonitorApp()));
  unawaited(
    sl<PingMonitorService>().start().catchError((Object _) {
      // The engine publishes startup failures in its health stream.
    }),
  );
}
