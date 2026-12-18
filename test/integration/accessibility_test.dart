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

import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privacyidea_authenticator/model/enums/algorithms.dart';
import 'package:privacyidea_authenticator/model/tokens/hotp_token.dart';
import 'package:privacyidea_authenticator/views/main_view/main_view_widgets/token_widgets/hotp_token_widgets/hotp_token_widget_tile.dart';
import 'package:privacyidea_authenticator/widgets/dialog_widgets/container_dialogs/container_rollout_dialog.dart';
import 'package:privacyidea_authenticator/widgets/dialog_widgets/container_dialogs/container_send_device_infos_dialog.dart';
import 'package:privacyidea_authenticator/widgets/dialog_widgets/container_dialogs/container_show_url_dialog.dart';
import 'package:privacyidea_authenticator/widgets/dialog_widgets/push_request_dialogs/push_request_dialog.dart';
import 'package:privacyidea_authenticator/widgets/dialog_widgets/push_request_dialogs/widgets/push_decline_confirm_dialog.dart';

import 'harness/app_harness.dart';
import 'harness/fake_container_server.dart';
import 'harness/fake_push_endpoint.dart';
import 'harness/voice_over_recorder.dart';

/// What a screen reader gets from the main view: VoiceOver and TalkBack only
/// see the semantics tree, so these tests check that tree.
void main() {
  Future<void> startWithHotpToken(AppHarness app) async {
    app.storage.putToken(
      HOTPToken(
        id: 'hotp-1',
        label: 'Door',
        issuer: 'Example',
        algorithm: Algorithms.SHA1,
        digits: 6,
        secret: 'JBSWY3DPEHPK3PXP',
      ),
    );
    await app.start();
    await app.pumpUntilFound(find.byType(HOTPTokenWidgetTile));
  }

  /// Every node of the tree whose own label is [label].
  /// Every node of the semantics tree.
  List<SemanticsNode> allNodes(WidgetTester tester) {
    final found = <SemanticsNode>[];
    bool visit(SemanticsNode node) {
      found.add(node);
      node.visitChildren(visit);
      return true;
    }

    for (final view in tester.binding.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root != null) visit(root);
    }
    return found;
  }

  /// Every node of the tree whose own label is [label].
  List<SemanticsNode> nodesLabeled(WidgetTester tester, String label) =>
      allNodes(tester).where((node) => node.label == label).toList();

  appTest('every tappable element of the main view has a label', (app) async {
    final handle = app.tester.ensureSemantics();
    await startWithHotpToken(app);

    await expectLater(app.tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  appTest(
    'the scan and counter buttons announce themselves, not the screen around '
    'them',
    (app) async {
      final handle = app.tester.ensureSemantics();
      await startWithHotpToken(app);

      for (final label in [l10n.a11yScanQrCodeButton, l10n.increaseCounter]) {
        final nodes = nodesLabeled(app.tester, label);
        expect(nodes, hasLength(1), reason: label);
        final data = nodes.single.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue, reason: label);
        expect(data.hasAction(SemanticsAction.tap), isTrue, reason: label);
        // A label that lands on a parent covers far more than the button.
        expect(nodes.single.rect.width, lessThan(200), reason: label);
      }
      handle.dispose();
    },
  );

  appTest(
    'increasing the counter tells VoiceOver nothing, it only reads the tapped '
    'button again',
    (app) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await startWithHotpToken(app);
      // The screen still slides in after the start.
      await app.settle();
      final voiceOver = VoiceOverRecorder(app.tester);
      int counter() => (app.tokenState.tokens.single as HOTPToken).counter;

      // VoiceOver reads a button again after a double tap on its own, see
      // https://github.com/flutter/flutter/issues/198855, which tells that the
      // tap worked. Anything iOS is told on top would cut that off.
      for (var increase = 1; increase <= 3; increase++) {
        voiceOver.doubleTap(find.semantics.byLabel(l10n.increaseCounter));
        await app.pumpUntil(() => counter() == increase);
        // Frame by frame through the cooldown, iOS gets every one of them.
        for (var frame = 0; frame < 12; frame++) {
          await app.tester.pump(const Duration(milliseconds: 100));
        }
      }

      expect(voiceOver.events, [
        for (var increase = 1; increase <= 3; increase++)
          'reads "${l10n.increaseCounter}", button',
      ]);
      voiceOver.dispose();
      debugDefaultTargetPlatformOverride = null;
    },
  );

  appTest(
    'the cooldown after increasing the counter does not change the button '
    'for a screen reader',
    (app) async {
      final handle = app.tester.ensureSemantics();
      await startWithHotpToken(app);

      // VoiceOver reads the focused button again whenever it changes.
      SemanticsData button() => app.tester
          .getSemantics(find.bySemanticsLabel(l10n.increaseCounter))
          .getSemanticsData();
      final before = button();

      await app.tester.tap(find.bySemanticsLabel(l10n.increaseCounter));
      await app.pumpUntil(
        () => (app.tokenState.tokens.single as HOTPToken).counter == 1,
      );
      await app.tester.pump();

      // Still in the cooldown of one second.
      expect(button().flagsCollection, before.flagsCollection);
      expect(button().actions, before.actions);
      expect(button().label, before.label);

      // A tap in the cooldown does nothing.
      await app.tester.tap(find.bySemanticsLabel(l10n.increaseCounter));
      await app.tester.pump();
      expect((app.tokenState.tokens.single as HOTPToken).counter, 1);

      // Frame by frame through the end of the cooldown, iOS gets every frame.
      for (var frame = 0; frame < 20; frame++) {
        await app.tester.pump(const Duration(milliseconds: 100));
        expect(button().flagsCollection, before.flagsCollection);
        expect(button().actions, before.actions, reason: 'frame $frame');
      }
      handle.dispose();
    },
  );

  appTest(
    'a screen reader opens the actions of a token, which it cannot swipe',
    (app) async {
      final handle = app.tester.ensureSemantics();
      await startWithHotpToken(app);
      expect(find.text(l10n.delete), findsNothing);

      final token = app.tester.getSemantics(find.byType(HOTPTokenWidgetTile));
      final showActions = CustomSemanticsAction(label: l10n.a11yShowActions);
      expect(
        token.getSemanticsData().customSemanticsActionIds,
        contains(CustomSemanticsAction.getIdentifier(showActions)),
      );
      expect(token.label, contains('Door'));

      token.owner!.performAction(
        token.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(showActions),
      );
      await app.tester.pumpAndSettle();

      for (final label in [l10n.delete, l10n.edit]) {
        expect(
          app.tester.getSemantics(find.text(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
            isFocusable: true,
            hasFocusAction: true,
          ),
          reason: label,
        );
      }
      handle.dispose();
    },
  );

  appTest(
    'every tappable element of the settings and of the manual token entry '
    'has a label',
    (app) async {
      final handle = app.tester.ensureSemantics();
      await startWithHotpToken(app);

      for (final page in [
        l10n.a11ySettingsButton,
        l10n.a11yAddTokenManuallyButton,
      ]) {
        await app.tester.tap(find.bySemanticsLabel(page));
        await app.tester.pumpAndSettle();
        await expectLater(
          app.tester,
          meetsGuideline(labeledTapTargetGuideline),
          reason: page,
        );
        await app.tester.pageBack();
        await app.tester.pumpAndSettle();
      }
      handle.dispose();
    },
  );

  appTest(
    'settings that cannot be used are announced as disabled, and a switch '
    'with the name of its setting',
    (app) async {
      final handle = app.tester.ensureSemantics();
      await startWithHotpToken(app);
      await app.tester.tap(find.bySemanticsLabel(l10n.a11ySettingsButton));
      await app.tester.pumpAndSettle();

      // Without push tokens and containers there is nothing to open there.
      for (final title in [l10n.pushToken, l10n.container]) {
        final nodes = nodesLabeled(app.tester, title);
        expect(nodes, hasLength(1), reason: title);
        final flags = nodes.single.getSemanticsData().flagsCollection;
        expect(flags.isEnabled, Tristate.isFalse, reason: title);
      }

      final screenshots = nodesLabeled(app.tester, l10n.allowScreenshotsTitle);
      expect(screenshots, hasLength(1));
      final flags = screenshots.single.getSemanticsData().flagsCollection;
      expect(flags.isToggled, isNot(Tristate.none));
      handle.dispose();
    },
  );

  Finder inDialog(Type dialog, Finder finder) =>
      find.descendant(of: find.byType(dialog), matching: finder);

  /// Lets a dialog finish opening, its semantics follow a frame later.
  Future<void> settleDialog(AppHarness app) async {
    for (var i = 0; i < 10; i++) {
      await app.tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> expectAllLabeled(AppHarness app, String screen) => expectLater(
    app.tester,
    meetsGuideline(labeledTapTargetGuideline),
    reason: screen,
  );

  appTest('every tappable element of a push request and of the push token view '
      'has a label, and a push token is announced by its name', (app) async {
    final handle = app.tester.ensureSemantics();
    final push = FakePushEndpoint(FakePushServer.advertising(), app.backend);
    app.storage.putToken(push.enrolledToken());
    await app.storage.setPreference('KEY_HIDE_PUSH_TOKENS', true);
    push.queueChallenge(title: 'VPN', question: 'Log in to the VPN?');
    await app.start();

    await app.pumpUntilFound(find.byType(PushDefaultDialog));
    await settleDialog(app);
    await expectAllLabeled(app, 'push request');
    await app.tap(inDialog(PushDefaultDialog, find.text(l10n.decline)));
    await app.pumpUntilFound(find.byType(PushDeclineConfirmDialog));
    await settleDialog(app);
    await expectAllLabeled(app, 'decline confirmation');
    await app.tap(inDialog(PushDeclineConfirmDialog, find.text(l10n.yes)));
    await app.pumpUntilGone(find.byType(PushDefaultDialog));
    await app.tester.pumpAndSettle();

    await app.tester.tap(find.bySemanticsLabel(l10n.a11yPushTokensButton));
    await app.tester.pumpAndSettle();
    await expectAllLabeled(app, 'push token view');
    expect(
      allNodes(
        app.tester,
      ).where((node) => node.label.contains(l10n.containerSerial)),
      isEmpty,
    );
    handle.dispose();
  });

  appTest(
    'every tappable element of the container dialogs and of the container '
    'view has a label, and a dialog title is no close button',
    (app) async {
      final handle = app.tester.ensureSemantics();
      final server = FakeContainerServer(
        app.backend,
        tokens: [
          FakeContainerToken.hotp(
            serial: 'OATH0001D00R',
            secret: List.filled(20, 0x31),
          ),
        ],
      );
      await app.start();

      app.platform.appLinks.open(server.registrationLink());
      for (final (dialog, button) in [
        (ContainerShowContainerUrlDialog, l10n.ok),
        (ContainerSendDeviceInfosDialog, l10n.no),
      ]) {
        await app.pumpUntilFound(find.byType(dialog));
        await settleDialog(app);
        await expectAllLabeled(app, '$dialog');
        await app.tap(inDialog(dialog, find.text(button)));
      }

      await app.pumpUntilFound(find.byType(ContainerSyncResultDialog));
      await settleDialog(app);
      await expectAllLabeled(app, 'sync result');
      final nodes = allNodes(app.tester);
      final close = nodes.where((n) => n.getSemanticsData().tooltip == 'Close');
      expect(close, hasLength(1));
      expect(close.single.getSemanticsData().flagsCollection.isButton, isTrue);
      final title = nodes.where(
        (n) => n.label.startsWith('Synchronise container'),
      );
      expect(title, hasLength(1));
      expect(
        title.single.getSemanticsData().flagsCollection.isButton,
        isFalse,
        reason: 'the title is announced as text, not as the close button',
      );
      await app.tap(inDialog(ContainerSyncResultDialog, find.text(l10n.ok)));
      await app.pumpUntilGone(find.byType(ContainerSyncResultDialog));
      await app.tester.pumpAndSettle();

      await app.tester.tap(find.bySemanticsLabel(l10n.a11ySettingsButton));
      await app.tester.pumpAndSettle();
      await app.tester.tap(find.text(l10n.container));
      await app.tester.pumpAndSettle();
      await expectAllLabeled(app, 'container view');
      handle.dispose();
    },
  );
}
