import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the bundled fonts before any test runs. Otherwise they finish loading
/// mid-test, and the system-fonts relayout outlives the first test's tree.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  // Only the bundled weights (assets/google_fonts/).
  for (final w in const [400, 500, 600, 700, 800]) {
    GoogleFonts.inter(fontWeight: FontWeight.values[w ~/ 100 - 1]);
  }
  for (final w in const [400, 600, 700, 800]) {
    GoogleFonts.jetBrainsMono(fontWeight: FontWeight.values[w ~/ 100 - 1]);
  }
  await GoogleFonts.pendingFonts();
  await testMain();
}
