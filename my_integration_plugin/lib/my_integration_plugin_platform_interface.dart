import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'my_integration_plugin_method_channel.dart';

abstract class MyIntegrationPluginPlatform extends PlatformInterface {
  /// Constructs a MyIntegrationPluginPlatform.
  MyIntegrationPluginPlatform() : super(token: _token);

  static final Object _token = Object();

  static MyIntegrationPluginPlatform _instance = MethodChannelMyIntegrationPlugin();

  /// The default instance of [MyIntegrationPluginPlatform] to use.
  ///
  /// Defaults to [MethodChannelMyIntegrationPlugin].
  static MyIntegrationPluginPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [MyIntegrationPluginPlatform] when
  /// they register themselves.
  static set instance(MyIntegrationPluginPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
