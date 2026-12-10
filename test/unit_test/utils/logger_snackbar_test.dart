/*
 * privacyIDEA Authenticator
 *
 * Author: Frank Merkel <frank.merkel@netknights.it>
 *
 * Copyright (c) 2026 NetKnights GmbH
 *
 * Licensed under the Apache License, Version 2.0 (the 'License');
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an 'AS IS' BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privacyidea_authenticator/utils/globals.dart';
import 'package:privacyidea_authenticator/utils/logger.dart';

import '../../log_file.dart';

/// The error snackbar that [Logger.error] shows.
///
/// A plugin can throw the same error for every camera frame. Each snackbar
/// stays about 4 seconds, so one per error would keep the screen covered for
/// minutes. The entries in the log file are tested in logger_test.dart: the
/// log file cannot be read inside a widget test.
///
/// Logger keeps one instance per isolate, so this file has its own.
void main() {
  late LogFile logFile;

  setUpAll(() async => logFile = await LogFile.setUp());

  tearDownAll(() => logFile.tearDown());

  tearDown(() => Logger.snackbarRepeatWindow = const Duration(seconds: 5));

  final stack = StackTrace.fromString(
    '#0      Frames.listen (package:camera/frames.dart:1)\n'
    '#1      _rootRunUnary (dart:async/zone_root.dart:48)',
  );

  /// Runs [logging] outside the fake time of a widget test and waits until
  /// its entries are in the file, so no write is left open when the test ends.
  Future<void> logReal(WidgetTester tester, void Function() logging) =>
      tester.runAsync(() async {
        logging();
        await Logger.getErrorLog();
      });

  Future<void> showApp(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      scaffoldMessengerKey: globalSnackbarKey,
      home: const Scaffold(),
    ),
  );

  /// The snackbars that were shown, the queued ones included: each one is
  /// removed to bring up the next.
  ///
  /// The logger shows a snackbar after the next frame but does not ask for
  /// one, so every look asks for a frame first.
  Future<int> snackbarsShown(WidgetTester tester) async {
    var count = 0;
    tester.binding.scheduleFrame();
    await tester.pump();
    await tester.pump();
    while (find.byType(SnackBar).evaluate().isNotEmpty) {
      count++;
      globalSnackbarKey.currentState!.removeCurrentSnackBar();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      tester.binding.scheduleFrame();
      await tester.pump();
    }
    return count;
  }

  testWidgets('the same error in quick succession shows one snackbar', (
    tester,
  ) async {
    await showApp(tester);

    await logReal(tester, () {
      for (var i = 0; i < 3; i++) {
        Logger.error(
          'Uncaught Error: frame $i',
          error: 'frame',
          stackTrace: stack,
        );
      }
    });

    expect(await snackbarsShown(tester), 1);
  });

  testWidgets('a different error shows its own snackbar', (tester) async {
    await showApp(tester);

    await logReal(tester, () {
      Logger.error('first', error: 'first error', stackTrace: stack);
      Logger.error('second', error: 'second error', stackTrace: stack);
    });

    expect(await snackbarsShown(tester), 2);
  });

  testWidgets('the same error from another place shows its own snackbar', (
    tester,
  ) async {
    await showApp(tester);

    await logReal(tester, () {
      Logger.error('first', error: 'same error', stackTrace: stack);
      Logger.error(
        'second',
        error: 'same error',
        stackTrace: StackTrace.fromString('#0      other (package:x/y.dart:2)'),
      );
    });

    expect(await snackbarsShown(tester), 2);
  });

  testWidgets('the same error after the repeat window shows a snackbar again', (
    tester,
  ) async {
    Logger.snackbarRepeatWindow = Duration.zero;
    await showApp(tester);

    await logReal(tester, () {
      Logger.error('first', error: 'again', stackTrace: stack);
      Logger.error('second', error: 'again', stackTrace: stack);
    });

    expect(await snackbarsShown(tester), 2);
  });
}
