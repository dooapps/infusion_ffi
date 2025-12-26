# infusion_ffi_example

Minimal Flutter app that exercises the `infusion_ffi` loader and FFI wrapper.

## Run
```bash
flutter pub get
flutter run -d <device>
```

## Desktop Notes
- First run downloads the native library from GitHub Releases and caches it.
- For offline or local builds, set `INFUSION_LIB_PATH` to the shared library.

## Troubleshooting
- `Could not find <libname>`: ensure the GitHub release for the current package version includes the correct OS/arch asset, or set `INFUSION_LIB_PATH`.
