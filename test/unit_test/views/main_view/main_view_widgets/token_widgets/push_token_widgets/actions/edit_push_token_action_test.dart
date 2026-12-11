import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privacyidea_authenticator/model/enums/push_key_algorithm.dart';
import 'package:privacyidea_authenticator/model/enums/push_token_rollout_state.dart';
import 'package:privacyidea_authenticator/model/tokens/push_token.dart';
import 'package:privacyidea_authenticator/utils/push_key_utils.dart';

import '../../../../../../../integration/harness/app_harness.dart';
import '../../../../../../model/fake_push_server.dart';

/// Opens the edit dialog of the only token tile.
Future<void> _openEditDialog(AppHarness app) async {
  await app.pumpUntilFound(find.byType(Slidable), reason: 'the token tile');
  await app.tester.fling(
    find.byType(Slidable).first,
    const Offset(-300, 0),
    1000,
    warnIfMissed: false,
  );
  await app.settle();
  await app.tap(find.text(l10n.edit));
  await app.pumpUntilFound(
    find.text(l10n.tokenDetails),
    reason: 'the edit dialog',
  );
  await app.tap(find.text(l10n.tokenDetails));
  await app.pumpUntilFound(
    find.textContaining(l10n.publicKey),
    reason: 'the token details',
  );
}

void main() {
  group('EditPushTokenAction', () {
    appTest('the public key title names an ECDSA P-256 key', (app) async {
      final tokenKeys = const PushKeyUtils().generateKeyPair();
      final serverKeys = const PushKeyUtils().generateKeyPair();
      final token =
          PushToken(
                serial: 'live-check-ec-push',
                id: 'live-check-ec-push',
                label: 'live-check EC push',
                issuer: 'live-check',
                url: Uri.parse('https://pi.example.org/ttype/push'),
                isRolledOut: true,
                rolloutState: PushTokenRollOutState.rolloutComplete,
                keyAlgorithm: PushKeyAlgorithm.secp256r1,
              )
              .withPrivateTokenKey(tokenKeys.privateKey)
              .withPublicTokenKey(tokenKeys.publicKey)
              .withPublicServerKey(serverKeys.publicKey);
      app.storage.putToken(token);
      await app.start();

      await _openEditDialog(app);

      expect(find.text('${l10n.publicKey} (ECDSA P-256)'), findsOneWidget);
    });

    appTest('the public key title has no key type without a token key', (
      app,
    ) async {
      // A token enrolled before version 3 has only the server key and no url.
      final token = PushToken(
        serial: 'live-check-keyless-push',
        id: 'live-check-keyless-push',
        label: 'live-check keyless push',
        issuer: 'live-check',
        isRolledOut: true,
        rolloutState: PushTokenRollOutState.rolloutComplete,
      ).withPublicServerKey(FakePushServer.advertising().keyPair.publicKey);
      app.storage.putToken(token);
      await app.start();

      await _openEditDialog(app);

      expect(find.text(l10n.publicKey), findsOneWidget);
      expect(find.textContaining('ECDSA'), findsNothing);
    });
  });
}
