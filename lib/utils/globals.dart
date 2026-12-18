/*
  privacyIDEA Authenticator

  Authors: Timo Sturm <timo.sturm@netknights.it>
           Frank Merkel <frank.merkel@netknights.it>
  Copyright (c) 2017-2025 NetKnights GmbH

  Licensed under the Apache License, Version 2.0 (the 'License');
  you may not use this file except in compliance with the License.
  You may obtain a copy of the License at

  http://www.apache.org/licenses/LICENSE-2.0

  Unless required by applicable law or agreed to in writing, software
  distributed under the License is distributed on an 'AS IS' BASIS,
  WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
  See the License for the specific language governing permissions and
  limitations under the License.
*/

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import '../model/enums/patch_note_type.dart';
import '../model/version.dart';
import 'current_route_observer.dart';

Map<Version, Map<PatchNoteType, List<String>>> getLocalizedPatchNotes(
  AppLocalizations localizations,
) => {
  const Version(4, 8, 2): {
    PatchNoteType.bugFix: [
      localizations.patchNotesV4_8_2BugFix1,
      localizations.patchNotesV4_8_2BugFix2,
      localizations.patchNotesV4_8_2BugFix3,
      localizations.patchNotesV4_8_2BugFix4,
      localizations.patchNotesV4_8_2BugFix5,
    ],
    PatchNoteType.improvement: [
      localizations.patchNotesV4_8_2Improvement1,
      localizations.patchNotesV4_8_2Improvement2,
    ],
    PatchNoteType.newFeature: [localizations.patchNotesV4_8_2NewFeature1],
  },
  const Version(4, 8, 1): {
    PatchNoteType.bugFix: [
      localizations.patchNotesV4_8_1BugFix1,
      localizations.patchNotesV4_8_1BugFix2,
      localizations.patchNotesV4_8_1BugFix3,
    ],
    PatchNoteType.improvement: [localizations.patchNotesV4_8_1Improvement1],
    PatchNoteType.newFeature: [localizations.patchNotesV4_8_1NewFeature1],
  },
  const Version(4, 8, 0): {
    PatchNoteType.bugFix: [
      localizations.patchNotesV4_8_0BugFix1,
      localizations.patchNotesV4_8_0BugFix2,
      localizations.patchNotesV4_8_0BugFix3,
    ],
    PatchNoteType.improvement: [
      localizations.patchNotesV4_8_0Improvement1,
      localizations.patchNotesV4_8_0Improvement2,
    ],
    PatchNoteType.newFeature: [
      localizations.patchNotesV4_8_0NewFeature1,
      localizations.patchNotesV4_8_0NewFeature2,
      localizations.patchNotesV4_8_0NewFeature3,
    ],
  },
  const Version(4, 7, 3): {
    PatchNoteType.bugFix: [
      localizations.patchNotesV4_7_3BugFix1,
      localizations.patchNotesV4_7_3BugFix2,
    ],
    PatchNoteType.improvement: [localizations.patchNotesV4_7_3Improvement1],
    PatchNoteType.newFeature: [
      localizations.patchNotesV4_7_3NewFeature1,
      localizations.patchNotesV4_7_3NewFeature2,
    ],
  },
  const Version(4, 7, 2): {
    PatchNoteType.improvement: [localizations.patchNotesV4_7_2Improvement1],
  },
  const Version(4, 7, 1): {
    PatchNoteType.bugFix: [localizations.patchNotesV4_7_1BugFix1],
  },
  const Version(4, 7, 0): {
    PatchNoteType.improvement: [
      localizations.patchNotesV4_7_0Improvement1,
      localizations.patchNotesV4_7_0Improvement2,
      localizations.patchNotesV4_7_0Improvement3,
    ],
    PatchNoteType.newFeature: [
      localizations.patchNotesV4_7_0NewFeature1,
      localizations.patchNotesV4_7_0NewFeature2,
    ],
  },
  const Version(4, 6, 1): {
    PatchNoteType.bugFix: [localizations.patchNotesV4_6_1BugFix1],
    PatchNoteType.improvement: [localizations.patchNotesV4_6_1Improvement1],
  },
  const Version(4, 6, 0): {
    PatchNoteType.bugFix: [localizations.patchNotesV4_6_0BugFix1],
    PatchNoteType.improvement: [localizations.patchNotesV4_6_0Improvement1],
  },
  const Version(4, 5, 3): {
    PatchNoteType.bugFix: [
      localizations.patchNotesV4_5_3BugFix1,
      localizations.patchNotesV4_5_3BugFix2,
    ],
  },
  const Version(4, 5, 1): {
    PatchNoteType.newFeature: [
      localizations.patchNotesV4_5_1NewFeature1,
      localizations.patchNotesV4_5_1NewFeature2,
      localizations.patchNotesV4_5_1NewFeature3,
    ],
    PatchNoteType.bugFix: [localizations.patchNotesV4_5_1BugFix1],
  },
  const Version(4, 5, 0): {
    PatchNoteType.newFeature: [localizations.patchNotesV4_5_0NewFeature1],
    PatchNoteType.bugFix: [localizations.patchNotesV4_5_0BugFix1],
  },
  const Version(4, 4, 2): {
    PatchNoteType.newFeature: [
      localizations.patchNotesV4_4_2NewFeature1,
      localizations.patchNotesV4_4_2NewFeature2,
    ],
    PatchNoteType.improvement: [localizations.patchNotesV4_4_2Improvement1],
  },
  const Version(4, 4, 0): {
    PatchNoteType.newFeature: [
      localizations.patchNotesV4_4_0NewFeature1,
      localizations.patchNotesV4_4_0NewFeature2,
    ],
    PatchNoteType.improvement: [
      localizations.patchNotesV4_4_0Improvement1,
      localizations.patchNotesV4_4_0Improvement2,
    ],
  },
  const Version(4, 3, 1): {
    PatchNoteType.bugFix: [localizations.patchNotesV4_3_1BugFix1],
    PatchNoteType.improvement: [localizations.patchNotesV4_3_1Improvement1],
  },
  const Version(4, 3, 0): {
    PatchNoteType.newFeature: [
      localizations.patchNotesV4_3_0NewFeature1,
      localizations.patchNotesV4_3_0NewFeature2,
      localizations.patchNotesV4_3_0NewFeature3,
      localizations.patchNotesV4_3_0NewFeature4,
      localizations.patchNotesV4_3_0NewFeature5,
      localizations.patchNotesV4_3_0NewFeature6,
    ],
  },
};

final globalSnackbarKey = GlobalKey<ScaffoldMessengerState>();
final globalNavigatorKey = GlobalKey<NavigatorState>();

/// Attached to the app's navigator; tells error reports which page was open.
final appRouteObserver = CurrentRouteObserver();
final Future<GlobalKey<NavigatorState>> contextedGlobalNavigatorKey = Future(
  () async => await _getContextedGlobalNavigatorKey(),
);
BuildContext? get globalContextSync {
  try {
    return globalNavigatorKey.currentContext;
  } catch (e) {
    return null;
  }
}

final Future<BuildContext> globalContext = Future(
  () async => await _getContextedGlobalNavigatorKey(),
).then((value) => value.currentContext!);
Future<GlobalKey<NavigatorState>> _getContextedGlobalNavigatorKey() async {
  if (globalNavigatorKey.currentContext != null) {
    return globalNavigatorKey;
  } else {
    return await Future.delayed(
      const Duration(milliseconds: 500),
      _getContextedGlobalNavigatorKey,
    );
  }
}

final policyStatementUri = Uri.parse(
  "https://netknights.it/en/privacy-statement/",
);
final piAuthenticatorGitHubUri = Uri.parse(
  "https://github.com/privacyidea/pi-authenticator",
);

// The highest version of the pipush Tokentype that this client supports.
const maxPushTokenVersion = 1;

WidgetRef? _globalRef;

/// The [WidgetRef] of the app's root widget, or `null` if there is currently no
/// mounted widget to read providers with.
///
/// Returns `null` before the root widget is built for the first time and again
/// after it has been unmounted, e.g. while the app is shutting down. Reading a
/// provider with the [WidgetRef] of an unmounted widget throws a [StateError],
/// so callers outside of the widget tree must always go through this getter
/// instead of holding on to a [WidgetRef].
WidgetRef? get globalRef {
  final ref = _globalRef;
  if (ref == null || !ref.context.mounted) return null;
  return ref;
}

set globalRef(WidgetRef? ref) => _globalRef = ref;

// Must be set before runApp() is called.
FirebaseOptions? appFirebaseOptions;
