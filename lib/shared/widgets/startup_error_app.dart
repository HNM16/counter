import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

/// Shown when local storage cannot be opened at launch (for example when the
/// web database assets are missing or the browser blocks storage), instead of
/// a blank screen. Retry runs the full startup again.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.error, required this.onRetry});

  final Object error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(AppPalette.emerald),
      home: Builder(
        builder: (context) {
          final text = Theme.of(context).textTheme;
          return Scaffold(
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.storage_rounded, size: 40, color: context.colors.accent),
                        const SizedBox(height: 16),
                        Text('Tasbeeh could not open its storage', style: text.headlineSmall, textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        Text(
                          kIsWeb
                              ? 'Your browser may be blocking site storage (for example in a private window). '
                                    'Allow storage for this site and try again.'
                              : 'Please try again. If this keeps happening, restart your device.',
                          style: text.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        Text('$error', style: text.bodySmall, textAlign: TextAlign.center, maxLines: 4),
                        const SizedBox(height: 24),
                        FilledButton(onPressed: onRetry, child: const Text('Try again')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
