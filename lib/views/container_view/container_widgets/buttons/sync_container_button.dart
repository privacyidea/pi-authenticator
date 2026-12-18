/*
 * privacyIDEA Authenticator
 *
 * Author: Frank Merkel <frank.merkel@netknights.it>
 *
 * Copyright (c) 2026 NetKnights GmbH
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
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../model/enums/sync_state.dart';
import '../../../../model/token_container.dart';
import '../../../../utils/riverpod/riverpod_providers/generated_providers/token_container_notifier.dart';
import '../../../../utils/riverpod/riverpod_providers/generated_providers/token_notifier.dart';
import '../../../../widgets/button_widgets/intent_button.dart';

class SyncContainerButton extends ConsumerWidget {
  final TokenContainerFinalized container;
  final bool isPreview;

  const SyncContainerButton({
    required this.isPreview,
    required this.container,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (isPreview) return const Icon(Icons.sync, size: 40);

    final currentContainer = ref
        .watch(tokenContainerProvider)
        .whenOrNull(
          data: (state) => state.currentOf<TokenContainerFinalized>(container),
        );

    return IntentButton(
      intent: ActionIntent.neutral,
      semanticsLabel: AppLocalizations.of(context)!.sync,
      isLoading: currentContainer?.syncState == SyncState.syncing,
      onPressed: () async {
        final tokenState = await ref.read(tokenProvider.future);
        if (!context.mounted) return;
        await ref
            .read(tokenContainerProvider.notifier)
            .syncContainers(
              tokenState: tokenState,
              containersToSync: [container],
              isManually: true,
            );
      },
      child: const Icon(Icons.sync, size: 40),
    );
  }
}
