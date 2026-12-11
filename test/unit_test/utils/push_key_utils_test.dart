import 'dart:convert';
import 'dart:typed_data';

import 'package:basic_utils/basic_utils.dart' show CryptoUtils;
import 'package:flutter_test/flutter_test.dart';
import 'package:pointycastle/export.dart';
import 'package:privacyidea_authenticator/utils/helpers/base32_helper.dart';
import 'package:privacyidea_authenticator/utils/push_key_utils.dart';
import 'package:privacyidea_authenticator/utils/rsa_utils.dart';

// ---------------------------------------------------------------------------
// Static fixtures, generated with OpenSSL 3.2.1 (no key generation needed to
// check what a Python/OpenSSL server sends and expects):
//   openssl ecparam -name prime256v1 -genkey -noout        (SEC1 private key)
//   openssl ec -pubout                                      (SubjectPublicKeyInfo)
//   openssl dgst -sha256 -sign key.pem msg | base64        (DER ECDSA signature)
// ---------------------------------------------------------------------------

/// SubjectPublicKeyInfo of a P-256 key, base64 without PEM header, as the
/// server sends it in `detail.public_key`.
const _p256Spki =
    'MFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEY0ez7m6JbW4zs/7ldJpjUceejBzd'
    'H/nCEMJzorb65GlXChmJ1LVPnkw7eaohQizLVMJYnz7YMsIKvZfSsR1pPw==';

/// SubjectPublicKeyInfo of a P-384 key.
const _p384Spki =
    'MHYwEAYHKoZIzj0CAQYFK4EEACIDYgAEHivc7BQhQJCz30DmfxJ+cSvyfgdsslTK'
    'EEWsfBKAzaED0huyHCHGCRiCKCds7Yjr/gMl6lbFDUAodo/cNDf5Is3qKK/vTu52'
    'p+5QyVVyabQaK/t+ovQseFKfa+dd9wWd';

/// SubjectPublicKeyInfo of an RSA 4096 key.
const _rsaSpki =
    'MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCA'
    'gEAwdxugfnlsrd3rwZsEvI8GzEF4BtGEK3+vXRWVv43Z0Itn9NAtN5TWYgUkI/1RdI'
    'ahWSZ8xM8vqza3Vb6SzI/vzw4O22TvFwNGDQcwIpxf/I0Iow+U/0uA0VFH2nPdyeJw'
    'eNjEFaPkIZEHSyJ0CUtNS2umXpx4IyUN2R9Xve4OddbUpfTFPDYdcOiqPn1IkVLan/'
    't1fyEggabsk0Mdig+lK6JEd3keU1o9cOyHeiplOrmS5mNLV2Alz6Es+gvbvsMkXKvJ'
    'rZ3+f8eVvRMNUgS/UfgIgPflUvUgxhlDCmCs/brZeZMhrUbWN00URdrfRT3xdSmNUV'
    '10LPryk/l9quG8Phn8MKE1cKEEGWcBkuvF0v/f9DqMh6hsXea86oA//bYZM8Nb+mut'
    'EjXSAi5AJxfryci0MGbL5jZaO8a2yfx41f84forxMReBCATDQIzSagMK9Ixln/h/U2'
    'KZarenD6rB1rAd0pQLjXa9GMdfBJdImW3LYNpDaPuV/MPQOGRa851gCTf9Ha7rZl67'
    'ekTgwlEAskZOp6NQz8ZdCl4oc7gaTGjFttBmH1TZtKtkpuvhqXv3Ige6XCzBH40+HC'
    'nuwUCqJvPlKJHd/ikm2OfQS+BsPH8HDvrQGQyHyzBzV20oRfNGPIXVOXc9AEIJAPxB'
    'QYQE2aoTR+l7N4On4x59z8qU1UCAwEAAQ==';

/// A message signed by OpenSSL with the private key of [_p256Spki].
const _message =
    'nonce123|2024-01-01T00:00:00+00:00|CONT0001|https://pi.example.com/container/register';

/// SHA-256/ECDSA signature of [_message], DER, base64, made by OpenSSL.
const _opensslSignature =
    'MEUCIQDeJ8Zk7GSgV5qCfGdZD2+1WPTo4grFTeFG1U9jXAxlOwIgejJrHjn4JYdwudpNjFOlDt4CxvR+w6opEIwlSfHaZCo=';

/// A key type that is neither EC nor RSA.
class _OtherPublicKey implements PublicKey {}

void main() {
  const pushKeyUtils = PushKeyUtils();
  final messageBytes = Uint8List.fromList(utf8.encode(_message));
  final opensslSignature = base64.decode(_opensslSignature);

  group('decodePublicKey', () {
    test('reads the P-256 key of a server', () {
      final key = pushKeyUtils.decodePublicKey(_p256Spki);

      expect(pushKeyUtils.encodePublicKey(key), _p256Spki);
    });

    test('ignores whitespace and line breaks in the key', () {
      final wrapped =
          '${_p256Spki.substring(0, 64)}\n${_p256Spki.substring(64)} \r\n';

      expect(
        pushKeyUtils.encodePublicKey(pushKeyUtils.decodePublicKey(wrapped)),
        _p256Spki,
      );
    });

    test('rejects a key of another curve', () {
      expect(
        () => pushKeyUtils.decodePublicKey(_p384Spki),
        throwsArgumentError,
      );
    });

    test('rejects an RSA key', () {
      expect(() => pushKeyUtils.decodePublicKey(_rsaSpki), throwsArgumentError);
    });

    test('rejects text that is not a key', () {
      expect(
        () => pushKeyUtils.decodePublicKey('bGl2ZS1jaGVjay1ub3Qta2V5'),
        throwsArgumentError,
      );
    });

    test('rejects a point that is not on the curve', () {
      final spki = base64.decode(_p256Spki);
      // The last byte belongs to the y coordinate of the uncompressed point.
      spki[spki.length - 1] ^= 0x01;

      expect(
        () => pushKeyUtils.decodePublicKey(base64.encode(spki)),
        throwsArgumentError,
      );
    });

    test('rejects a compressed point', () {
      final spki = base64.decode(_p256Spki);
      // The uncompressed point 04 || x || y is the last 65 bytes.
      final x = spki.sublist(spki.length - 64, spki.length - 32);
      final yIsOdd = spki.last.isOdd;
      // SubjectPublicKeyInfo of a P-256 key with a 33 byte compressed point.
      final compressedSpki = Uint8List.fromList([
        0x30, 0x39, 0x30, 0x13, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, //
        0x02, 0x01, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x03, 0x01, //
        0x07, 0x03, 0x22, 0x00, yIsOdd ? 0x03 : 0x02, ...x,
      ]);

      expect(
        () => pushKeyUtils.decodePublicKey(base64.encode(compressedSpki)),
        throwsArgumentError,
      );
    });
  });

  group('encodePublicKey', () {
    test('writes a SubjectPublicKeyInfo without PEM header', () {
      final publicKey = pushKeyUtils.generateKeyPair().publicKey;

      final encoded = pushKeyUtils.encodePublicKey(publicKey);

      expect(encoded, isNot(contains('-----')));
      expect(encoded, isNot(contains('\n')));
      expect(pushKeyUtils.decodePublicKey(encoded).Q, publicKey.Q);
    });
  });

  group('verify', () {
    test('accepts a signature made by OpenSSL', () {
      final key = pushKeyUtils.decodePublicKey(_p256Spki);

      expect(pushKeyUtils.verify(key, messageBytes, opensslSignature), isTrue);
    });

    test('rejects the signature for another message', () {
      final key = pushKeyUtils.decodePublicKey(_p256Spki);
      final otherMessage = Uint8List.fromList(utf8.encode('$_message|x'));

      expect(pushKeyUtils.verify(key, otherMessage, opensslSignature), isFalse);
    });

    test('returns false for bytes that are not a DER signature', () {
      final key = pushKeyUtils.decodePublicKey(_p256Spki);

      expect(
        pushKeyUtils.verify(key, messageBytes, Uint8List.fromList([1, 2, 3])),
        isFalse,
      );
    });
  });

  group('sign', () {
    test('writes a DER signature that verifies with the public key', () {
      final keyPair = pushKeyUtils.generateKeyPair();

      final signature = pushKeyUtils.sign(keyPair.privateKey, messageBytes);

      expect(signature.first, 0x30, reason: 'a DER SEQUENCE');
      expect(
        CryptoUtils.ecVerify(
          keyPair.publicKey,
          messageBytes,
          CryptoUtils.ecSignatureFromDerBytes(signature),
          algorithm: 'SHA-256/ECDSA',
        ),
        isTrue,
      );
    });

    test('createBase32Signature is the DER signature in base32', () {
      final keyPair = pushKeyUtils.generateKeyPair();

      final signature = pushKeyUtils.createBase32Signature(
        keyPair.privateKey,
        messageBytes,
      );

      expect(
        pushKeyUtils.verify(
          keyPair.publicKey,
          messageBytes,
          base32Decode(signature),
        ),
        isTrue,
      );
    });
  });

  group('verifyServerSignature', () {
    test('checks a P-256 server key with ECDSA', () {
      final key = pushKeyUtils.decodePublicKey(_p256Spki);

      expect(
        verifyServerSignature(
          key,
          messageBytes,
          opensslSignature,
          rsaUtils: const RsaUtils(),
        ),
        isTrue,
      );
    });

    test('returns false for a key that is neither EC nor RSA', () {
      expect(
        verifyServerSignature(
          _OtherPublicKey(),
          messageBytes,
          opensslSignature,
          rsaUtils: const RsaUtils(),
        ),
        isFalse,
      );
    });
  });
}
