export 'infusion_native_stub.dart'
    if (dart.library.js_interop) 'infusion_native_web.dart'
    if (dart.library.ffi) 'infusion_native.dart';
