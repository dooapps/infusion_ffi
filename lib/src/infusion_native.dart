import 'dart:convert';
import 'dart:ffi' as ffi;

import 'package:ffi/ffi.dart' as pkgffi;
import 'package:flutter/foundation.dart';
import 'package:infusion_ffi/src/infusion_loader.dart';
import 'package:infusion_ffi/src/infusion_types.dart';

final class _InfSlice extends ffi.Struct {
  external ffi.Pointer<ffi.Uint8> ptr;

  @ffi.Uint32()
  external int len;
}

final class _InfBuf extends ffi.Struct {
  external ffi.Pointer<ffi.Uint8> ptr;

  @ffi.Uint32()
  external int len;
}

final class _VaultContext extends ffi.Opaque {}

typedef _NewC = ffi.Pointer<_VaultContext> Function(ffi.Pointer<_InfSlice>);
typedef _NewD = ffi.Pointer<_VaultContext> Function(ffi.Pointer<_InfSlice>);

typedef _FreeVaultC = ffi.Void Function(ffi.Pointer<_VaultContext>);
typedef _FreeVaultD = void Function(ffi.Pointer<_VaultContext>);

typedef _SealC = ffi.Int32 Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfBuf>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _SealD = int Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfBuf>,
  ffi.Pointer<ffi.Uint8>,
);

typedef _OpenC = ffi.Int32 Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfBuf>,
);
typedef _OpenD = int Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfBuf>,
);

typedef _OpenReqC = ffi.Int32 Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);
typedef _OpenReqD = int Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);

typedef _VerifyC = ffi.Int32 Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Int32>,
  ffi.Pointer<ffi.Int32>,
);
typedef _VerifyD = int Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Int32>,
  ffi.Pointer<ffi.Int32>,
);

typedef _CapIssueC = ffi.Int32 Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Uint32,
  ffi.Uint64,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);
typedef _CapIssueD = int Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<ffi.Uint8>,
  int,
  int,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);

typedef _FreeC = ffi.Void Function(ffi.Pointer<_InfBuf>);
typedef _FreeD = void Function(ffi.Pointer<_InfBuf>);

typedef _ErrC = ffi.Pointer<ffi.Char> Function();
typedef _ErrD = ffi.Pointer<ffi.Char> Function();

typedef _DeriveKeyC = ffi.Int32 Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _DeriveKeyD = int Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);

typedef _MnemonicGenerateC = ffi.Int32 Function(
  ffi.Uint32,
  ffi.Pointer<ffi.Pointer<pkgffi.Utf8>>,
);
typedef _MnemonicGenerateD = int Function(
  int,
  ffi.Pointer<ffi.Pointer<pkgffi.Utf8>>,
);

typedef _MnemonicRestoreC = ffi.Pointer<pkgffi.Utf8> Function(
  ffi.Pointer<_InfSlice>,
);
typedef _MnemonicRestoreD = ffi.Pointer<pkgffi.Utf8> Function(
  ffi.Pointer<_InfSlice>,
);

typedef _BlindIndexC = ffi.Int32 Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _BlindIndexD = int Function(
  ffi.Pointer<_VaultContext>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);

typedef _CapVerifyC = ffi.Int32 Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Int32>,
);
typedef _CapVerifyD = int Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Int32>,
);

typedef _CapVerifySelfC = ffi.Int32 Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Int32>,
);
typedef _CapVerifySelfD = int Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Int32>,
);

typedef _CidC = ffi.Int32 Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _CidD = int Function(ffi.Pointer<_InfSlice>, ffi.Pointer<ffi.Uint8>);

typedef _SignC = ffi.Int32 Function(
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _SignD = int Function(
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);

typedef _VerifySigC = ffi.Int32 Function(
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Int32>,
);
typedef _VerifySigD = int Function(
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Int32>,
);

typedef _DerivePubC = ffi.Int32 Function(
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _DerivePubD = int Function(
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Uint8>,
);

typedef _Sha256C = ffi.Int32 Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _Sha256D = int Function(
  ffi.Pointer<_InfSlice>,
  ffi.Pointer<ffi.Uint8>,
);

class InfusionNative {
  static Future<VaultHandle> newVault(Map<String, Object?> cfg) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_NewC, _NewD>('infusion_new');
    final jsonReq = jsonEncode(cfg);
    if (kDebugMode) {
      debugPrint(
        '🔐 Infusion: newVault config: ${jsonEncode(_redactedCfg(cfg))}',
      );
    }

    final bytes = Uint8List.fromList(utf8.encode(jsonReq));
    final sPtr = _allocSlice(bytes);
    try {
      final ptr = f(sPtr);
      if (ptr == ffi.nullptr) {
        throw StateError(_lastError(lib));
      }
      return VaultHandle(ptr);
    } finally {
      _releaseSlice(sPtr);
    }
  }

  static Future<void> freeVault(VaultHandle ctx) async {
    final lib = await InfusionLoader.load();
    final f =
        lib.lookupFunction<_FreeVaultC, _FreeVaultD>('infusion_free_vault');
    f(_ptrFromHandle(ctx));
  }

  static Future<(Uint8List frame, Uint8List cid)> seal({
    required VaultHandle ctx,
    required int policyId,
    required Uint8List metaJson,
    required Uint8List plaintext,
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_SealC, _SealD>('infusion_seal');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final outCid = pkgffi.calloc<ffi.Uint8>(32);
    final policyBytes = Uint8List(4)
      ..buffer.asByteData().setUint32(0, policyId, Endian.little);
    final pS = _allocSlice(policyBytes);
    final mS = _allocSlice(metaJson);
    final dS = _allocSlice(plaintext);

    try {
      final rc = f(_ptrFromHandle(ctx), pS, mS, dS, outBuf, outCid);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      final frame =
          Uint8List.fromList(outBuf.ref.ptr.asTypedList(outBuf.ref.len));
      final cid = Uint8List.fromList(outCid.asTypedList(32));
      _free(lib, outBuf);
      return (frame, cid);
    } finally {
      pkgffi.calloc.free(outBuf);
      pkgffi.calloc.free(outCid);
      _releaseSlice(pS);
      _releaseSlice(mS);
      _releaseSlice(dS);
    }
  }

  static Future<(bool ok, int reason, Uint8List cid)> verify(
    Uint8List frame,
  ) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_VerifyC, _VerifyD>('infusion_verify');
    final cidPtr = pkgffi.calloc<ffi.Uint8>(32);
    final okPtr = pkgffi.calloc<ffi.Int32>();
    final reasonPtr = pkgffi.calloc<ffi.Int32>();
    final sPtr = _allocSlice(frame);

    try {
      final rc = f(sPtr, cidPtr, okPtr, reasonPtr);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      final cid = Uint8List.fromList(cidPtr.asTypedList(32));
      return (okPtr.value != 0, reasonPtr.value, cid);
    } finally {
      pkgffi.calloc.free(cidPtr);
      pkgffi.calloc.free(okPtr);
      pkgffi.calloc.free(reasonPtr);
      _releaseSlice(sPtr);
    }
  }

  static Future<Uint8List> open({
    required VaultHandle ctx,
    required Uint8List frame,
    Uint8List? token,
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_OpenC, _OpenD>('infusion_open');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final sPtr = _allocSlice(frame);
    final tPtr = _allocSlice(token ?? Uint8List(0));

    try {
      final rc = f(_ptrFromHandle(ctx), sPtr, tPtr, outBuf);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      final clear =
          Uint8List.fromList(outBuf.ref.ptr.asTypedList(outBuf.ref.len));
      _free(lib, outBuf);
      return clear;
    } finally {
      pkgffi.calloc.free(outBuf);
      _releaseSlice(sPtr);
      _releaseSlice(tPtr);
    }
  }

  static Future<Uint8List> openWithRequester({
    required VaultHandle ctx,
    required Uint8List frame,
    required Uint8List token,
    required Uint8List requesterPub32,
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib
        .lookupFunction<_OpenReqC, _OpenReqD>('infusion_open_with_requester');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final sPtr = _allocSlice(frame);
    final tPtr = _allocSlice(token);
    final req = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, requesterPub32);

    try {
      final rc = f(_ptrFromHandle(ctx), sPtr, tPtr, req, outBuf);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      final clear =
          Uint8List.fromList(outBuf.ref.ptr.asTypedList(outBuf.ref.len));
      _free(lib, outBuf);
      return clear;
    } finally {
      pkgffi.calloc.free(outBuf);
      pkgffi.calloc.free(req);
      _releaseSlice(sPtr);
      _releaseSlice(tPtr);
    }
  }

  static Future<Uint8List> capIssue({
    required VaultHandle ctx,
    required Uint8List scopeCid32,
    required int rights,
    required int expiresAtUnix,
    required Uint8List delegatePub32,
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_CapIssueC, _CapIssueD>('infusion_cap_issue');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final scope = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, scopeCid32);
    final del = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, delegatePub32);

    try {
      final rc =
          f(_ptrFromHandle(ctx), scope, rights, expiresAtUnix, del, outBuf);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      final tok =
          Uint8List.fromList(outBuf.ref.ptr.asTypedList(outBuf.ref.len));
      _free(lib, outBuf);
      return tok;
    } finally {
      pkgffi.calloc.free(outBuf);
      pkgffi.calloc.free(scope);
      pkgffi.calloc.free(del);
    }
  }

  static Future<bool> capVerify({
    required Uint8List capToken,
    required Uint8List requesterPub32,
  }) async {
    final lib = await InfusionLoader.load();
    final f =
        lib.lookupFunction<_CapVerifyC, _CapVerifyD>('infusion_cap_verify');
    final sPtr = _allocSlice(capToken);
    final reqPtr = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, requesterPub32);
    final outOk = pkgffi.calloc<ffi.Int32>();

    try {
      final rc = f(sPtr, reqPtr, outOk);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return outOk.value != 0;
    } finally {
      _releaseSlice(sPtr);
      pkgffi.calloc.free(reqPtr);
      pkgffi.calloc.free(outOk);
    }
  }

  static Future<bool> capVerifySelf({
    required Uint8List capToken,
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_CapVerifySelfC, _CapVerifySelfD>(
      'infusion_cap_verify_self',
    );
    final sPtr = _allocSlice(capToken);
    final outOk = pkgffi.calloc<ffi.Int32>();

    try {
      final rc = f(sPtr, outOk);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return outOk.value != 0;
    } finally {
      _releaseSlice(sPtr);
      pkgffi.calloc.free(outOk);
    }
  }

  static Future<Uint8List> deriveKey({
    required VaultHandle ctx,
    required Uint8List contextInfo,
  }) async {
    final lib = await InfusionLoader.load();
    final f =
        lib.lookupFunction<_DeriveKeyC, _DeriveKeyD>('infusion_derive_key');
    final outKey = pkgffi.calloc<ffi.Uint8>(32);
    final infoPtr = _allocSlice(contextInfo);

    try {
      final rc = f(_ptrFromHandle(ctx), infoPtr, outKey);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return Uint8List.fromList(outKey.asTypedList(32));
    } finally {
      pkgffi.calloc.free(outKey);
      _releaseSlice(infoPtr);
    }
  }

  static Future<String> mnemonicGenerate(int wordCount) async {
    if (wordCount != 12 && wordCount != 24) {
      throw ArgumentError('wordCount must be 12 or 24');
    }
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_MnemonicGenerateC, _MnemonicGenerateD>(
      'infusion_mnemonic_generate',
    );

    final outPtr = pkgffi.calloc<ffi.Pointer<pkgffi.Utf8>>();
    try {
      final res = f(wordCount, outPtr);
      if (res != 0) {
        throw StateError('Mnemonic generation failed: $res');
      }
      final strPtr = outPtr.value;
      if (strPtr == ffi.nullptr) {
        throw StateError('Null mnemonic returned');
      }
      return strPtr.toDartString();
    } finally {
      pkgffi.calloc.free(outPtr);
    }
  }

  static Future<String> mnemonicRestore(Uint8List phraseBytes) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_MnemonicRestoreC, _MnemonicRestoreD>(
      'infusion_mnemonic_restore',
    );

    final sPtr = _allocSlice(phraseBytes);
    try {
      final ptr = f(sPtr);
      if (ptr == ffi.nullptr) {
        throw StateError(_lastError(lib));
      }
      return ptr.toDartString();
    } finally {
      _releaseSlice(sPtr);
    }
  }

  static Future<Uint8List> blindIndex({
    required VaultHandle ctx,
    required String term,
  }) async {
    final lib = await InfusionLoader.load();
    final f =
        lib.lookupFunction<_BlindIndexC, _BlindIndexD>('infusion_blind_index');
    final outHash = pkgffi.calloc<ffi.Uint8>(32);
    final termBytes = Uint8List.fromList(utf8.encode(term));
    final sPtr = _allocSlice(termBytes);

    try {
      final rc = f(_ptrFromHandle(ctx), sPtr, outHash);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return Uint8List.fromList(outHash.asTypedList(32));
    } finally {
      _releaseSlice(sPtr);
      pkgffi.calloc.free(outHash);
    }
  }

  static Future<Uint8List> cid(Uint8List data) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_CidC, _CidD>('infusion_cid');
    final outCid = pkgffi.calloc<ffi.Uint8>(32);
    final sPtr = _allocSlice(data);
    try {
      final rc = f(sPtr, outCid);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return Uint8List.fromList(outCid.asTypedList(32));
    } finally {
      _releaseSlice(sPtr);
      pkgffi.calloc.free(outCid);
    }
  }

  static Future<Uint8List> sign(Uint8List seed32, Uint8List msg) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_SignC, _SignD>('infusion_sign');
    final sPtr = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, seed32);
    final mPtr = _allocSlice(msg);
    final outSig = pkgffi.calloc<ffi.Uint8>(64);
    try {
      final rc = f(sPtr, mPtr, outSig);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return Uint8List.fromList(outSig.asTypedList(64));
    } finally {
      pkgffi.calloc.free(sPtr);
      _releaseSlice(mPtr);
      pkgffi.calloc.free(outSig);
    }
  }

  static Future<bool> verifySig(
    Uint8List pub32,
    Uint8List msg,
    Uint8List sig64,
  ) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_VerifySigC, _VerifySigD>(
      'infusion_verify_sig',
    );
    final pPtr = pkgffi.calloc<ffi.Uint8>(32)..asTypedList(32).setAll(0, pub32);
    final mPtr = _allocSlice(msg);
    final sPtr = pkgffi.calloc<ffi.Uint8>(64)..asTypedList(64).setAll(0, sig64);
    final outOk = pkgffi.calloc<ffi.Int32>();
    try {
      final rc = f(pPtr, mPtr, sPtr, outOk);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return outOk.value != 0;
    } finally {
      pkgffi.calloc.free(pPtr);
      _releaseSlice(mPtr);
      pkgffi.calloc.free(sPtr);
      pkgffi.calloc.free(outOk);
    }
  }

  static Future<Uint8List> derivePubkey(Uint8List seed32) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_DerivePubC, _DerivePubD>(
      'infusion_derive_pubkey',
    );
    final sPtr = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, seed32);
    final outPub = pkgffi.calloc<ffi.Uint8>(32);
    try {
      final rc = f(sPtr, outPub);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return Uint8List.fromList(outPub.asTypedList(32));
    } finally {
      pkgffi.calloc.free(sPtr);
      pkgffi.calloc.free(outPub);
    }
  }

  static Future<Uint8List> sha256(Uint8List data) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_Sha256C, _Sha256D>('infusion_sha256');
    final outHash = pkgffi.calloc<ffi.Uint8>(32);
    final sPtr = _allocSlice(data);
    try {
      final rc = f(sPtr, outHash);
      if (rc != 0) {
        throw StateError(_lastError(lib));
      }
      return Uint8List.fromList(outHash.asTypedList(32));
    } finally {
      _releaseSlice(sPtr);
      pkgffi.calloc.free(outHash);
    }
  }

  static ffi.Pointer<_VaultContext> _ptrFromHandle(VaultHandle ctx) {
    return ctx.raw as ffi.Pointer<_VaultContext>;
  }

  static ffi.Pointer<_InfSlice> _allocSlice(Uint8List data) {
    if (data.isEmpty) {
      final holder = pkgffi.calloc<_InfSlice>();
      holder.ref.ptr = ffi.nullptr;
      holder.ref.len = 0;
      return holder;
    }
    final p = pkgffi.calloc<ffi.Uint8>(data.length);
    p.asTypedList(data.length).setAll(0, data);
    final holder = pkgffi.calloc<_InfSlice>();
    holder.ref.ptr = p;
    holder.ref.len = data.length;
    return holder;
  }

  static void _releaseSlice(ffi.Pointer<_InfSlice> s) {
    if (s == ffi.nullptr) {
      return;
    }
    if (s.ref.ptr != ffi.nullptr) {
      pkgffi.calloc.free(s.ref.ptr);
    }
    pkgffi.calloc.free(s);
  }

  static void _free(ffi.DynamicLibrary lib, ffi.Pointer<_InfBuf> bPtr) {
    final fr = lib.lookupFunction<_FreeC, _FreeD>('infusion_free');
    fr(bPtr);
  }

  static String _lastError(ffi.DynamicLibrary lib) {
    final f = lib.lookupFunction<_ErrC, _ErrD>('infusion_err');
    final p = f();
    return p.cast<pkgffi.Utf8>().toDartString();
  }

  static Map<String, Object?> _redactedCfg(Map<String, Object?> cfg) {
    final copy = Map<String, Object?>.from(cfg);
    for (final key in const [
      'enc_key_hex',
      'sign_seed_hex',
      'author_pub_hex',
      'owner_pub_hex',
      'requester_pub_hex',
    ]) {
      final value = copy[key];
      if (value is String) {
        copy[key] = _redactHex(value);
      }
    }
    return copy;
  }

  static String _redactHex(String hex) {
    if (hex.length <= 8) {
      return '***';
    }
    final prefix = hex.substring(0, 6);
    final suffix = hex.substring(hex.length - 4);
    return '$prefix...$suffix';
  }
}
