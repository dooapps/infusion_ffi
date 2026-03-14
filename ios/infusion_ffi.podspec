Pod::Spec.new do |s|
  s.name             = 'infusion_ffi'
  s.version          = '1.4.0-dev.1'
  s.summary          = 'FFI wrapper for Infusion core (prebuilt xcframework via InfusionFFI).'
  s.description      = 'Public plugin that links to prebuilt native library without exposing Rust sources.'
  s.homepage         = 'https://github.com/dooapps/infusion'
  s.license          = { :type => 'Proprietary' }
  s.author           = { 'dooapps' => 'support@dooapps.dev' }
  s.source           = { :git => 'https://github.com/dooapps/infusion.git', :tag => 'v1.4.0-dev.1' }

  s.source_files = 'Classes/**/*'
  s.public_header_files = 'Classes/**/*.h'
  s.dependency 'Flutter'
  
  s.vendored_frameworks = 'InfusionFFI.xcframework'

  s.platform     = :ios, '12.0'
  s.swift_version = '5.0'
end
