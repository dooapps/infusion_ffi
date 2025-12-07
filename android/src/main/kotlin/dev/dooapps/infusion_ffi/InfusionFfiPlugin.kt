package dev.dooapps.infusion_ffi

import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin

class InfusionFfiPlugin: FlutterPlugin {
  override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    // AAR provides the native .so and registers JNI if needed.
    // Nothing to do here for pure FFI; Dart side uses DynamicLibrary.process().
  }
  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
  }
}

