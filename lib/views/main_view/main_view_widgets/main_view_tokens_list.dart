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
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:privacyidea_authenticator/utils/riverpod/riverpod_providers/generated_providers/sortable_notifier.dart';
import 'package:privacyidea_authenticator/utils/riverpod/riverpod_providers/generated_providers/token_container_notifier.dart';

import '../../../../../../../views/main_view/main_view_widgets/token_widgets/token_widget_builder.dart';
import '../../../model/mixins/sortable_mixin.dart';
import '../../../model/riverpod_states/settings_state.dart';
import '../../../model/token_folder.dart';
import '../../../model/tokens/push_token.dart';
import '../../../model/tokens/token.dart';
import '../../../utils/riverpod/riverpod_providers/generated_providers/settings_notifier.dart';
import '../../../utils/riverpod/riverpod_providers/state_providers/dragging_sortable_provider.dart';
import '../../../widgets/default_refresh_indicator.dart';
import '../../../widgets/drag_item_scroller.dart';
import '../../../widgets/introduction_widgets/token_introduction.dart';
import '../../../widgets/pi_slidable.dart';
import 'drag_target_divider.dart';
import 'folder_widgets/token_folder_widget.dart';
import 'no_token_screen.dart';

class MainViewTokensList extends ConsumerStatefulWidget {
  final GlobalKey<NestedScrollViewState> nestedScrollViewKey;

  const MainViewTokensList({super.key, required this.nestedScrollViewKey});

  @override
  ConsumerState<MainViewTokensList> createState() => _MainViewTokensListState();

  static List<Widget> _buildSortableWidgets({
    required List<SortableMixin> sortables,
    required SortableMixin? draggingSortable,
    required bool hidePushTokens,
  }) {
    if (sortables.isEmpty) return [];
    sortables = sortables.toList();
    if (hidePushTokens) sortables.removeWhere((t) => t is PushToken);
    return buildSortableWidgets(
      sortables: sortables,
      draggingSortable: draggingSortable,
    );
  }

  static List<Widget> buildSortableWidgets({
    required List<SortableMixin> sortables,
    required SortableMixin? draggingSortable,
  }) {
    List<Widget> widgets = [];
    sortables = sortables.toList();
    if (sortables.isEmpty) return [];
    sortables.sort((a, b) => a.compareTo(b));

    Map<TokenFolder, List<Token>> folderTokensMap = {};
    for (var sortable in sortables) {
      if (sortable is TokenFolder) {
        folderTokensMap[sortable] = sortables
            .where((s) => s is Token && s.folderId == sortable.folderId)
            .cast<Token>()
            .toList();
      }
    }
    sortables.removeWhere(
      (sortable) =>
          sortable is Token &&
          folderTokensMap.keys.any((f) => f.folderId == sortable.folderId),
    );
    bool introductionAdded = false;

    for (var i = 0; i < sortables.length; i++) {
      final sortable = sortables[i];
      final previousSortable = i == 0 ? null : sortables.elementAtOrNull(i - 1);
      final isFirst = i == 0;
      final isDraggingTheCurrent = draggingSortable == sortable;
      final previousWasExpandedFolder =
          previousSortable is TokenFolder && previousSortable.isExpanded;
      final currentIsExpandedFolder =
          sortable is TokenFolder && sortable.isExpanded;
      final folderTokens = sortable is TokenFolder
          ? folderTokensMap[sortable]
          : null;

      // 1. Add a divider if the current sortable is not the one which is dragged
      // 2. Don't add a divider if the current sortable is the first
      // 3. Don't add a divider after an expanded folder
      // 4. Ignore 2. and 3. if there is a sortable that is dragged
      //           1                     2                      3                           4
      if (!isDraggingTheCurrent &&
          ((!isFirst && !previousWasExpandedFolder) ||
              draggingSortable != null)) {
        widgets.add(
          DragTargetDivider(
            // The divider should be invisible if the upcoming folder is expanded
            opacity: currentIsExpandedFolder && draggingSortable == null
                ? 0
                : 1,
            dependingFolder: null,
            previousSortable: previousSortable,
            nextSortable: sortable,
          ),
        );
      }

      if (sortable is Token) {
        widgets.add(
          introductionAdded
              ? TokenWidgetBuilder.fromToken(token: sortable)
              : TokenIntroduction(
                  key: Key(
                    'mainview_introduction_${sortable.runtimeType}${sortable.sortIndex}',
                  ),
                  child: TokenWidgetBuilder.fromToken(token: sortable),
                ),
        );
        introductionAdded = true;
        continue;
      }

      if (sortable is TokenFolder) {
        widgets.add(
          TokenFolderWidget(
            folder: sortable,
            folderTokens: folderTokens!,
            key: ValueKey(
              'mainview_${sortable.runtimeType}_${sortable.folderId}',
            ),
          ),
        );
        continue;
      }
    }
    widgets.add(
      (draggingSortable != null)
          ? DragTargetDivider(
              dependingFolder: null,
              previousSortable: sortables.last,
              nextSortable: null,
              bottomPadding: 110,
            )
          : const SizedBox(height: 110),
    );
    return widgets;
  }
}

class _MainViewTokensListState extends ConsumerState<MainViewTokensList> {
  final listViewKey = GlobalKey();
  final scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    final draggingSortable = ref.watch(draggingSortableProvider);
    final sortables = ref.watch(sortablesProvider).value ?? [];
    final hidePushTokens =
        ref
            .watch(settingsProvider)
            .whenOrNull(data: (data) => data.hidePushTokens) ??
        SettingsState.hidePushTokensDefault;

    final hasFinalizedContainers = ref
        .watch(tokenContainerProvider)
        .whenOrNull(data: (data) => data.hasFinalizedContainers);
    if ((sortables.isEmpty && hasFinalizedContainers != true)) {
      return const NoTokenScreen();
    }

    // Tapping beside the tokens only dismisses the keyboard and closes open
    // actions. That is no action of its own for screen readers, which would
    // otherwise announce an empty element over the whole list.
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      child: SlidableAutoCloseBehavior(
        child: Builder(
          builder: (innerContext) {
            return GestureDetector(
              onTap: () async {
                for (var controller in ref.read(piSlidablesRef)) {
                  controller.close();
                }
              },
              excludeFromSemantics: true,
              child: Stack(
                children: [
                  Column(
                    children: [
                      Flexible(
                        child: DefaultRefreshIndicator(
                          child: SizedBox(
                            height: 9999,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Opacity(
                                    opacity: 0,
                                    child: DragTargetDivider(
                                      dependingFolder: null,
                                      previousSortable: sortables.isNotEmpty
                                          ? sortables.last
                                          : null,
                                      nextSortable: null,
                                      bottomPadding: 1,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  DefaultRefreshIndicator(
                    listViewKey: listViewKey,
                    scrollController: scrollController,
                    child: DragItemScroller(
                      listViewKey: listViewKey,
                      itemIsDragged: draggingSortable != null,
                      scrollController: scrollController,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: MainViewTokensList._buildSortableWidgets(
                          sortables: sortables,
                          draggingSortable: draggingSortable,
                          hidePushTokens: hidePushTokens,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
