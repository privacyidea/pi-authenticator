import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'harness/app_harness.dart';

const _failed = 'The screenshot setting could not be changed.';

void main() {
  appTest('a failed change of the screenshot setting is shown to the user', (app) async {
    await app.start();
    await app.settle();
    app.platform.noScreenshotResult = false;
    await app.tap(find.byIcon(Icons.settings));
    await app.settle();
    final title = find.text('Allow Screenshots');
    final tile = find.ancestor(of: title, matching: find.byType(ListTile)).first;
    final toggle = find.descendant(of: tile, matching: find.byType(Switch));
    bool switchValue() => app.tester.widget<Switch>(toggle).value;

    // Allow by the switch.
    await app.tap(toggle);
    await app.tap(find.text('Allow'));
    await app.settle();
    expect(find.text(_failed), findsOneWidget, reason: 'allow by switch');
    expect(switchValue(), isFalse);
    // The message stays visible for a few seconds, an equal one is only shown again after that.
    await app.settle(const Duration(seconds: 7));
    expect(find.text(_failed), findsNothing);

    // Allow by tapping the tile.
    await app.tap(title);
    await app.tap(find.text('Allow'));
    await app.settle();
    expect(find.text(_failed), findsOneWidget, reason: 'allow by tile');
    expect(switchValue(), isFalse);
    await app.settle(const Duration(seconds: 7));

    // Disallow by the switch, after allowing worked.
    app.platform.noScreenshotResult = true;
    await app.tap(toggle);
    await app.tap(find.text('Allow'));
    await app.settle();
    expect(switchValue(), isTrue);
    app.platform.noScreenshotResult = false;
    await app.tap(toggle);
    await app.settle();
    expect(find.text(_failed), findsOneWidget, reason: 'disallow by switch');
    expect(switchValue(), isTrue);
    await app.settle(const Duration(seconds: 7));
  });
}
