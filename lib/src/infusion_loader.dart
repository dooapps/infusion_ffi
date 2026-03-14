import 'dart:developer' as developer;
import 'dart:ffi';
import 'dart:io';
import 'package:crypto/crypto.dart' as crypto;
import 'package:path/path.dart' as p;

import 'desktop_release_checksums.dart';
import 'version.dart';

/// Loads Infusion native library.
/// - Android/iOS: links prebuilt native provided by AAR/Pod (DynamicLibrary.process).
/// - Desktop: downloads the matching release artifact and caches it per version.
class InfusionLoader {
  static DynamicLibrary? _lib;

  static Future<DynamicLibrary> load() async {
    if (_lib != null) return _lib!;

    if (Platform.isAndroid) {
      try {
        _lib = DynamicLibrary.open('libinfusion.so');
      } catch (_) {
        _lib = DynamicLibrary.open('libinfusion_ffi.so');
      }
      return _lib!;
    }

    if (Platform.isIOS) {
      _lib = DynamicLibrary.process();
      return _lib!;
    }

    final name = _libNameForPlatform();

    // Desktop: Check for local build first
    if (Platform.isMacOS || Platform.isLinux || Platform.isWindows) {
      final localLib = _checkLocalLibrary(name);
      if (localLib != null) {
        developer.log('Using local Infusion native library at $localLib',
            name: 'infusion_ffi.loader');
        _lib = DynamicLibrary.open(localLib);
        return _lib!;
      }

      final downloaded = await _downloadDesktopLibrary(name);
      if (downloaded != null) {
        _lib = DynamicLibrary.open(downloaded);
        return _lib!;
      }
    }

    throw StateError(
      'Could not find $name. '
      'Ensure the release binaries for version '
      '$infusionFfiVersion are available and network access is allowed.',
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

  static Future<bool> _verifySha256File(
    File file,
    String name, {
    required String source,
    bool enforce = true,
  }) async {
    final expected = kInfusionDesktopReleaseSha256[name];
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

  static String? _checkLocalLibrary(String name) {
    // Check in standard build locations relative to the workspace
    final possiblePaths = [
      // target/release/libinfusion_ffi.dylib
      p.join(Directory.current.path, 'target', 'release', name),
      // In case we are running from Ledit but infusion is elsewhere
      p.join('/Volumes/Dev/Projects/FinbBerLink/packages/infusion', 'target',
          'release', name),
      // Host build
      p.join('/Volumes/Dev/Projects/FinbBerLink/packages/infusion', 'target',
          'debug', name),
    ];

    for (final path in possiblePaths) {
      if (File(path).existsSync()) {
        return path;
      }
    }
    return null;
  }
}
