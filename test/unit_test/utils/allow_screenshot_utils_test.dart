import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privacyidea_authenticator/utils/allow_screenshot_utils.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('com.flutterplaza.no_screenshot_methods');
  final calls = <String>[];
  var fail = false;
  var pluginResult = true;

  setUp(() {
    calls.clear();
    fail = false;
    pluginResult = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      if (fail) throw PlatformException(code: 'error');
      return pluginResult;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  group('AllowScreenshotUtils toggle', () {
    test('toggle with screenshots currently allowed disallows them (screenshotOff)', () async {
      expect(await AllowScreenshotUtils().toggleAllowScreenshots(true), isTrue);
      expect(calls, ['screenshotOff']);
    });

    test('toggle with screenshots currently disallowed allows them (screenshotOn)', () async {
      expect(await AllowScreenshotUtils().toggleAllowScreenshots(false), isTrue);
      expect(calls, ['screenshotOn']);
    });

    test('allowScreenshots / disallowScreenshots invoke the matching method', () async {
      expect(await AllowScreenshotUtils().allowScreenshots(), isTrue);
      expect(await AllowScreenshotUtils().disallowScreenshots(), isTrue);
      expect(calls, ['screenshotOn', 'screenshotOff']);
    });

    test('returns false when the platform call fails', () async {
      fail = true;
      expect(await AllowScreenshotUtils().allowScreenshots(), isFalse);
      expect(await AllowScreenshotUtils().disallowScreenshots(), isFalse);
      expect(await AllowScreenshotUtils().toggleAllowScreenshots(true), isFalse);
      expect(await AllowScreenshotUtils().toggleAllowScreenshots(false), isFalse);
    });

    test('on iOS returns true even if the plugin reports false', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      pluginResult = false;
      expect(await AllowScreenshotUtils().allowScreenshots(), isTrue);
      expect(await AllowScreenshotUtils().disallowScreenshots(), isTrue);
      expect(await AllowScreenshotUtils().toggleAllowScreenshots(true), isTrue);
      expect(await AllowScreenshotUtils().toggleAllowScreenshots(false), isTrue);
      expect(calls, ['screenshotOn', 'screenshotOff', 'screenshotOff', 'screenshotOn']);
    });

    test('on Android returns the plugin result false', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      pluginResult = false;
      expect(await AllowScreenshotUtils().allowScreenshots(), isFalse);
      expect(await AllowScreenshotUtils().disallowScreenshots(), isFalse);
      expect(await AllowScreenshotUtils().toggleAllowScreenshots(true), isFalse);
      expect(await AllowScreenshotUtils().toggleAllowScreenshots(false), isFalse);
      expect(calls, ['screenshotOn', 'screenshotOff', 'screenshotOff', 'screenshotOn']);
    });
  });
}
