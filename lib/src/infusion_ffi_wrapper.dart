import 'dart:typed_data';
import 'dart:convert';
import 'dart:ffi' as ffi;
import 'package:infusion_ffi/src/infusion_native.dart';

/// Thin, Dart-friendly wrapper over [InfusionNative].
///
/// This wrapper now manages the lifecycle of a `VaultContext` handle.
/// You must call [dispose] when done.
class InfusionFFI {
  final ffi.Pointer<VaultContext> _handle;
  bool _disposed = false;

  InfusionFFI._(this._handle);

  /// Creates a new InfusionFFI instance with an active VaultContext.
  static Future<InfusionFFI> create({
    required String encKeyHex,
    required String signSeedHex,
    String? authorPubHex,
    String? ownerPubHex,
    String? requesterPubHex,
    String alg = 'ChaCha20',
  }) async {
    final ptr = await InfusionNative.newVault({
      'alg': alg,
      'enc_key_hex': encKeyHex,
      'sign_seed_hex': signSeedHex,
      if (authorPubHex != null) 'author_pub_hex': authorPubHex,
      if (ownerPubHex != null) 'owner_pub_hex': ownerPubHex,
      if (requesterPubHex != null) 'requester_pub_hex': requesterPubHex,
    });
    return InfusionFFI._(ptr);
  }

  /// Frees the underlying VaultContext memory.
  /// Must be called when the vault is no longer needed.
  Future<void> dispose() async {
    if (_disposed) return;
    await InfusionNative.freeVault(_handle);
    _disposed = true;
  }

  void _checkDisposed() {
    if (_disposed) throw StateError('InfusionFFI already disposed');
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

  /// Verifies either a sealed frame or a capability token.
  ///
  /// If the buffer looks like a Frame (based on the algorithm byte),
  /// this calls `infusion_verify` and checks the signature. Otherwise,
  /// it falls back to capability verification using `infusion_cap_verify_self`.
  Future<bool> verify(Uint8List data) async {
    // Frame layout: [ver, alg_id, kdf_ver, flags, ...]
    final isFrame =
        data.length >= 2 && (data[1] == 1 || data[1] == 2);
    if (isFrame) {
      final vr = await verifyDetailed(data);
      return vr.ok;
    }
    // Treat as capability token (CBOR-encoded CapToken)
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

  Future<bool> verifyCap({required Uint8List capToken, required Uint8List requesterPub32}) async {
    return InfusionNative.capVerify(capToken: capToken, requesterPub32: requesterPub32);
  }

  Future<Uint8List> deriveKey(Uint8List contextInfo) async {
    _checkDisposed();
    return InfusionNative.deriveKey(ctx: _handle, contextInfo: contextInfo);
  }

  /// Computes a deterministic blind index for a search term.
  /// Result is a 32-byte hash (HMAC-SHA256) keyed by a derived index key.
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

  // Detailed verification result to expose native reason code and CID.
  // Warning: This verify is stateless and does not check against the vault context.
  Future<VerifyResult> verifyDetailed(Uint8List frame) async {
    final (ok, code, cid) = await InfusionNative.verify(frame);
    return VerifyResult(ok: ok, code: code, cid: cid);
  }

  /// Computes a BLAKE3 CID for the given data using Infusion.
  static Future<Uint8List> cid(Uint8List data) {
    return InfusionNative.cid(data);
  }

  /// Signs a message using a 32-byte seed.
  static Future<Uint8List> signWithSeed(Uint8List seed32, Uint8List msg) {
    return InfusionNative.sign(seed32, msg);
  }

  /// Verifies an Ed25519 signature using Infusion.
  static Future<bool> verifySignature({
    required Uint8List pub32,
    required Uint8List msg,
    required Uint8List sig64,
  }) {
    return InfusionNative.verifySig(pub32, msg, sig64);
  }

  /// Derives the public key from a 32-byte signing seed.
  static Future<Uint8List> derivePubkey(Uint8List seed32) {
    return InfusionNative.derivePubkey(seed32);
  }
}

class VerifyResult {
  final bool ok;
  final int code;
  final Uint8List cid;
  VerifyResult({required this.ok, required this.code, required this.cid});
}
