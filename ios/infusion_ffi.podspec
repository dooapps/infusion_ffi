Pod::Spec.new do |s|
  s.name             = 'infusion_ffi'
  s.version          = '0.1.0'
  s.summary          = 'FFI wrapper for Infusion core (prebuilt xcframework via InfusionFFI).'
  s.description      = 'Public plugin that links to prebuilt native library without exposing Rust sources.'
  s.homepage         = 'https://github.com/dooapps/infusion'
  s.license          = { :type => 'Proprietary' }
  s.author           = { 'dooapps' => 'support@dooapps.dev' }
  s.source           = { :git => 'https://github.com/dooapps/infusion.git', :tag => 'v0.1.0' }

  s.source_files = 'Classes/**/*'
  # Build from source via script
  s.script_phase = {
    :name => 'Build Rust',
    :script => 'cd "${PODS_TARGET_SRCROOT}/../../.." && chmod +x scripts/build_sdks.sh && ./scripts/build_sdks.sh && cp -R build/InfusionFFI.xcframework ${PODS_TARGET_SRCROOT}/',
    :execution_position => :before_compile
  }
  s.vendored_frameworks = 'InfusionFFI.xcframework'

  s.platform     = :ios, '12.0'
  s.swift_version = '5.0'
end

