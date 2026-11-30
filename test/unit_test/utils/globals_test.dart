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
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privacyidea_authenticator/l10n/app_localizations_de.dart';
import 'package:privacyidea_authenticator/l10n/app_localizations_en.dart';
import 'package:privacyidea_authenticator/model/enums/patch_note_type.dart';
import 'package:privacyidea_authenticator/model/version.dart';
import 'package:privacyidea_authenticator/utils/globals.dart';

void main() {
  group('globalRef', () {
    tearDown(() => globalRef = null);

    testWidgets('is the ref of the widget that set it while it is mounted', (
      tester,
    ) async {
      late WidgetRef capturedRef;
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              capturedRef = ref;
              globalRef = ref;
              return const SizedBox();
            },
          ),
        ),
      );

      expect(globalRef, same(capturedRef));
    });

    testWidgets('is null after the widget that set it was unmounted', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              globalRef = ref;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(globalRef, isNotNull);

      await tester.pumpWidget(const SizedBox());

      expect(globalRef, isNull);
    });

    testWidgets('reading a provider through it does not throw after unmount', (
      tester,
    ) async {
      final counterProvider = Provider((ref) => 0);
      await tester.pumpWidget(
        ProviderScope(
          child: Consumer(
            builder: (context, ref, _) {
              globalRef = ref;
              return const SizedBox();
            },
          ),
        ),
      );
      await tester.pumpWidget(const SizedBox());

      expect(() => globalRef?.read(counterProvider), returnsNormally);
    });
  });

  group('patch notes 4.9.0', () {
    test('name the ECDSA push keys and the key algorithm announcement', () {
      final en = getLocalizedPatchNotes(AppLocalizationsEn())[const Version(4, 9, 0)]!;
      expect(en[PatchNoteType.newFeature], [
        'Push tokens now use ECDSA P-256 keys when the server asks for them. The token details show the key type.',
      ]);
      expect(en[PatchNoteType.improvement], [
        'The app now tells the server which key algorithms it supports when a push token is enrolled.',
      ]);

      final de = getLocalizedPatchNotes(AppLocalizationsDe())[const Version(4, 9, 0)]!;
      for (final type in [PatchNoteType.newFeature, PatchNoteType.improvement]) {
        expect(de[type], hasLength(1));
        expect(de[type]!.single, isNotEmpty);
        expect(de[type]!.single, isNot(en[type]!.single), reason: 'translated');
      }
    });
  });

  group('patch notes and app version', () {
    // The patch notes dialog lists every note newer than the last started
    // version, without a cap at the app version, so a note above the version
    // in pubspec.yaml would be shown before its release.
    test('no patch note is for a version above the app version', () {
      final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
      final appVersion = Version.parse(RegExp(r'version:\s*(\d+\.\d+\.\d+)').firstMatch(line)!.group(1)!);

      final aboveAppVersion = getLocalizedPatchNotes(
        AppLocalizationsEn(),
      ).keys.where((noteVersion) => noteVersion.compareTo(appVersion) > 0);

      expect(aboveAppVersion, isEmpty, reason: 'app version $appVersion');
    });
  });
}
