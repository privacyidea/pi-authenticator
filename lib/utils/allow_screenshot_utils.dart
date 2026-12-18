/*
 * privacyIDEA Authenticator
 *
 * Author: Frank Merkel <frank.merkel@netknights.it>
 *
 * Copyright (c) 2025 NetKnights GmbH
 *
 * Licensed under the Apache License, Version 2.0 (the 'License');
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an 'AS IS' BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
import 'package:flutter/foundation.dart';
import 'package:no_screenshot/no_screenshot.dart';

import 'logger.dart';

class AllowScreenshotUtils {
  /// The plugin reports false on Android only when FLAG_SECURE could not be
  /// changed. On iOS it also reports false on a Mac host and before the first
  /// window exists, so the result is ignored there.
  bool _failedOnAndroid(bool result) => defaultTargetPlatform == TargetPlatform.android && !result;

  /// Enables the ability to take screenshots
  /// Returns true if the operation was successful
  Future<bool> allowScreenshots() async {
    try {
      final result = await NoScreenshot.instance.screenshotOn();
      if (_failedOnAndroid(result)) return false;
      Logger.info("Screenshots allowed");
      return true;
    } catch (e, s) {
      Logger.warning("Failed to allow screenshots", error: e, stackTrace: s);
      return false;
    }
  }

  /// Disables the ability to take screenshots
  /// Returns true if the operation was successful
  Future<bool> disallowScreenshots() async {
    try {
      final result = await NoScreenshot.instance.screenshotOff();
      if (_failedOnAndroid(result)) return false;
      Logger.info("Screenshots not allowed");
      return true;
    } catch (e, s) {
      Logger.warning("Failed to disallow screenshots", error: e, stackTrace: s);
      return false;
    }
  }

  /// Toggles the ability to take screenshots
  /// Returns true if the operation was successful
  Future<bool> toggleAllowScreenshots(bool screenshotsCurrentlyAllowed) {
    if (screenshotsCurrentlyAllowed) {
      return disallowScreenshots();
    } else {
      return allowScreenshots();
    }
  }
}
