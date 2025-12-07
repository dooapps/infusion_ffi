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

typedef _init_c = ffi.Int32 Function(_InfSlice);
typedef _init_d = int Function(_InfSlice);

typedef _seal_c = ffi.Int32 Function(
  ffi.Uint32,
  _InfSlice,
  _InfSlice,
  ffi.Pointer<_InfBuf>,
  ffi.Pointer<ffi.Uint8>,
);
typedef _seal_d = int Function(
  int,
  _InfSlice,
  _InfSlice,
  ffi.Pointer<_InfBuf>,
  ffi.Pointer<ffi.Uint8>,
);

typedef _open_c = ffi.Int32 Function(
    _InfSlice, _InfSlice, ffi.Pointer<_InfBuf>);
typedef _open_d = int Function(_InfSlice, _InfSlice, ffi.Pointer<_InfBuf>);

typedef _open_req_c = ffi.Int32 Function(
  _InfSlice,
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);
typedef _open_req_d = int Function(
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
  ffi.Pointer<ffi.Uint8>,
  ffi.Uint32,
  ffi.Uint64,
  ffi.Pointer<ffi.Uint8>,
  ffi.Pointer<_InfBuf>,
);
typedef _cap_issue_d = int Function(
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

class InfusionNative {
  static Future<void> init(Map<String, Object?> cfg) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_init_c, _init_d>('infusion_init');
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(cfg)));
    final s = _slice(bytes);
    final rc = f(s);
    _freeSlice(s);
    if (rc != 0) throw StateError(_lastError(lib));
  }

  static Future<(Uint8List frame, Uint8List cid)> seal({
    required int policyId,
    required Uint8List metaJson,
    required Uint8List plaintext,
  }) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_seal_c, _seal_d>('infusion_seal');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final outCid = pkgffi.calloc<ffi.Uint8>(32);
    final mS = _slice(metaJson), dS = _slice(plaintext);
    final rc = f(policyId, mS, dS, outBuf, outCid);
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

  static Future<Uint8List> open(Uint8List frame, {Uint8List? token}) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_open_c, _open_d>('infusion_open');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final s = _slice(frame), t = _slice(token ?? Uint8List(0));
    final rc = f(s, t, outBuf);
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

  static Future<Uint8List> openWithRequester(Uint8List frame,
      {required Uint8List token, required Uint8List requesterPub32}) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_open_req_c, _open_req_d>(
        'infusion_open_with_requester');
    final outBuf = pkgffi.calloc<_InfBuf>();
    final s = _slice(frame), t = _slice(token);
    final req = pkgffi.calloc<ffi.Uint8>(32)
      ..asTypedList(32).setAll(0, requesterPub32);
    final rc = f(s, t, req, outBuf);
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
    final rc = f(scope, rights, expiresAtUnix, del, outBuf);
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
  static Future<Uint8List> deriveKey(Uint8List contextInfo) async {
    final lib = await InfusionLoader.load();
    final f = lib.lookupFunction<_derive_key_c, _derive_key_d>('infusion_derive_key');
    final outKey = pkgffi.calloc<ffi.Uint8>(32);
    final infoSlice = _slice(contextInfo);
    
    final rc = f(infoSlice, outKey);
    
    _freeSlice(infoSlice);
    
    if (rc != 0) {
      pkgffi.calloc.free(outKey);
      throw StateError(_lastError(lib));
    }
    
    final key = Uint8List.fromList(outKey.asTypedList(32));
    pkgffi.calloc.free(outKey);
    return key;
  }
}

typedef _derive_key_c = ffi.Int32 Function(
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
);
typedef _derive_key_d = int Function(
  _InfSlice,
  ffi.Pointer<ffi.Uint8>,
);

