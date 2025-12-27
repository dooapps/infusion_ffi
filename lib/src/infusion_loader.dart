import 'dart:developer' as developer;
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;

import 'version.dart';

/// Loads Infusion native library.
/// - Android/iOS: links prebuilt native provided by AAR/Pod (DynamicLibrary.process).
/// - Desktop: tries bundled assets if present, otherwise downloads the matching release artifact.
class InfusionLoader {
  static DynamicLibrary? _lib;
  static const Map<String, String> _expectedSha256 = {
    'libinfusion_ffi.dylib': 'd4e3cb7026fe94fc1cb067b53e41236280cc9aa72b001819fc2475206200b3b2',
    'libinfusion_ffi-linux-x64.so': '8eccfa05d2d8def81e0c2c9482a0500c849795bdc59df034d8196a4d61ae054a',
    'libinfusion_ffi-linux-arm64.so': 'e3e5f90724fb9ad240919dc1636ebb637235166eda32694acfc1539516d1f3e5',
    'infusion_ffi-windows-x64.dll': '326225a8e052cd0b791b925fc806844d53585f207ec5e490e86269e178e6480c',
    'infusion_ffi-windows-arm64.dll': 'fb62d3d7d789391677ee97a7afefb023554e08eb7e9c517036f5b97b4ccdb6c8',
  };

  /// Optional overrides for local path.
  static Future<DynamicLibrary> load({
    String? overrideLocalPath,
  }) async {
    if (_lib != null) return _lib!;

    // 0) Explicit environment override for local dev/testing
    final envPath = Platform.environment['INFUSION_LIB_PATH'];
    if (envPath != null && envPath.isNotEmpty) {
      final envFile = File(envPath);
      if (envFile.existsSync()) {
        await _verifySha256File(
          envFile,
          p.basename(envPath),
          source: 'INFUSION_LIB_PATH',
          enforce: false,
        );
        _lib = DynamicLibrary.open(envPath);
        return _lib!;
      }
    }
    if (overrideLocalPath != null) {
      final overrideFile = File(overrideLocalPath);
      if (overrideFile.existsSync()) {
        await _verifySha256File(
          overrideFile,
          p.basename(overrideLocalPath),
          source: 'overrideLocalPath',
          enforce: false,
        );
        _lib = DynamicLibrary.open(overrideLocalPath);
        return _lib!;
      }
    }

    if (Platform.isAndroid || Platform.isIOS) {
      _lib = DynamicLibrary.process();
      return _lib!;
    }

    final name = _libNameForPlatform();

    // 1) Flutter assets (preferred when bundled)
    try {
      final assetPath = 'packages/infusion_ffi/lib/assets/$name';
      final data = await rootBundle.load(assetPath);
      final bytes = data.buffer.asUint8List();
      final ok = _verifySha256Bytes(bytes, name, source: 'bundled asset');
      if (!ok) {
        throw StateError('checksum mismatch for bundled asset $name');
      }
      final dir = Directory(
        p.join(Directory.systemTemp.path, 'infusion_ffi', 'assets', infusionFfiVersion),
      );
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      final outFile = File(p.join(dir.path, name));
      await outFile.writeAsBytes(bytes, flush: true);
      _lib = DynamicLibrary.open(outFile.path);
      return _lib!;
    } catch (_) {
      // Ignore if assets are unavailable or bundle is not initialized
    }

    // 2) Package Asset (bundled in pubspec for valid distribution, VM path)
    // Fallback if download fails or if using a platform that bundles assets differently but wasn't caught above.
    try {
      final uri = await Isolate.resolvePackageUri(
        Uri.parse('package:infusion_ffi/assets/$name'),
      );
      if (uri != null) {
        final path = uri.toFilePath();
        final file = File(path);
        if (file.existsSync()) {
          final ok = await _verifySha256File(file, name, source: 'package asset');
          if (!ok) {
            throw StateError('checksum mismatch for package asset $name');
          }
          _lib = DynamicLibrary.open(path);
          return _lib!;
        }
      }
    } catch (_) {
      // Ignore errors if package resolution fails
    }

    // 3) Fallbacks for specific environment structures
    try {
      final uri = await Isolate.resolvePackageUri(
        Uri.parse('package:infusion_ffi/assets/$name'),
      );
       if (uri == null && Platform.isMacOS) {
        // Fallback: Check inside App.framework for bundled assets
        // Executable is in Contents/MacOS/
        // Assets are in Contents/Frameworks/App.framework/Resources/flutter_assets/packages/infusion_ffi/lib/assets/
        final exeDir = File(Platform.resolvedExecutable).parent;
        final candidate = p.join(
          exeDir.path, 
          '../Frameworks/App.framework/Resources/flutter_assets/packages/infusion_ffi/lib/assets/$name'
        );
        final normalized = p.normalize(candidate);
        final file = File(normalized);
        if (file.existsSync()) {
          final ok = await _verifySha256File(file, name, source: 'app bundle asset');
          if (!ok) {
            throw StateError('checksum mismatch for app bundle asset $name');
          }
          _lib = DynamicLibrary.open(normalized);
          return _lib!;
        }
      }
    } catch (_) {
      // Ignore errors if package resolution fails
    }

    // 4) Desktop: Dynamic Download (GitHub Releases)
    if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
      final downloaded = await _downloadDesktopLibrary(name);
      if (downloaded != null) {
        _lib = DynamicLibrary.open(downloaded);
        return _lib!;
      }
      final legacyName = _legacyLibNameForPlatform();
      if (legacyName != null && legacyName != name) {
        final legacyDownloaded = await _downloadDesktopLibrary(legacyName);
        if (legacyDownloaded != null) {
          _lib = DynamicLibrary.open(legacyDownloaded);
          return _lib!;
        }
      }
    }

    throw StateError(
      'Could not find $name. '
      'Ensure the release binaries for version '
      '$infusionFfiVersion are available. '
      'For local overrides, set INFUSION_LIB_PATH.',
    );
  }

  static String _libNameForPlatform() {
    if (Platform.isMacOS) return 'libinfusion_ffi.dylib';
    if (Platform.isLinux) {
      final abi = Abi.current();
      if (abi == Abi.linuxX64) return 'libinfusion_ffi-linux-x64.so';
      if (abi == Abi.linuxArm64) return 'libinfusion_ffi-linux-arm64.so';
      throw UnsupportedError('Unsupported Linux ABI: $abi');
    }
    if (Platform.isWindows) {
      final abi = Abi.current();
      if (abi == Abi.windowsX64) return 'infusion_ffi-windows-x64.dll';
      if (abi == Abi.windowsArm64) return 'infusion_ffi-windows-arm64.dll';
      throw UnsupportedError('Unsupported Windows ABI: $abi');
    }
    throw UnsupportedError('Unsupported desktop platform');
  }

  static String? _legacyLibNameForPlatform() {
    if (Platform.isLinux) return 'libinfusion_ffi.so';
    if (Platform.isWindows) return 'infusion_ffi.dll';
    return null;
  }

  static Future<String?> _downloadDesktopLibrary(String name) async {
    const version = infusionFfiVersion;
    if (version.isEmpty) {
      return null;
    }

    final dir = Directory(
      p.join(Directory.systemTemp.path, 'infusion_ffi', version),
    );
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final outFile = File(p.join(dir.path, name));
    if (outFile.existsSync() && outFile.lengthSync() > 0) {
      final ok = await _verifySha256File(outFile, name, source: 'cache');
      if (ok) {
        developer.log(
          'Using cached Infusion native library at ${outFile.path}',
          name: 'infusion_ffi.loader',
        );
        return outFile.path;
      }
      developer.log(
        'Cached binary checksum mismatch; redownloading.',
        name: 'infusion_ffi.loader',
        level: 1000,
      );
      try {
        outFile.deleteSync();
      } catch (_) {}
    }

    final uri = Uri.parse(
      'https://github.com/dooapps/infusion_ffi/releases/download/v$version/$name',
    );
    developer.log(
      'Downloading Infusion native library from $uri',
      name: 'infusion_ffi.loader',
    );

    try {
      final client = HttpClient();
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != 200) {
        developer.log(
          'Download failed with status ${response.statusCode}',
          name: 'infusion_ffi.loader',
          level: 1000,
        );
        client.close(force: true);
        return null;
      }

      final sink = outFile.openWrite();
      await response.pipe(sink);
      await sink.flush();
      await sink.close();
      final ok = await _verifySha256File(outFile, name, source: 'download');
      if (!ok) {
        try {
          outFile.deleteSync();
        } catch (_) {}
        throw StateError('Checksum mismatch for $name after download.');
      }
      client.close(force: true);
      return outFile.path;
    } catch (e) {
      developer.log(
        'Download error: $e',
        name: 'infusion_ffi.loader',
        level: 1000,
      );
      return null;
    }
  }

  static Future<String> _sha256OfFile(File file) async {
    final bytes = await file.readAsBytes();
    return crypto.sha256.convert(bytes).toString();
  }

  static bool _verifySha256Bytes(Uint8List bytes, String name,
      {required String source}) {
    final expected = _expectedSha256[name];
    if (expected == null) return true;
    final actual = crypto.sha256.convert(bytes).toString();
    if (actual != expected) {
      developer.log(
        'Checksum mismatch for $name from $source (expected $expected, got $actual).',
        name: 'infusion_ffi.loader',
        level: 1000,
      );
      return false;
    }
    return true;
  }

  static Future<bool> _verifySha256File(
    File file,
    String name, {
    required String source,
    bool enforce = true,
  }) async {
    final expected = _expectedSha256[name];
    if (expected == null) return true;
    final actual = await _sha256OfFile(file);
    if (actual != expected) {
      developer.log(
        'Checksum mismatch for $name from $source (expected $expected, got $actual).',
        name: 'infusion_ffi.loader',
        level: 1000,
      );
      return !enforce;
    }
    return true;
  }
}
