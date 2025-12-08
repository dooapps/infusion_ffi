import 'dart:ffi';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:http/http.dart' as http;
import 'package:crypto/crypto.dart';

/// Loads Infusion native library.
/// - Android/iOS: links prebuilt native provided by AAR/Pod (DynamicLibrary.process).
/// - Desktop: downloads prebuilt binary from GitHub Releases, caches, then opens it.
class InfusionLoader {
  static DynamicLibrary? _lib;

  /// Optional overrides for local path or custom URL (dev/testing).
  static Future<DynamicLibrary> load({
    String? overrideLocalPath,
    Uri? overrideUrl,
    String? expectedSha256,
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
        p.join(root, 'third_party', 'infusion', 'target', 'release', 'libinfusion_ffi.dylib'),
        p.join(root, 'infusion', 'target', 'release', 'libinfusion_ffi.dylib'),
      ]);
    } else if (Platform.isLinux) {
      devCandidates.addAll([
        p.join(root, 'third_party', 'infusion', 'target', 'release', 'libinfusion_ffi.so'),
        p.join(root, 'infusion', 'target', 'release', 'libinfusion_ffi.so'),
      ]);
    } else if (Platform.isWindows) {
      devCandidates.addAll([
        p.join(root, 'third_party', 'infusion', 'target', 'release', 'infusion_ffi.dll'),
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

    // 2) Cache download fallback (desktop only)
    final cacheDir = Directory(_cacheBase());
    cacheDir.createSync(recursive: true);
    final libPath = p.join(cacheDir.path, name);
    final libFile = File(libPath);
    if (!libFile.existsSync()) {
      final url = overrideUrl ?? _defaultUrl(name);
      final bytes = await _download(url);
      if (expectedSha256 != null) {
        final got = sha256.convert(bytes).toString();
        if (got.toLowerCase() != expectedSha256.toLowerCase()) {
          throw StateError('SHA256 mismatch for $url: $got != $expectedSha256');
        }
      }
      await libFile.writeAsBytes(bytes, flush: true);
      if (!Platform.isWindows) {
        try {
          await Process.run('chmod', ['+x', libFile.path]);
        } catch (_) {}
      }
    }
    _lib = DynamicLibrary.open(libFile.path);
    return _lib!;
  }

  static String _libNameForPlatform() {
    if (Platform.isMacOS) return 'libinfusion_ffi.dylib';
    if (Platform.isLinux) return 'libinfusion_ffi.so';
    if (Platform.isWindows) return 'infusion_ffi.dll';
    throw UnsupportedError('Unsupported desktop platform');
  }

  static String _cacheBase() {
    final env = Platform.environment;
    if (Platform.isMacOS || Platform.isLinux) {
      return env['XDG_CACHE_HOME'] ??
          p.join(
              env['HOME'] ?? Directory.systemTemp.path, '.cache', 'infusion');
    } else if (Platform.isWindows) {
      return env['LOCALAPPDATA'] ??
          p.join(env['USERPROFILE'] ?? Directory.systemTemp.path, 'AppData',
              'Local', 'Infusion');
    }
    return Directory.systemTemp.path;
  }

  static const String version = '1.2.3';

  static Uri _defaultUrl(String filename) {
    return Uri.parse(
        'https://github.com/dooapps/infusion/releases/download/v$version/$filename');
  }

  static Future<List<int>> _download(Uri url) async {
    final resp = await http.get(url);
    if (resp.statusCode != 200) {
      throw StateError('Failed to download $url (${resp.statusCode})');
    }
    return resp.bodyBytes;
  }
}
