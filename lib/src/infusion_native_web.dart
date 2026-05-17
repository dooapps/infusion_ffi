import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:infusion_ffi/src/infusion_types.dart';
import 'package:infusion_ffi/src/infusion_wasm_runtime.dart';

class InfusionNative {
  static Future<VaultHandle> newVault(Map<String, Object?> cfg) async {
    final runtime = await InfusionWasmRuntime.instance();
    final jsonReq = Uint8List.fromList(utf8.encode(jsonEncode(cfg)));

    return runtime.withBytes(jsonReq, (configPtr, configLen) {
      return runtime.withAlloc(4, (outHandlePtr) {
        final rc = runtime.callInt('infusion_wasm_new', [
          configPtr.toJS,
          configLen.toJS,
          outHandlePtr.toJS,
        ]);
        runtime.throwIfError(rc);
        return VaultHandle(runtime.readUint32(outHandlePtr));
      });
    });
  }

  static Future<void> freeVault(VaultHandle ctx) async {
    final runtime = await InfusionWasmRuntime.instance();
    final handle = ctx.raw as int;
    final rc = runtime.callInt('infusion_wasm_free_vault', [handle.toJS]);
    runtime.throwIfError(rc);
  }

  static Future<(Uint8List frame, Uint8List cid)> seal({
    required VaultHandle ctx,
    required int policyId,
    required Uint8List metaJson,
    required Uint8List plaintext,
  }) async {
    final runtime = await InfusionWasmRuntime.instance();
    final handle = ctx.raw as int;
    final policyBytes = Uint8List(4)
      ..buffer.asByteData().setUint32(0, policyId, Endian.little);

    return runtime.withBytes(policyBytes, (policyPtr, policyLen) {
      return runtime.withBytes(metaJson, (metaPtr, metaLen) {
        return runtime.withBytes(plaintext, (dataPtr, dataLen) {
          return runtime.withAlloc(8, (outFramePtr) {
            return runtime.withAlloc(32, (outCidPtr) {
              final rc = runtime.callInt('infusion_wasm_seal', [
                handle.toJS,
                policyPtr.toJS,
                policyLen.toJS,
                metaPtr.toJS,
                metaLen.toJS,
                dataPtr.toJS,
                dataLen.toJS,
                outFramePtr.toJS,
                outCidPtr.toJS,
              ]);
              runtime.throwIfError(rc);
              final frame = runtime.takeInfBuf(outFramePtr);
              final cid = runtime.readBytes(outCidPtr, 32);
              return (frame, cid);
            });
          });
        });
      });
    });
  }

  static Future<(bool ok, int reason, Uint8List cid)> verify(
    Uint8List frame,
  ) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(frame, (framePtr, frameLen) {
      return runtime.withAlloc(32, (cidPtr) {
        return runtime.withAlloc(4, (okPtr) {
          return runtime.withAlloc(4, (reasonPtr) {
            final rc = runtime.callInt('infusion_wasm_verify', [
              framePtr.toJS,
              frameLen.toJS,
              cidPtr.toJS,
              okPtr.toJS,
              reasonPtr.toJS,
            ]);
            runtime.throwIfError(rc);
            return (
              runtime.readInt32(okPtr) != 0,
              runtime.readInt32(reasonPtr),
              runtime.readBytes(cidPtr, 32),
            );
          });
        });
      });
    });
  }

  static Future<Uint8List> open({
    required VaultHandle ctx,
    required Uint8List frame,
    Uint8List? token,
  }) async {
    final runtime = await InfusionWasmRuntime.instance();
    final handle = ctx.raw as int;
    final capToken = token ?? Uint8List(0);

    return runtime.withBytes(frame, (framePtr, frameLen) {
      return runtime.withBytes(capToken, (tokenPtr, tokenLen) {
        return runtime.withAlloc(8, (outPtr) {
          final rc = runtime.callInt('infusion_wasm_open', [
            handle.toJS,
            framePtr.toJS,
            frameLen.toJS,
            tokenPtr.toJS,
            tokenLen.toJS,
            outPtr.toJS,
          ]);
          runtime.throwIfError(rc);
          return runtime.takeInfBuf(outPtr);
        });
      });
    });
  }

  static Future<Uint8List> openWithRequester({
    required VaultHandle ctx,
    required Uint8List frame,
    required Uint8List token,
    required Uint8List requesterPub32,
  }) async {
    final runtime = await InfusionWasmRuntime.instance();
    final handle = ctx.raw as int;

    return runtime.withBytes(frame, (framePtr, frameLen) {
      return runtime.withBytes(token, (tokenPtr, tokenLen) {
        return runtime.withBytes(requesterPub32, (requesterPtr, _) {
          return runtime.withAlloc(8, (outPtr) {
            final rc = runtime.callInt('infusion_wasm_open_with_requester', [
              handle.toJS,
              framePtr.toJS,
              frameLen.toJS,
              tokenPtr.toJS,
              tokenLen.toJS,
              requesterPtr.toJS,
              outPtr.toJS,
            ]);
            runtime.throwIfError(rc);
            return runtime.takeInfBuf(outPtr);
          });
        });
      });
    });
  }

  static Future<Uint8List> capIssue({
    required VaultHandle ctx,
    required Uint8List scopeCid32,
    required int rights,
    required int expiresAtUnix,
    required Uint8List delegatePub32,
  }) async {
    final runtime = await InfusionWasmRuntime.instance();
    final handle = ctx.raw as int;

    return runtime.withBytes(scopeCid32, (scopePtr, _) {
      return runtime.withBytes(delegatePub32, (delegatePtr, _) {
        return runtime.withAlloc(8, (outPtr) {
          final rc = runtime.callInt('infusion_wasm_cap_issue', [
            handle.toJS,
            scopePtr.toJS,
            rights.toJS,
            expiresAtUnix.toDouble().toJS,
            delegatePtr.toJS,
            outPtr.toJS,
          ]);
          runtime.throwIfError(rc);
          return runtime.takeInfBuf(outPtr);
        });
      });
    });
  }

  static Future<bool> capVerify({
    required Uint8List capToken,
    required Uint8List requesterPub32,
  }) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(capToken, (capPtr, capLen) {
      return runtime.withBytes(requesterPub32, (reqPtr, _) {
        return runtime.withAlloc(4, (outOkPtr) {
          final rc = runtime.callInt('infusion_wasm_cap_verify', [
            capPtr.toJS,
            capLen.toJS,
            reqPtr.toJS,
            outOkPtr.toJS,
          ]);
          runtime.throwIfError(rc);
          return runtime.readInt32(outOkPtr) != 0;
        });
      });
    });
  }

  static Future<bool> capVerifySelf({
    required Uint8List capToken,
  }) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(capToken, (capPtr, capLen) {
      return runtime.withAlloc(4, (outOkPtr) {
        final rc = runtime.callInt('infusion_wasm_cap_verify_self', [
          capPtr.toJS,
          capLen.toJS,
          outOkPtr.toJS,
        ]);
        runtime.throwIfError(rc);
        return runtime.readInt32(outOkPtr) != 0;
      });
    });
  }

  static Future<Uint8List> deriveKey({
    required VaultHandle ctx,
    required Uint8List contextInfo,
  }) async {
    final runtime = await InfusionWasmRuntime.instance();
    final handle = ctx.raw as int;

    return runtime.withBytes(contextInfo, (infoPtr, infoLen) {
      return runtime.withAlloc(32, (outPtr) {
        final rc = runtime.callInt('infusion_wasm_derive_key', [
          handle.toJS,
          infoPtr.toJS,
          infoLen.toJS,
          outPtr.toJS,
        ]);
        runtime.throwIfError(rc);
        return runtime.readBytes(outPtr, 32);
      });
    });
  }

  static Future<String> mnemonicGenerate(int wordCount) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withAlloc(8, (outPtr) {
      final rc = runtime.callInt('infusion_wasm_mnemonic_generate', [
        wordCount.toJS,
        outPtr.toJS,
      ]);
      runtime.throwIfError(rc);
      return utf8.decode(runtime.takeInfBuf(outPtr));
    });
  }

  static Future<String> mnemonicRestore(Uint8List phraseBytes) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(phraseBytes, (phrasePtr, phraseLen) {
      return runtime.withAlloc(8, (outPtr) {
        final rc = runtime.callInt('infusion_wasm_mnemonic_restore', [
          phrasePtr.toJS,
          phraseLen.toJS,
          outPtr.toJS,
        ]);
        runtime.throwIfError(rc);
        return utf8.decode(runtime.takeInfBuf(outPtr));
      });
    });
  }

  static Future<Uint8List> blindIndex({
    required VaultHandle ctx,
    required String term,
  }) async {
    final runtime = await InfusionWasmRuntime.instance();
    final handle = ctx.raw as int;
    final termBytes = Uint8List.fromList(utf8.encode(term));

    return runtime.withBytes(termBytes, (termPtr, termLen) {
      return runtime.withAlloc(32, (outPtr) {
        final rc = runtime.callInt('infusion_wasm_blind_index', [
          handle.toJS,
          termPtr.toJS,
          termLen.toJS,
          outPtr.toJS,
        ]);
        runtime.throwIfError(rc);
        return runtime.readBytes(outPtr, 32);
      });
    });
  }

  static Future<Uint8List> cid(Uint8List data) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(data, (dataPtr, dataLen) {
      return runtime.withAlloc(32, (outPtr) {
        final rc = runtime.callInt('infusion_wasm_cid', [
          dataPtr.toJS,
          dataLen.toJS,
          outPtr.toJS,
        ]);
        runtime.throwIfError(rc);
        return runtime.readBytes(outPtr, 32);
      });
    });
  }

  static Future<Uint8List> sign(Uint8List seed32, Uint8List msg) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(seed32, (seedPtr, _) {
      return runtime.withBytes(msg, (msgPtr, msgLen) {
        return runtime.withAlloc(64, (outPtr) {
          final rc = runtime.callInt('infusion_wasm_sign', [
            seedPtr.toJS,
            msgPtr.toJS,
            msgLen.toJS,
            outPtr.toJS,
          ]);
          runtime.throwIfError(rc);
          return runtime.readBytes(outPtr, 64);
        });
      });
    });
  }

  static Future<bool> verifySig(
    Uint8List pub32,
    Uint8List msg,
    Uint8List sig64,
  ) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(pub32, (pubPtr, _) {
      return runtime.withBytes(msg, (msgPtr, msgLen) {
        return runtime.withBytes(sig64, (sigPtr, _) {
          return runtime.withAlloc(4, (outOkPtr) {
            final rc = runtime.callInt('infusion_wasm_verify_sig', [
              pubPtr.toJS,
              msgPtr.toJS,
              msgLen.toJS,
              sigPtr.toJS,
              outOkPtr.toJS,
            ]);
            runtime.throwIfError(rc);
            return runtime.readInt32(outOkPtr) != 0;
          });
        });
      });
    });
  }

  static Future<Uint8List> derivePubkey(Uint8List seed32) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(seed32, (seedPtr, _) {
      return runtime.withAlloc(32, (outPtr) {
        final rc = runtime.callInt('infusion_wasm_derive_pubkey', [
          seedPtr.toJS,
          outPtr.toJS,
        ]);
        runtime.throwIfError(rc);
        return runtime.readBytes(outPtr, 32);
      });
    });
  }

  static Future<Uint8List> sha256(Uint8List data) async {
    final runtime = await InfusionWasmRuntime.instance();
    return runtime.withBytes(data, (dataPtr, dataLen) {
      return runtime.withAlloc(32, (outPtr) {
        final rc = runtime.callInt('infusion_wasm_sha256', [
          dataPtr.toJS,
          dataLen.toJS,
          outPtr.toJS,
        ]);
        runtime.throwIfError(rc);
        return runtime.readBytes(outPtr, 32);
      });
    });
  }
}
