import 'dart:typed_data';
import 'package:infusion_ffi/src/infusion_native.dart';

/// Thin, Dart-friendly wrapper over [InfusionNative].
///
/// This keeps the adapter API stable and decoupled from raw FFI shapes.
class InfusionFFI {
  Future<void> init({
    required String encKeyHex,
    required String signSeedHex,
    String? authorPubHex,
    String? ownerPubHex,
    String? requesterPubHex,
    String alg = 'ChaCha20',
  }) async {
    await InfusionNative.init({
      'alg': alg,
      'enc_key_hex': encKeyHex,
      'sign_seed_hex': signSeedHex,
      if (authorPubHex != null) 'author_pub_hex': authorPubHex,
      if (ownerPubHex != null) 'owner_pub_hex': ownerPubHex,
      if (requesterPubHex != null) 'requester_pub_hex': requesterPubHex,
    });
  }

  Future<Uint8List> seal({
    required Uint8List data,
    Uint8List? aad,
    required int policyId,
  }) async {
    final (frame, _) = await InfusionNative.seal(
      policyId: policyId,
      metaJson: aad ?? Uint8List(0),
      plaintext: data,
    );
    return frame;
  }

  Future<bool> verify(Uint8List frame) async {
    final vr = await verifyDetailed(frame);
    return vr.ok;
  }

  Future<Uint8List> open(Uint8List frame, {Uint8List? capToken}) async {
    return InfusionNative.open(frame, token: capToken);
  }

  Future<Uint8List> issueCap({
    required Uint8List scopeCid,
    required int rights,
    required int expTs,
    required Uint8List delegatedPub32,
  }) async {
    return InfusionNative.capIssue(
      scopeCid32: scopeCid,
      rights: rights,
      expiresAtUnix: expTs,
      delegatePub32: delegatedPub32,
    );
  }

  Future<Uint8List> deriveKey(Uint8List contextInfo) async {
    return InfusionNative.deriveKey(contextInfo);
  }

  // Detailed verification result to expose native reason code and CID.
  Future<VerifyResult> verifyDetailed(Uint8List frame) async {
    final (ok, code, cid) = await InfusionNative.verify(frame);
    return VerifyResult(ok: ok, code: code, cid: cid);
  }
}

class VerifyResult {
  final bool ok;
  final int code;
  final Uint8List cid;
  VerifyResult({required this.ok, required this.code, required this.cid});
}
