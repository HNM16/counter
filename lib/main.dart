import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'bootstrap.dart';
import 'shared/widgets/startup_error_app.dart';

Future<void> main() async {
  try {
    final container = await bootstrap();
    runApp(UncontrolledProviderScope(container: container, child: const TasbeehApp()));
  } catch (error, stack) {
    // Never leave a blank screen: explain what failed and offer a retry.
    debugPrint('Startup failed: $error\n$stack');
    runApp(StartupErrorApp(error: error, onRetry: main));
  }
}
