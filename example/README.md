# infusion_ffi_example

Minimal Flutter app that exercises the `infusion_ffi` loader and FFI wrapper.

## Run
```bash
flutter pub get
flutter run -d <device>
```

## Desktop Notes
- First run downloads the native library from GitHub Releases and caches it.
- Ensure network access is available on first run.

## Troubleshooting
- `Could not find <libname>`: ensure the GitHub release for the current package version includes the correct OS/arch asset and that network access is allowed.
