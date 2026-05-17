import 'dart:typed_data';

import 'package:infusion_ffi/src/infusion_types.dart';

class InfusionNative {
  static Future<VaultHandle> newVault(Map<String, Object?> cfg) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<void> freeVault(VaultHandle ctx) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<(Uint8List frame, Uint8List cid)> seal({
    required VaultHandle ctx,
    required int policyId,
    required Uint8List metaJson,
    required Uint8List plaintext,
  }) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<(bool ok, int reason, Uint8List cid)> verify(Uint8List frame) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> open({
    required VaultHandle ctx,
    required Uint8List frame,
    Uint8List? token,
  }) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> openWithRequester({
    required VaultHandle ctx,
    required Uint8List frame,
    required Uint8List token,
    required Uint8List requesterPub32,
  }) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> capIssue({
    required VaultHandle ctx,
    required Uint8List scopeCid32,
    required int rights,
    required int expiresAtUnix,
    required Uint8List delegatePub32,
  }) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<bool> capVerify({
    required Uint8List capToken,
    required Uint8List requesterPub32,
  }) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<bool> capVerifySelf({
    required Uint8List capToken,
  }) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> deriveKey({
    required VaultHandle ctx,
    required Uint8List contextInfo,
  }) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<String> mnemonicGenerate(int wordCount) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<String> mnemonicRestore(Uint8List phraseBytes) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> blindIndex({
    required VaultHandle ctx,
    required String term,
  }) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> cid(Uint8List data) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> sign(Uint8List seed32, Uint8List msg) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<bool> verifySig(
    Uint8List pub32,
    Uint8List msg,
    Uint8List sig64,
  ) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> derivePubkey(Uint8List seed32) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }

  static Future<Uint8List> sha256(Uint8List data) {
    throw UnsupportedError('InfusionNative is not available on this platform.');
  }
}
