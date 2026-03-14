import 'package:flutter/foundation.dart';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:infusion_ffi/infusion_ffi.dart';

// Mock loader or ensure build?
// For this test to run, we need the dylib.
// Assuming the user will run this in an environment where `cargo build` has run.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // We can't easily mock FFI without a lot of boilerplate or a mock library.
  // We will assume the library is loadable. If not, these tests will fail with Dylib not found.
  // This is acceptable for an integration test suite.

  group('InfusionFFI', () {
    setUpAll(() async {
      await InfusionLoader.load();
    });

    test('CID generation', () async {
      final data = Uint8List.fromList([1, 2, 3, 4]);
      // Verify that we can call cid
      try {
        final hash = await InfusionFFI.cid(data);
        expect(hash.length, 32);
      } catch (e) {
        rethrow;
      }
    });

    test('Sign, Verify and DerivePubkey', () async {
      final seed = Uint8List(32);
      for (var i = 0; i < 32; i++) {
        seed[i] = i;
      }

      // 1. Derive Pub
      final pub = await InfusionFFI.derivePubkey(seed);
      expect(pub.length, 32);

      // 2. Sign
      final msg = Uint8List.fromList([0xDE, 0xAD, 0xBE, 0xEF]);
      final sig = await InfusionFFI.signWithSeed(seed, msg);
      expect(sig.length, 64);

      // 3. Verify
      final ok =
          await InfusionFFI.verifySignature(pub32: pub, msg: msg, sig64: sig);
      expect(ok, isTrue);

      // 4. Verify tampering
      final badSig = Uint8List.fromList(sig);
      badSig[0] ^= 0xFF;
      final okBad = await InfusionFFI.verifySignature(
          pub32: pub, msg: msg, sig64: badSig);
      expect(okBad, isFalse);
    });

    test('Mnemonic', () async {
      final m = await InfusionFFI.mnemonicGenerate();
      expect(m.split(' ').length, 12);

      final json = await InfusionFFI.mnemonicRestore(m);
      expect(json, contains('enc_key_hex'));
      expect(json, contains('sign_seed_hex'));
    });
  },
      skip: kIsWeb
          ? 'Use a real Flutter web app to validate Wasm loading; flutter_test on web may not serve package assets.'
          : false);
}
