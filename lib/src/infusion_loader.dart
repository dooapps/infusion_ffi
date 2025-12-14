import 'dart:ffi';
import 'dart:io';

import 'package:path/path.dart' as p;

/// Loads Infusion native library.
/// - Android/iOS: links prebuilt native provided by AAR/Pod (DynamicLibrary.process).
/// - Desktop: links against local dev artifacts. Automatic download is NOT supported in this version.
class InfusionLoader {
  static DynamicLibrary? _lib;

  /// Optional overrides for local path.
  static Future<DynamicLibrary> load({
    String? overrideLocalPath,
  }) async {
    if (_lib != null) return _lib!;

    // 0) Explicit environment override for local dev/testing
    final envPath = Platform.environment['INFUSION_LIB_PATH'];
    if (envPath != null && envPath.isNotEmpty && File(envPath).existsSync()) {
      _lib = DynamicLibrary.open(envPath);
      return _lib!;
    }

    if (Platform.isAndroid || Platform.isIOS) {
      _lib = DynamicLibrary.process();
      return _lib!;
    }

    final name = _libNameForPlatform();

    // 1) Dev fallbacks: common local build output locations (no network)
    final devCandidates = <String>[];
    final root = Directory.current.path;
    if (Platform.isMacOS) {
      devCandidates.addAll([
        p.join(root, 'third_party', 'infusion', 'target', 'release',
            'libinfusion_ffi.dylib'),
        p.join(root, 'infusion', 'target', 'release', 'libinfusion_ffi.dylib'),
        // Add local checkout fallback if needed
        p.join(root, 'libinfusion_ffi.dylib'),
      ]);
    } else if (Platform.isLinux) {
      devCandidates.addAll([
        p.join(root, 'third_party', 'infusion', 'target', 'release',
            'libinfusion_ffi.so'),
        p.join(root, 'infusion', 'target', 'release', 'libinfusion_ffi.so'),
      ]);
    } else if (Platform.isWindows) {
      devCandidates.addAll([
        p.join(root, 'third_party', 'infusion', 'target', 'release',
            'infusion_ffi.dll'),
        p.join(root, 'infusion', 'target', 'release', 'infusion_ffi.dll'),
      ]);
    }
    for (final c in devCandidates) {
      if (File(c).existsSync()) {
        _lib = DynamicLibrary.open(c);
        return _lib!;
      }
    }

    // Dev override local file
    if (overrideLocalPath != null && File(overrideLocalPath).existsSync()) {
      _lib = DynamicLibrary.open(overrideLocalPath);
      return _lib!;
    }

    throw StateError(
        'Could not find $name. Automatic download is not supported. '
        'Please build the native library and place it in the application directory '
        'or set INFUSION_LIB_PATH.');
  }

  static String _libNameForPlatform() {
    if (Platform.isMacOS) return 'libinfusion_ffi.dylib';
    if (Platform.isLinux) return 'libinfusion_ffi.so';
    if (Platform.isWindows) return 'infusion_ffi.dll';
    throw UnsupportedError('Unsupported desktop platform');
  }

}
