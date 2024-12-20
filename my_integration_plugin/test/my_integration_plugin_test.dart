import 'package:flutter_test/flutter_test.dart';
import 'package:my_integration_plugin/my_integration_plugin.dart';
import 'package:my_integration_plugin/my_integration_plugin_platform_interface.dart';
import 'package:my_integration_plugin/my_integration_plugin_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockMyIntegrationPluginPlatform
    with MockPlatformInterfaceMixin
    implements MyIntegrationPluginPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
}

void main() {
  final MyIntegrationPluginPlatform initialPlatform = MyIntegrationPluginPlatform.instance;

  test('$MethodChannelMyIntegrationPlugin is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelMyIntegrationPlugin>());
  });

  test('getPlatformVersion', () async {
    MyIntegrationPlugin myIntegrationPlugin = MyIntegrationPlugin();
    MockMyIntegrationPluginPlatform fakePlatform = MockMyIntegrationPluginPlatform();
    MyIntegrationPluginPlatform.instance = fakePlatform;

    expect(await myIntegrationPlugin.getPlatformVersion(), '42');
  });
}
