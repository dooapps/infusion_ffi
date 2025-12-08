import 'dart:ffi' as ffi;
import 'dart:typed_data';
import 'dart:convert';
import 'package:ffi/ffi.dart' as pkgffi;
import 'package:infusion_ffi/src/infusion_loader.dart';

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

// Opaque VaultContext struct info not needed in Dart beyond Pointer<VaultContext>
final class VaultContext extends ffi.Opaque {}

// infusion_new(config) -> *mut VaultContext
typedef _new_c = ffi.Pointer<VaultContext> Function(_InfSlice);
typedef _new_d = ffi.Pointer<VaultContext> Function(_InfSlice);

// infusion_free_vault(*mut VaultContext)
typedef _free_vault_c = ffi.Void Function(ffi.Pointer<VaultContext>);
typedef _free_vault_d = void Function(ffi.Pointer<VaultContext>);

typedef _seal_c = ffi.Int32 Function(
  ffi.Pointer<VaultContext>,
  ffi.Uint32,
  _InfSlice,
  _InfSlice,
  ffi.Pointer<_InfBuf>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _seal_d = int Function(
  ffi.Pointer<VaultContext>,
  int,
  _InfSlice,
  _InfSlice,
  ffi.Pointer<_InfBuf>,
  ffi.Pointer<ffi.Uint8>,
);

typedef _open_c = ffi.Int32 Function(
  ffi.Pointer<VaultContext>,
  _InfSlice, 
  _InfSlice, 
  ffi.Pointer<_InfBuf>
);
typedef _open_d = int Function(
  ffi.Pointer<VaultContext>,
  _InfSlice, 
  _InfSlice, 
  ffi.Pointer<_InfBuf>
);

typedef _open_req_c = ffi.Int32 Function(
  ffi.Pointer<VaultContext>,
  _InfSlice,
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);
typedef _open_req_d = int Function(
  ffi.Pointer<VaultContext>,
  _InfSlice,
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);

typedef _verify_c = ffi.Int32 Function(
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Int32>,
  ffi.Pointer<ffi.Int32>,
);
typedef _verify_d = int Function(
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<ffi.Int32>,
  ffi.Pointer<ffi.Int32>,
);

typedef _cap_issue_c = ffi.Int32 Function(
  ffi.Pointer<VaultContext>,
  ffi.Pointer<ffi.Uint8>,
  ffi.Uint32,
  ffi.Uint64,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);
typedef _cap_issue_d = int Function(
  ffi.Pointer<VaultContext>,
  ffi.Pointer<ffi.Uint8>,
  int,
  int,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);

typedef _free_c = ffi.Void Function(_InfBuf);
typedef _free_d = void Function(_InfBuf);

typedef _err_c = ffi.Pointer<ffi.Char> Function();
typedef _err_d = ffi.Pointer<ffi.Char> Function();

typedef _derive_key_c = ffi.Int32 Function(
  ffi.Pointer<VaultContext>,
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
);
typedef _derive_key_d = int Function(
  ffi.Pointer<VaultContext>,
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
);

typedef _mnemonic_generate_c = ffi.Int32 Function(
  ffi.Uint32, 
  ffi.Pointer<ffi.Pointer<pkgffi.Utf8>>
);
typedef _mnemonic_generate_d = int Function(
  int, 
  ffi.Pointer<ffi.Pointer<pkgffi.Utf8>>
);

typedef _mnemonic_restore_c = ffi.Pointer<pkgffi.Utf8> Function(_InfSlice);
typedef _mnemonic_restore_d = ffi.Pointer<pkgffi.Utf8> Function(_InfSlice);

typedef _blind_index_c = ffi.Int32 Function(
  ffi.Pointer<VaultContext>, 
  _InfSlice, 
  ffi.Pointer<ffi.Uint8>
);
typedef _blind_index_d = int Function(
  ffi.Pointer<VaultContext>, 
  _InfSlice, 
  ffi.Pointer<ffi.Uint8>
);

class InfusionNative {
  /// Creates a new VaultContext. Caller owns the pointer and must free it.
  static Future<ffi.Pointer<VaultContext>> newVault(Map<String, Object?> cfg) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_new_c, _new_d>('infusion_new');
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(cfg)));
    final s = _slice(bytes);
    final ptr = f(s);
    _freeSlice(s);
    if (ptr == ffi.nullptr) {
       throw StateError(_lastError(lib));
    }
    return ptr;
  }

  static Future<void> freeVault(ffi.Pointer<VaultContext> ctx) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_free_vault_c, _free_vault_d>('infusion_free_vault');
    f(ctx);
  }

  static Future<(Uint8List frame, Uint8List cid)> seal({
    required ffi.Pointer<VaultContext> ctx,
    required int policyId,
    required Uint8List metaJson,
    required Uint8List plaintext,
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_seal_c, _seal_d>('infusion_seal');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final outCid = pkgffi.calloc<ffi.Uint8>(32);
    final mS = _slice(metaJson), dS = _slice(plaintext);
    final rc = f(ctx, policyId, mS, dS, outBuf, outCid);
    _freeSlice(mS);
    _freeSlice(dS);
    if (rc != 0) {
      pkgffi.calloc.free(outBuf);
      pkgffi.calloc.free(outCid);
      throw StateError(_lastError(lib));
    }
    final frame =
        Uint8List.fromList(outBuf.ref.ptr.asTypedList(outBuf.ref.len));
    final cid = Uint8List.fromList(outCid.asTypedList(32));
    _free(lib, outBuf.ref);
    pkgffi.calloc.free(outBuf);
    pkgffi.calloc.free(outCid);
    return (frame, cid);
  }

  static Future<(bool ok, int reason, Uint8List cid)> verify(
      Uint8List frame) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_verify_c, _verify_d>('infusion_verify');
    final cidPtr = pkgffi.calloc<ffi.Uint8>(32);
    final okPtr = pkgffi.calloc<ffi.Int32>();
    final reasonPtr = pkgffi.calloc<ffi.Int32>();
    final s = _slice(frame);
    final rc = f(s, cidPtr, okPtr, reasonPtr);
    _freeSlice(s);
    if (rc != 0) {
      pkgffi.calloc.free(cidPtr);
      pkgffi.calloc.free(okPtr);
      pkgffi.calloc.free(reasonPtr);
      throw StateError(_lastError(lib));
    }
    final cid = Uint8List.fromList(cidPtr.asTypedList(32));
    final ok = okPtr.value != 0, reason = reasonPtr.value;
    pkgffi.calloc.free(cidPtr);
    pkgffi.calloc.free(okPtr);
    pkgffi.calloc.free(reasonPtr);
    return (ok, reason, cid);
  }

  static Future<Uint8List> open({
    required ffi.Pointer<VaultContext> ctx,
    required Uint8List frame, 
    Uint8List? token
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_open_c, _open_d>('infusion_open');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final s = _slice(frame), t = _slice(token ?? Uint8List(0));
    final rc = f(ctx, s, t, outBuf);
    _freeSlice(s);
    _freeSlice(t);
    if (rc != 0) {
      pkgffi.calloc.free(outBuf);
      throw StateError(_lastError(lib));
    }
    final clear =
        Uint8List.fromList(outBuf.ref.ptr.asTypedList(outBuf.ref.len));
    _free(lib, outBuf.ref);
    pkgffi.calloc.free(outBuf);
    return clear;
  }

  static Future<Uint8List> openWithRequester({
    required ffi.Pointer<VaultContext> ctx,
    required Uint8List frame,
    required Uint8List token, 
    required Uint8List requesterPub32
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_open_req_c, _open_req_d>(
        'infusion_open_with_requester');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final s = _slice(frame), t = _slice(token);
    final req = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, requesterPub32);
    final rc = f(ctx, s, t, req, outBuf);
    _freeSlice(s);
    _freeSlice(t);
    pkgffi.calloc.free(req);
    if (rc != 0) {
      pkgffi.calloc.free(outBuf);
      throw StateError(_lastError(lib));
    }
    final clear =
        Uint8List.fromList(outBuf.ref.ptr.asTypedList(outBuf.ref.len));
    _free(lib, outBuf.ref);
    pkgffi.calloc.free(outBuf);
    return clear;
  }

  static _InfSlice _slice(Uint8List data) {
    final p = pkgffi.calloc<ffi.Uint8>(data.length);
    p.asTypedList(data.length).setAll(0, data);
    final holder = pkgffi.calloc<_InfSlice>();
    holder.ref.ptr = p;
    holder.ref.len = data.length;
    final val = holder.ref;
    pkgffi.calloc.free(holder);
    return val;
  }

  static void _freeSlice(_InfSlice s) {
    if (s.ptr != ffi.nullptr) pkgffi.calloc.free(s.ptr);
  }

  static void _free(ffi.DynamicLibrary lib, _InfBuf b) {
    final fr = lib.lookupFunction<_free_c, _free_d>('infusion_free');
    fr(b);
  }

  static String _lastError(ffi.DynamicLibrary lib) {
    final f = lib.lookupFunction<_err_c, _err_d>('infusion_err');
    final p = f();
    return (p.cast<pkgffi.Utf8>()).toDartString();
  }

  static Future<Uint8List> capIssue({
    required ffi.Pointer<VaultContext> ctx,
    required Uint8List scopeCid32,
    required int rights,
    required int expiresAtUnix,
    required Uint8List delegatePub32,
  }) async {
    final lib = await InfusionLoader.load();
    final f =
        lib.lookupFunction<_cap_issue_c, _cap_issue_d>('infusion_cap_issue');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final scope = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, scopeCid32);
    final del = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, delegatePub32);
    final rc = f(ctx, scope, rights, expiresAtUnix, del, outBuf);
    pkgffi.calloc.free(scope);
    pkgffi.calloc.free(del);
    if (rc != 0) {
      pkgffi.calloc.free(outBuf);
      throw StateError(_lastError(lib));
    }
    final tok = Uint8List.fromList(outBuf.ref.ptr.asTypedList(outBuf.ref.len));
    _free(lib, outBuf.ref);
    pkgffi.calloc.free(outBuf);
    return tok;
  }

  static Future<Uint8List> deriveKey({
    required ffi.Pointer<VaultContext> ctx,
    required Uint8List contextInfo
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_derive_key_c, _derive_key_d>('infusion_derive_key');
    final outKey = pkgffi.calloc<ffi.Uint8>(32);
    final infoSlice = _slice(contextInfo);
    
    final rc = f(ctx, infoSlice, outKey);
    
    _freeSlice(infoSlice);
    
    if (rc != 0) {
      pkgffi.calloc.free(outKey);
      throw StateError(_lastError(lib));
    }
    
    final key = Uint8List.fromList(outKey.asTypedList(32));
    pkgffi.calloc.free(outKey);
    return key;
  }

  // Mnemonic functions are stateless!
  static Future<String> mnemonicGenerate(int wordCount) async {
    if (wordCount != 12 && wordCount != 24) throw ArgumentError('wordCount must be 12 or 24');
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_mnemonic_generate_c, _mnemonic_generate_d>('infusion_mnemonic_generate');
    
    final outPtr = pkgffi.calloc<ffi.Pointer<pkgffi.Utf8>>();
    try {
      final res = f(wordCount, outPtr);
      if (res != 0) throw StateError('Mnemonic generation failed: $res');
      final strPtr = outPtr.value;
      if (strPtr == ffi.nullptr) throw StateError('Null mnemonic returned');
      
      final phrase = strPtr.toDartString();
      return phrase;
    } finally {
      pkgffi.calloc.free(outPtr);
    }
  }

  static Future<String> mnemonicRestore(Uint8List phraseBytes) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_mnemonic_restore_c, _mnemonic_restore_d>('infusion_mnemonic_restore');
    
    final s = _slice(phraseBytes);
    try {
      final ptr = f(s);
      if (ptr == ffi.nullptr) throw StateError('Restore failed');
      final json = ptr.toDartString();
      return json;
    } finally {
      _freeSlice(s);
    }
  }

  static Future<Uint8List> blindIndex({
    required ffi.Pointer<VaultContext> ctx,
    required String term,
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_blind_index_c, _blind_index_d>('infusion_blind_index');
    final outHash = pkgffi.calloc<ffi.Uint8>(32);
    final termBytes = Uint8List.fromList(utf8.encode(term));
    final s = _slice(termBytes);
    
    final rc = f(ctx, s, outHash);
    _freeSlice(s);
    
    if (rc != 0) {
      pkgffi.calloc.free(outHash);
      throw StateError(_lastError(lib));
    }
    
    final hash = Uint8List.fromList(outHash.asTypedList(32));
    pkgffi.calloc.free(outHash);
    return hash;
  }
}
