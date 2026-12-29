import 'dart:async';
import 'dart:io';

import 'package:rubiks_cube_solver/app_data.dart';

/// Run by `flutter test` around every test file: loads the same data the app does.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  await loadAppData((path) => File(path).readAsString());
  await testMain();
}
