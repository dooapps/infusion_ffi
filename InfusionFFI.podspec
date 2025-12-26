Pod::Spec.new do |s|
  s.name         = 'InfusionFFI'
  s.version      = '1.3.15'
  s.summary      = 'Prebuilt xcframework for Infusion FFI.'
  s.description  = 'Binary-only xcframework. No Rust sources exposed.'
  s.homepage     = 'https://github.com/dooapps/infusion_ffi'
  s.license      = { :type => 'Proprietary' }
  s.author       = { 'dooapps' => 'girls4defi@girls4defi.com' }

  s.source       = { 
    :http => 'https://github.com/dooapps/infusion_ffi/releases/download/v1.3.15/InfusionFFI.xcframework.zip',
    :sha256 => 'a80599f11e6ab1f765101bece7d0650e16546d7ac466b5fd7fa3bf83078a3ad3'
  }
  s.vendored_frameworks = 'InfusionFFI.xcframework'
  s.platform     = :ios, '12.0'
end
