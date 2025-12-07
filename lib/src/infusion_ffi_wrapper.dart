import 'dart:typed_data';
import 'package:infusion_ffi/src/infusion_native.dart';

/// Thin, Dart-friendly wrapper over [InfusionNative].
///
/// This keeps the adapter API stable and decoupled from raw FFI shapes.
class InfusionFFI {
  Future<void> init({required String aead, required String sig}) async {
    await InfusionNative.init({
      'aead': aead,
      'sig': sig,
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
