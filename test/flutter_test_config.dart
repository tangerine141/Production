import 'dart:async';

import 'package:music_production_academy/services/background.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  runInBackground = <M, R>(callback, message, {String? debugLabel}) => Future<R>.sync(() => callback(message));
  await testMain();
}
