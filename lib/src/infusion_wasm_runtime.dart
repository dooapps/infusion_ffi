import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

const _wasmAssetPath = 'packages/infusion_ffi/assets/infusion_wasm.wasm';
const _wasmAssetLoadTimeout = Duration(seconds: 10);

final class InfusionWasmRuntime {
  InfusionWasmRuntime._(this._exports, this._memory);

  static InfusionWasmRuntime? _instance;
  static Future<InfusionWasmRuntime>? _loading;

  final JSObject _exports;
  final web.Memory _memory;

  static Future<InfusionWasmRuntime> instance() {
    final ready = _instance;
    if (ready != null) {
      return Future.value(ready);
    }

    final loading = _loading;
    if (loading != null) {
      return loading;
    }

    final future = _load();
    _loading = future;
    return future;
  }

  static Future<InfusionWasmRuntime> _load() async {
    WidgetsFlutterBinding.ensureInitialized();

    try {
      final wasmByteData = await rootBundle
          .load(_wasmAssetPath)
          .timeout(_wasmAssetLoadTimeout, onTimeout: () {
        throw StateError(
          'Timed out loading $_wasmAssetPath. '
          'If you are running flutter_test on web, package assets may not be served there.',
        );
      });
      final wasmBytes = Uint8List.sublistView(wasmByteData);

      final env = JSObject();
      final imports = JSObject()..['env'] = env;

      InfusionWasmRuntime? runtimeRef;

      void hostRandomFill(JSNumber ptr, JSNumber len) {
        final runtime = runtimeRef;
        if (runtime == null) {
          throw StateError('Infusion Wasm runtime is not initialized.');
        }
        final offset = ptr.toDartInt;
        final length = len.toDartInt;
        if (length <= 0) {
          return;
        }
        final view =
            Uint8List.view(runtime._memory.buffer.toDart, offset, length);
        web.window.crypto.getRandomValues(view.toJS);
      }

      env['infusion_wasm_host_random_fill'] = hostRandomFill.toJS;

      final instantiated =
          await web.WebAssembly.instantiate(wasmBytes.toJS, imports).toDart
              as web.WebAssemblyInstantiatedSource;

      final exports = instantiated.instance.exports;
      if (exports.has('_initialize')) {
        (exports['_initialize'] as JSFunction).callAsFunction(null);
      }

      final runtime =
          InfusionWasmRuntime._(exports, exports['memory'] as web.Memory);
      runtimeRef = runtime;
      _instance = runtime;
      _loading = null;
      return runtime;
    } catch (_) {
      _loading = null;
      rethrow;
    }
  }

  JSFunction _requiredFunction(String name) {
    final fn = _exports[name] as JSFunction?;
    if (fn == null) {
      throw StateError('Missing Wasm export: $name');
    }
    return fn;
  }

  JSAny? _callRaw(String name, List<JSAny?> args) {
    final fn = _requiredFunction(name);
    return fn.callMethodVarArgs<JSAny?>('call'.toJS, [null, ...args]);
  }

  int callInt(String name, [List<JSAny?> args = const []]) {
    return (_callRaw(name, args) as JSNumber).toDartInt;
  }

  void callVoid(String name, [List<JSAny?> args = const []]) {
    _callRaw(name, args);
  }

  Uint8List get _memoryBytes => Uint8List.view(_memory.buffer.toDart);

  ByteData get _memoryData => ByteData.view(_memory.buffer.toDart);

  int alloc(int size) {
    if (size <= 0) {
      return 0;
    }
    return callInt('infusion_wasm_alloc', [size.toJS]);
  }

  void free(int ptr, int size) {
    if (ptr == 0 || size <= 0) {
      return;
    }
    callVoid('infusion_wasm_free', [ptr.toJS, size.toJS]);
  }

  int allocBytes(Uint8List data) {
    if (data.isEmpty) {
      return 0;
    }
    final ptr = alloc(data.length);
    final bytes = _memoryBytes;
    bytes.setRange(ptr, ptr + data.length, data);
    return ptr;
  }

  Uint8List readBytes(int ptr, int len) {
    if (ptr == 0 || len <= 0) {
      return Uint8List(0);
    }
    return Uint8List.fromList(_memoryBytes.sublist(ptr, ptr + len));
  }

  int readUint32(int ptr) => _memoryData.getUint32(ptr, Endian.little);

  int readInt32(int ptr) => _memoryData.getInt32(ptr, Endian.little);

  ({int ptr, int len}) readInfBuf(int bufPtr) {
    return (
      ptr: _memoryData.getUint32(bufPtr, Endian.little),
      len: _memoryData.getUint32(bufPtr + 4, Endian.little),
    );
  }

  Uint8List takeInfBuf(int bufPtr) {
    final info = readInfBuf(bufPtr);
    try {
      return readBytes(info.ptr, info.len);
    } finally {
      free(info.ptr, info.len);
    }
  }

  T withAlloc<T>(int size, T Function(int ptr) fn) {
    final ptr = alloc(size);
    try {
      return fn(ptr);
    } finally {
      free(ptr, size);
    }
  }

  T withBytes<T>(Uint8List data, T Function(int ptr, int len) fn) {
    final ptr = allocBytes(data);
    try {
      return fn(ptr, data.length);
    } finally {
      free(ptr, data.length);
    }
  }

  String lastError() {
    final ptr = callInt('infusion_wasm_last_error_ptr');
    final len = callInt('infusion_wasm_last_error_len');
    if (len <= 0) {
      return 'unknown Wasm error';
    }
    return utf8.decode(readBytes(ptr, len));
  }

  void throwIfError(int rc) {
    if (rc != 0) {
      throw StateError(lastError());
    }
  }
}
