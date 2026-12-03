import 'package:flutter/foundation.dart';

import 'env.dart';

/// Resolves demo/screenshot bootstrap target.
///
/// Prefer `--dart-define=DEMO_SCREEN=branch|home`, or on web `?demo=branch|home`.
String resolveDemoScreen() {
  if (Env.demoScreen.isNotEmpty) return Env.demoScreen;
  if (kIsWeb) {
    return Uri.base.queryParameters['demo'] ?? '';
  }
  return '';
}

bool get isDemoBranch => resolveDemoScreen() == 'branch';
bool get isDemoHome => resolveDemoScreen() == 'home';
bool get isDemoAuthenticated => isDemoBranch || isDemoHome;
