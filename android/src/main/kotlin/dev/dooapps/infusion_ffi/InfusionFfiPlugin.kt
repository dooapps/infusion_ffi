package dev.dooapps.infusion_ffi

import androidx.annotation.NonNull
import io.flutter.embedding.engine.plugins.FlutterPlugin

class InfusionFfiPlugin: FlutterPlugin {
  companion object {
    @Volatile private var loaded = false
    private val lock = Any()
    private val candidates = listOf("infusion", "infusion_ffi")
  }

  override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
    ensureLoaded()
  }
  override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
  }

  private fun ensureLoaded() {
    if (loaded) return
    synchronized(lock) {
      if (loaded) return
      var lastError: UnsatisfiedLinkError? = null
      for (name in candidates) {
        try {
          System.loadLibrary(name)
          loaded = true
          return
        } catch (e: UnsatisfiedLinkError) {
          lastError = e
        }
      }
      if (lastError != null) {
        throw lastError
      }
    }
  }
}
