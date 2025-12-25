#import "InfusionFfiPlugin.h"

@implementation InfusionFfiPlugin
+ (void)registerWithRegistrar:(NSObject<FlutterPluginRegistrar>*)registrar {
  // No-op. Dart uses DynamicLibrary.process() or native symbols exposed by the xcframework.
}
@end
