export 'infusion_loader_stub.dart'
    if (dart.library.js_interop) 'infusion_loader_web.dart'
    if (dart.library.ffi) 'infusion_loader.dart';
