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

import 'package:flutter/material.dart';

import '../../../widgets/button_widgets/intent_button.dart';

/// Widget that defines the structure and look of groups on the settings screen.
class SettingsGroup extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final bool isActive;
  final void Function()? onPressed;
  final IconData? trailingIcon;
  final Widget? trailingWidget;

  const SettingsGroup({
    super.key,
    required this.title,
    this.children = const [],
    this.isActive = true,
    this.onPressed,
    this.trailingIcon,
    this.trailingWidget,
  }) : assert(
         trailingIcon == null || trailingWidget == null,
         'Only one of trailingIcon or trailingWidget can be set.',
       );

  /// A trailing widget like a switch belongs to the title, so a screen reader
  /// announces both as one element instead of a switch without a name.
  Widget _mergeWithTrailingWidget(Widget tile) =>
      trailingWidget == null ? tile : MergeSemantics(child: tile);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.0),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor,
              blurRadius: 4.0,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Material(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(8.0),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  onPressed != null
                      ? _mergeWithTrailingWidget(
                          ListTile(
                            dense: true,
                            isThreeLine: false,
                            enabled: isActive,
                            onTap: isActive ? onPressed : null,
                            title: Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: isActive ? null : Colors.grey,
                              ),
                              overflow: TextOverflow.fade,
                              softWrap: false,
                            ),
                            trailing: SizedBox(
                              width: 48,
                              child: trailingWidget != null
                                  ? Center(child: trailingWidget)
                                  // The arrow does what tapping the row does,
                                  // so a screen reader skips it.
                                  : ExcludeSemantics(
                                      child: IntentButton.icon(
                                        intent: ActionIntent.confirm,
                                        onPressed: isActive ? onPressed : null,
                                        icon:
                                            trailingIcon ??
                                            Icons.arrow_forward_ios,
                                      ),
                                    ),
                            ),
                          ),
                        )
                      : ListTile(
                          dense: true,
                          isThreeLine: false,
                          enabled: isActive,
                          title: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: isActive ? null : Colors.grey,
                            ),
                            overflow: TextOverflow.fade,
                            softWrap: false,
                          ),
                        ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
                    child: Column(children: children),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
