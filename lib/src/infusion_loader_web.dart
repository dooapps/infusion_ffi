import 'package:infusion_ffi/src/infusion_wasm_runtime.dart';

class InfusionLoader {
  static Future<Object> load() async {
    return InfusionWasmRuntime.instance();
  }
}
