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

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privacyidea_authenticator/model/enums/algorithms.dart';
import 'package:privacyidea_authenticator/model/tokens/hotp_token.dart';
import 'package:privacyidea_authenticator/views/main_view/main_view_widgets/token_widgets/hotp_token_widgets/hotp_token_widget_tile.dart';

import 'harness/app_harness.dart';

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
  List<SemanticsNode> nodesLabeled(WidgetTester tester, String label) {
    final found = <SemanticsNode>[];
    bool visit(SemanticsNode node) {
      if (node.label == label) found.add(node);
      node.visitChildren(visit);
      return true;
    }

    for (final view in tester.binding.renderViews) {
      final root = view.owner?.semanticsOwner?.rootSemanticsNode;
      if (root != null) visit(root);
    }
    return found;
  }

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
}
