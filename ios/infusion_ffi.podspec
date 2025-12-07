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
  
  # Download prebuilt XCFramework from GitHub Releases
  s.prepare_command = <<-CMD
    VERSION="1.0.0"
    URL="https://github.com/dooapps/infusion/releases/download/v$VERSION/InfusionFFI.xcframework.zip"
    ZIP_FILE="InfusionFFI.xcframework.zip"
    
    if [ ! -d "InfusionFFI.xcframework" ]; then
      echo "Downloading InfusionFFI.xcframework from $URL"
      curl -L -o "$ZIP_FILE" "$URL"
      unzip -q "$ZIP_FILE"
      rm "$ZIP_FILE"
    else
      echo "InfusionFFI.xcframework already exists."
    fi
  CMD

  s.vendored_frameworks = 'InfusionFFI.xcframework'

  s.platform     = :ios, '12.0'
  s.swift_version = '5.0'
end

