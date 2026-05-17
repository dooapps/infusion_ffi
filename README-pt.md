# infusion_ffi

[![pub.dev](https://img.shields.io/pub/v/infusion_ffi.svg)](https://pub.dev/packages/infusion_ffi)
[![Build](https://github.com/dooapps/infusion_ffi/actions/workflows/ci.yml/badge.svg)](https://github.com/dooapps/infusion_ffi/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Idiomas:** [🇺🇸 English](README.md) · [🇪🇸 Español](README-es.md)

Plugin Flutter para o protocolo criptográfico [Infusion](https://dooapps.dev).
Oferece criptografia AEAD, assinatura Ed25519, identificadores de conteúdo BLAKE3,
carteiras mnemônicas BIP-39 e delegação de acesso por tokens de capacidade — com suporte a todas as
plataformas via binários pré-compilados.

---

## Plataformas Suportadas

| Plataforma | Arquiteturas | Entrega dos binários |
|---|---|---|
| Android | arm64-v8a · armeabi-v7a · x86_64 | Embutido no pacote (sem download) |
| iOS | arm64 · simulador (arm64 / x86_64) | Embutido no pacote (sem download) |
| Web | Navegadores modernos | Asset Wasm embutido |
| macOS | arm64 · x86_64 (universal) | Download no primeiro uso, depois em cache |
| Linux | x86_64 · arm64 | Download no primeiro uso, depois em cache |
| Windows | x86_64 · arm64 | Download no primeiro uso, depois em cache |

Os binários de desktop são baixados do [GitHub Releases](https://github.com/dooapps/infusion_ffi/releases),
verificados com checksums SHA-256 fixos em código, e armazenados em cache por versão em
`systemTemp/infusion_ffi/<versão>/`. Execuções subsequentes carregam do cache; internet não é necessária.

---

## Instalação

```yaml
# pubspec.yaml
dependencies:
  infusion_ffi: ^1.5.0-dev.1
```

```bash
flutter pub get
```

Nenhuma configuração adicional é necessária para Android, iOS ou Web.
No desktop, o binário é baixado automaticamente na primeira chamada a qualquer método `InfusionFFI`.

---

## Início Rápido

```dart
import 'dart:convert';
import 'dart:typed_data';
import 'package:infusion_ffi/infusion_ffi.dart';

Future<void> main() async {
  // 1. Gerar uma nova carteira BIP-39 (12 ou 24 palavras)
  final frase = await InfusionFFI.mnemonicGenerate(wordCount: 12);

  // 2. Derivar as chaves do cofre a partir da frase mnemônica
  final keysJson = await InfusionFFI.mnemonicRestore(frase);
  final keys = jsonDecode(keysJson) as Map<String, dynamic>;

  // 3. Abrir o cofre
  final vault = await InfusionFFI.create(
    encKeyHex:   keys['enc_key_hex']   as String,
    signSeedHex: keys['sign_seed_hex'] as String,
  );

  // 4. Criptografar
  final plaintext = Uint8List.fromList(utf8.encode('Olá, Infusion!'));
  final frame = await vault.seal(data: plaintext, policyId: 0);

  // 5. Descriptografar
  final recuperado = await vault.open(frame);
  print(utf8.decode(recuperado)); // Olá, Infusion!

  // 6. Sempre faça dispose para liberar memória nativa
  await vault.dispose();
}
```

---

## Referência da API

### Ciclo de Vida do Cofre

Crie um cofre a partir de chaves hexadecimais. Sempre chame `dispose()` ao terminar.

```dart
final vault = await InfusionFFI.create(
  encKeyHex:   '...', // chave de criptografia de 32 bytes em hex
  signSeedHex: '...', // seed Ed25519 de 32 bytes em hex
);

// ... usar o cofre ...

await vault.dispose(); // libera memória nativa
```

---

### Criptografia e Descriptografia

`seal` criptografa os dados em um **frame** auto-descritivo que inclui o ciphertext,
tag de autenticação AEAD e metadados. `open` descriptografa e autentica de forma atômica —
lança exceção se o frame foi adulterado.

```dart
// Criptografar
final frame = await vault.seal(
  data:     Uint8List.fromList(utf8.encode('dados secretos')),
  policyId: 0,       // 0 = somente o proprietário (padrão)
  aad:      aadOpc,  // dados adicionais autenticados (opcional)
);

// Descriptografar — lança exceção se a autenticação falhar
final plaintext = await vault.open(frame);

// Verificar sem descriptografar
final ok = await vault.verify(frame); // bool

// Resultado detalhado (útil para diagnóstico)
final result = await vault.verifyDetailed(frame);
// result.ok   → bool
// result.code → int  (código de motivo quando !ok)
// result.cid  → Uint8List (ID de conteúdo BLAKE3 de 32 bytes do frame)
```

---

### Tokens de Capacidade

Delegue acesso com escopo a outras identidades sem compartilhar chaves.
Os tokens são assinados pelo emissor, têm um timestamp de expiração e ficam vinculados a
uma chave pública Ed25519 específica — verificáveis por qualquer parte que possua a chave pública.

```dart
// Hash do recurso sendo protegido
final resourceCid = await InfusionFFI.cid(resourceBytes);

// Emitir um token READ válido por 24 horas
final token = await vault.issueCap(
  scopeCid:      resourceCid,
  rights:        0x01,   // bitmask: 0x01 = READ, 0x02 = WRITE
  expTs:         DateTime.now()
      .add(const Duration(hours: 24))
      .millisecondsSinceEpoch ~/ 1000,
  delegatedPub32: destinatarioPub32, // chave pública Ed25519 de 32 bytes
);

// Destinatário verifica assinatura, expiração e identidade
final valido = await vault.verifyCap(
  capToken:       token,
  requesterPub32: destinatarioPub32,
);

// Abrir um frame selado usando um token delegado
final plaintext = await vault.open(frame, capToken: token);
```

---

### Derivação de Chaves

Derive sub-chaves determinísticas de 32 bytes a partir do seed do cofre usando uma string
de contexto. Use isso para criptografar armazenamento local, derivar chaves por serviço ou
gerar identificadores estáveis — sem persistir segredos extras.

```dart
// String de contexto que identifica o propósito da chave derivada
final contexto = Uint8List.fromList(utf8.encode('storage:caixa_usuario'));
final boxKey   = await vault.deriveKey(contexto); // Uint8List (32 bytes)

// Índice cego pesquisável — hash determinístico de um termo em texto plano
// Útil para consultar campos criptografados sem vazar o valor
final idx = await vault.blindIndex('usuario@exemplo.com'); // Uint8List (32 bytes)
```

---

### Carteira Mnemônica BIP-39

Gere uma frase mnemônica legível e derive as chaves do cofre de forma determinística.
Armazene apenas a frase mnemônica (de preferência em armazenamento seguro);
re-derive as chaves sob demanda.

```dart
// Gerar uma nova frase mnemônica
final frase12 = await InfusionFFI.mnemonicGenerate(wordCount: 12);
final frase24 = await InfusionFFI.mnemonicGenerate(wordCount: 24);

// Restaurar chaves de uma frase existente
// Retorna JSON: {"enc_key_hex": "...", "sign_seed_hex": "..."}
final json = await InfusionFFI.mnemonicRestore(frase12);
final keys = jsonDecode(json) as Map<String, dynamic>;

final vault = await InfusionFFI.create(
  encKeyHex:   keys['enc_key_hex']   as String,
  signSeedHex: keys['sign_seed_hex'] as String,
);
```

---

### Assinaturas Ed25519

Assine mensagens arbitrárias e verifique assinaturas em relação a chaves públicas conhecidas.

```dart
final seed32  = /* seus 32 bytes de seed */;
final message = Uint8List.fromList(utf8.encode('conteúdo a assinar'));

// Assinar
final sig64 = await InfusionFFI.signWithSeed(seed32, message); // 64 bytes

// Derivar chave pública Ed25519 a partir do seed
final pub32 = await InfusionFFI.derivePubkey(seed32); // 32 bytes

// Verificar
final valido = await InfusionFFI.verifySignature(
  pub32: pub32,
  msg:   message,
  sig64: sig64,
);
```

---

### Identificadores de Conteúdo e Hashing

```dart
// ID de conteúdo BLAKE3 — identificador estável de 32 bytes para qualquer sequência de bytes
final cid = await InfusionFFI.cid(data); // Uint8List (32 bytes)

// SHA-256
final hashBytes = await InfusionFFI.sha256(data);       // Uint8List (32 bytes)
final hashHex   = await InfusionFFI.sha256Hex('input'); // String hex em minúsculas

// sha256Hex é útil para derivação de nonce OIDC / Apple Sign-In:
//   final hashedNonce = await InfusionFFI.sha256Hex(rawNonce);
```

---

## Desktop: Download de Binário

No macOS, Linux e Windows, `InfusionLoader.load()` (chamado internamente em cada
operação `InfusionFFI`) baixa o binário da plataforma do GitHub Releases, verifica o
checksum SHA-256 e o armazena em cache.

**A primeira execução requer acesso à internet.** Depois de em cache, o plugin funciona offline.

| Plataforma | Nome do arquivo |
|---|---|
| macOS (universal) | `libinfusion_ffi.dylib` |
| Linux x86_64 | `libinfusion_ffi-linux-x64.so` |
| Linux arm64 | `libinfusion_ffi-linux-arm64.so` |
| Windows x86_64 | `infusion_ffi-windows-x64.dll` |
| Windows arm64 | `infusion_ffi-windows-arm64.dll` |

---

## Testes

```bash
# Todas as plataformas
flutter test

# Web (valida carregamento do Wasm em navegador real)
flutter test --platform chrome
```

---

## Segurança

| Primitivo | Algoritmo | Observações |
|---|---|---|
| Criptografia autenticada | ChaCha20-Poly1305 | AEAD — `open()` rejeita frames adulterados |
| Assinaturas | Ed25519 | Alta performance, tempo constante, curva segura |
| Hash de conteúdo | BLAKE3 | Rápido, paralelo, criptograficamente seguro |
| Checksums | SHA-256 | Verificação de binários desktop e nonces OIDC |
| Derivação de chaves | HKDF | Sub-chaves determinísticas a partir do seed do cofre |
| Mnemônica | BIP-39 | 12 ou 24 palavras — restauração determinística de chaves |

Chaves secretas são ocultadas nos logs de debug (apenas primeiros 6 + últimos 4 caracteres hex).

---

## Licença

O wrapper Dart/Flutter é licenciado sob a **MIT License** — veja [LICENSE](LICENSE).

O core do Infusion (binários Rust compilados) é software proprietário — veja
[BINARY_LICENSE](BINARY_LICENSE). A redistribuição dos binários pré-compilados é permitida
apenas conforme descrito nesse arquivo.
