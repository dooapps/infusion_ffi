import 'dart:convert';
import 'dart:typed_data';

import 'package:infusion_ffi/src/infusion_native_interface.dart';
import 'package:infusion_ffi/src/infusion_types.dart';

/// Thin, Dart-friendly wrapper over [InfusionNative].
///
/// This wrapper manages the lifecycle of an active vault handle.
/// You must call [dispose] when done.
class InfusionFFI {
  final VaultHandle _handle;
  bool _disposed = false;

  InfusionFFI._(this._handle);

  static Future<InfusionFFI> create({
    required String encKeyHex,
    required String signSeedHex,
    String? authorPubHex,
    String? ownerPubHex,
    String? requesterPubHex,
    String alg = 'ChaCha20',
  }) async {
    final handle = await InfusionNative.newVault({
      'alg': alg,
      'enc_key_hex': encKeyHex,
      'sign_seed_hex': signSeedHex,
      if (authorPubHex != null) 'author_pub_hex': authorPubHex,
      if (ownerPubHex != null) 'owner_pub_hex': ownerPubHex,
      if (requesterPubHex != null) 'requester_pub_hex': requesterPubHex,
    });
    return InfusionFFI._(handle);
  }

  Future<void> dispose() async {
    if (_disposed) {
      return;
    }
    await InfusionNative.freeVault(_handle);
    _disposed = true;
  }

  void _checkDisposed() {
    if (_disposed) {
      throw StateError('InfusionFFI already disposed');
    }
  }

  Future<Uint8List> seal({
    required Uint8List data,
    Uint8List? aad,
    required int policyId,
  }) async {
    _checkDisposed();
    final (frame, _) = await InfusionNative.seal(
      ctx: _handle,
      policyId: policyId,
      metaJson: aad ?? Uint8List(0),
      plaintext: data,
    );
    return frame;
  }

  Future<bool> verify(Uint8List data) async {
    final isFrame = data.length >= 2 && (data[1] == 1 || data[1] == 2);
    if (isFrame) {
      final vr = await verifyDetailed(data);
      return vr.ok;
    }
    return InfusionNative.capVerifySelf(capToken: data);
  }

  Future<Uint8List> open(Uint8List frame, {Uint8List? capToken}) async {
    _checkDisposed();
    return InfusionNative.open(ctx: _handle, frame: frame, token: capToken);
  }

  Future<Uint8List> issueCap({
    required Uint8List scopeCid,
    required int rights,
    required int expTs,
    required Uint8List delegatedPub32,
  }) async {
    _checkDisposed();
    return InfusionNative.capIssue(
      ctx: _handle,
      scopeCid32: scopeCid,
      rights: rights,
      expiresAtUnix: expTs,
      delegatePub32: delegatedPub32,
    );
  }

  Future<bool> verifyCap({
    required Uint8List capToken,
    required Uint8List requesterPub32,
  }) {
    return InfusionNative.capVerify(
      capToken: capToken,
      requesterPub32: requesterPub32,
    );
  }

  Future<Uint8List> deriveKey(Uint8List contextInfo) async {
    _checkDisposed();
    return InfusionNative.deriveKey(ctx: _handle, contextInfo: contextInfo);
  }

  Future<Uint8List> blindIndex(String term) async {
    _checkDisposed();
    return InfusionNative.blindIndex(ctx: _handle, term: term);
  }

  static Future<String> mnemonicGenerate({int wordCount = 12}) {
    return InfusionNative.mnemonicGenerate(wordCount);
  }

  static Future<String> mnemonicRestore(String phrase) {
    final bytes = Uint8List.fromList(utf8.encode(phrase));
    return InfusionNative.mnemonicRestore(bytes);
  }

  Future<VerifyResult> verifyDetailed(Uint8List frame) async {
    final (ok, code, cid) = await InfusionNative.verify(frame);
    return VerifyResult(ok: ok, code: code, cid: cid);
  }

  static Future<Uint8List> cid(Uint8List data) {
    return InfusionNative.cid(data);
  }

  static Future<Uint8List> signWithSeed(Uint8List seed32, Uint8List msg) {
    return InfusionNative.sign(seed32, msg);
  }

  static Future<bool> verifySignature({
    required Uint8List pub32,
    required Uint8List msg,
    required Uint8List sig64,
  }) {
    return InfusionNative.verifySig(pub32, msg, sig64);
  }

  static Future<Uint8List> derivePubkey(Uint8List seed32) {
    return InfusionNative.derivePubkey(seed32);
  }

  /// SHA-256 hash of [data] bytes.
  static Future<Uint8List> sha256(Uint8List data) {
    return InfusionNative.sha256(data);
  }

  /// SHA-256 of UTF-8 [input], returned as lowercase hex string.
  /// Used for protocol nonces (e.g. Apple OIDC).
  static Future<String> sha256Hex(String input) async {
    final bytes = Uint8List.fromList(utf8.encode(input));
    final hash = await InfusionNative.sha256(bytes);
    return hash.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

class VerifyResult {
  final bool ok;
  final int code;
  final Uint8List cid;

  VerifyResult({required this.ok, required this.code, required this.cid});
}
