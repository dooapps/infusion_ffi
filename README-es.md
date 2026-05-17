# infusion_ffi

[![pub.dev](https://img.shields.io/pub/v/infusion_ffi.svg)](https://pub.dev/packages/infusion_ffi)
[![Build](https://github.com/dooapps/infusion_ffi/actions/workflows/ci.yml/badge.svg)](https://github.com/dooapps/infusion_ffi/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Idiomas:** [🇺🇸 English](README.md) · [🇧🇷 Português](README-pt.md)

Plugin Flutter para el protocolo criptográfico [Infusion](https://dooapps.dev).
Ofrece cifrado AEAD, firma Ed25519, identificadores de contenido BLAKE3,
billeteras mnemónicas BIP-39 y delegación de acceso mediante tokens de capacidad —
con soporte en todas las plataformas a través de binarios precompilados.

---

## Plataformas Soportadas

| Plataforma | Arquitecturas | Entrega de binarios |
|---|---|---|
| Android | arm64-v8a · armeabi-v7a · x86_64 | Incluido en el paquete (sin descarga) |
| iOS | arm64 · simulador (arm64 / x86_64) | Incluido en el paquete (sin descarga) |
| Web | Navegadores modernos | Asset Wasm incluido |
| macOS | arm64 · x86_64 (universal) | Descarga al primer uso, luego en caché |
| Linux | x86_64 · arm64 | Descarga al primer uso, luego en caché |
| Windows | x86_64 · arm64 | Descarga al primer uso, luego en caché |

Los binarios de escritorio se descargan desde [GitHub Releases](https://github.com/dooapps/infusion_ffi/releases),
se verifican con checksums SHA-256 fijos en el código y se almacenan en caché por versión en
`systemTemp/infusion_ffi/<version>/`. Las ejecuciones posteriores cargan desde caché; no se requiere internet.

---

## Instalación

```yaml
# pubspec.yaml
dependencies:
  infusion_ffi: ^1.5.0-dev.1
```

```bash
flutter pub get
```

No se requiere configuración adicional para Android, iOS o Web.
En escritorio, el binario se descarga automáticamente en la primera llamada a cualquier método `InfusionFFI`.

---

## Inicio Rápido

```dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:infusion_ffi/infusion_ffi.dart';

Future<void> main() async {
  // 1. Generar una nueva billetera BIP-39 (12 o 24 palabras)
  final frase = await InfusionFFI.mnemonicGenerate(wordCount: 12);

  // 2. Derivar las claves del cofre desde la frase mnemónica
  final keysJson = await InfusionFFI.mnemonicRestore(frase);
  final keys = jsonDecode(keysJson) as Map<String, dynamic>;

  // 3. Abrir el cofre
  final vault = await InfusionFFI.create(
    encKeyHex:   keys['enc_key_hex']   as String,
    signSeedHex: keys['sign_seed_hex'] as String,
  );

  // 4. Cifrar
  final plaintext = Uint8List.fromList(utf8.encode('¡Hola, Infusion!'));
  final frame = await vault.seal(data: plaintext, policyId: 0);

  // 5. Descifrar
  final recuperado = await vault.open(frame);
  print(utf8.decode(recuperado)); // ¡Hola, Infusion!

  // 6. Siempre llama dispose para liberar memoria nativa
  await vault.dispose();
}
```

---

## Referencia de la API

### Ciclo de Vida del Cofre

Crea un cofre a partir de claves hexadecimales. Siempre llama `dispose()` al terminar.

```dart
final vault = await InfusionFFI.create(
  encKeyHex:   '...', // clave de cifrado de 32 bytes en hex
  signSeedHex: '...', // seed Ed25519 de 32 bytes en hex
);

// ... usar el cofre ...

await vault.dispose(); // libera memoria nativa
```

---

### Cifrado y Descifrado

`seal` cifra los datos en un **frame** autodescriptivo que incluye el ciphertext,
etiqueta de autenticación AEAD y metadatos. `open` descifra y autentica atómicamente —
lanza excepción si el frame fue manipulado.

```dart
// Cifrar
final frame = await vault.seal(
  data:     Uint8List.fromList(utf8.encode('datos secretos')),
  policyId: 0,        // 0 = solo propietario (predeterminado)
  aad:      aadOpc,   // datos adicionales autenticados (opcional)
);

// Descifrar — lanza excepción si la autenticación falla
final plaintext = await vault.open(frame);

// Verificar sin descifrar
final ok = await vault.verify(frame); // bool

// Resultado detallado (útil para diagnóstico)
final result = await vault.verifyDetailed(frame);
// result.ok   → bool
// result.code → int  (código de motivo cuando !ok)
// result.cid  → Uint8List (ID de contenido BLAKE3 de 32 bytes del frame)
```

---

### Tokens de Capacidad

Delega acceso con alcance a otras identidades sin compartir claves.
Los tokens están firmados por el emisor, llevan un timestamp de expiración y están vinculados
a una clave pública Ed25519 específica — verificables por cualquier parte que posea la clave pública.

```dart
// Hash del recurso que se está protegiendo
final resourceCid = await InfusionFFI.cid(resourceBytes);

// Emitir un token READ válido por 24 horas
final token = await vault.issueCap(
  scopeCid:      resourceCid,
  rights:        0x01,   // bitmask: 0x01 = READ, 0x02 = WRITE
  expTs:         DateTime.now()
      .add(const Duration(hours: 24))
      .millisecondsSinceEpoch ~/ 1000,
  delegatedPub32: destinatarioPub32, // clave pública Ed25519 de 32 bytes
);

// Destinatario verifica firma, expiración e identidad
final valido = await vault.verifyCap(
  capToken:       token,
  requesterPub32: destinatarioPub32,
);

// Abrir un frame sellado usando un token delegado
final plaintext = await vault.open(frame, capToken: token);
```

---

### Derivación de Claves

Deriva sub-claves determinísticas de 32 bytes desde el seed del cofre usando una cadena
de contexto. Úsalas para cifrar almacenamiento local, derivar claves por servicio o
generar identificadores estables — sin persistir secretos adicionales.

```dart
// Cadena de contexto que identifica el propósito de la clave derivada
final contexto = Uint8List.fromList(utf8.encode('storage:caja_usuario'));
final boxKey   = await vault.deriveKey(contexto); // Uint8List (32 bytes)

// Índice ciego buscable — hash determinístico de un término en texto plano
// Útil para consultar campos cifrados sin revelar el valor
final idx = await vault.blindIndex('usuario@ejemplo.com'); // Uint8List (32 bytes)
```

---

### Billetera Mnemónica BIP-39

Genera una frase mnemónica legible y deriva las claves del cofre de forma determinística.
Almacena solo la frase mnemónica (preferiblemente en almacenamiento seguro);
re-deriva las claves bajo demanda.

```dart
// Generar una nueva frase mnemónica
final frase12 = await InfusionFFI.mnemonicGenerate(wordCount: 12);
final frase24 = await InfusionFFI.mnemonicGenerate(wordCount: 24);

// Restaurar claves desde una frase existente
// Retorna JSON: {"enc_key_hex": "...", "sign_seed_hex": "..."}
final json = await InfusionFFI.mnemonicRestore(frase12);
final keys = jsonDecode(json) as Map<String, dynamic>;

final vault = await InfusionFFI.create(
  encKeyHex:   keys['enc_key_hex']   as String,
  signSeedHex: keys['sign_seed_hex'] as String,
);
```

---

### Firmas Ed25519

Firma mensajes arbitrarios y verifica firmas contra claves públicas conocidas.

```dart
final seed32  = /* tus 32 bytes de seed */;
final message = Uint8List.fromList(utf8.encode('contenido a firmar'));

// Firmar
final sig64 = await InfusionFFI.signWithSeed(seed32, message); // 64 bytes

// Derivar clave pública Ed25519 desde el seed
final pub32 = await InfusionFFI.derivePubkey(seed32); // 32 bytes

// Verificar
final valido = await InfusionFFI.verifySignature(
  pub32: pub32,
  msg:   message,
  sig64: sig64,
);
```

---

### Identificadores de Contenido y Hashing

```dart
// ID de contenido BLAKE3 — identificador estable de 32 bytes para cualquier secuencia de bytes
final cid = await InfusionFFI.cid(data); // Uint8List (32 bytes)

// SHA-256
final hashBytes = await InfusionFFI.sha256(data);       // Uint8List (32 bytes)
final hashHex   = await InfusionFFI.sha256Hex('input'); // String hex en minúsculas

// sha256Hex es útil para derivación de nonce OIDC / Apple Sign-In:
//   final hashedNonce = await InfusionFFI.sha256Hex(rawNonce);
```

---

## Escritorio: Descarga de Binario

En macOS, Linux y Windows, `InfusionLoader.load()` (llamado internamente en cada
operación `InfusionFFI`) descarga el binario de la plataforma desde GitHub Releases,
verifica el checksum SHA-256 y lo almacena en caché.

**La primera ejecución requiere acceso a internet.** Una vez en caché, el plugin funciona sin conexión.

| Plataforma | Nombre del archivo |
|---|---|
| macOS (universal) | `libinfusion_ffi.dylib` |
| Linux x86_64 | `libinfusion_ffi-linux-x64.so` |
| Linux arm64 | `libinfusion_ffi-linux-arm64.so` |
| Windows x86_64 | `infusion_ffi-windows-x64.dll` |
| Windows arm64 | `infusion_ffi-windows-arm64.dll` |

---

## Pruebas

```bash
# Todas las plataformas
flutter test

# Web (valida la carga de Wasm en navegador real)
flutter test --platform chrome
```

---

## Seguridad

| Primitivo | Algoritmo | Notas |
|---|---|---|
| Cifrado autenticado | ChaCha20-Poly1305 | AEAD — `open()` rechaza frames manipulados |
| Firmas | Ed25519 | Alto rendimiento, tiempo constante, curva segura |
| Hash de contenido | BLAKE3 | Rápido, paralelo, criptográficamente seguro |
| Checksums | SHA-256 | Verificación de binarios desktop y nonces OIDC |
| Derivación de claves | HKDF | Sub-claves determinísticas desde el seed del cofre |
| Mnemónica | BIP-39 | 12 o 24 palabras — restauración determinística de claves |

Las claves secretas se ocultan en los logs de debug (solo los primeros 6 + últimos 4 caracteres hex).

---

## Licencia

El wrapper Dart/Flutter está licenciado bajo la **MIT License** — ver [LICENSE](LICENSE).

El core de Infusion (binarios Rust compilados) es software propietario — ver
[BINARY_LICENSE](BINARY_LICENSE). La redistribución de los binarios precompilados solo está
permitida según lo descrito en ese archivo.
