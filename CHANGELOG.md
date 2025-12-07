## 1.1.0

- Added `infusion_derive_key` (FFI) for deriving sub-keys (e.g. Hive encryption) from the master seed.
- Aligned `init` parameters to accept hex-encoded `enc_key` and `sign_seed` matching Rust FFI.
- Added `InfusionManager` logic for IP Vault identity management.

## 1.0.0

- Initial release.
- Added support for downloading prebuilt binaries (AAR/XCFramework) from GitHub Releases.
- API wrapper for Infusion core.
