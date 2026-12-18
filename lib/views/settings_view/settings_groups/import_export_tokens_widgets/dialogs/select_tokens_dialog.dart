/*
 * privacyIDEA Authenticator
 *
 * Author: Frank Merkel <frank.merkel@netknights.it>
 *
 * Copyright (c) 2024-2025 NetKnights GmbH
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

import '../../../../../l10n/app_localizations.dart';
import '../../../../../model/extensions/token_list_extension.dart';
import '../../../../../model/tokens/token.dart';
import '../../../../../utils/riverpod/riverpod_providers/generated_providers/token_notifier.dart';
import '../../../../../widgets/dialog_widgets/default_dialog.dart';
import '../../../../../widgets/select_tokens_widget.dart';

class SelectExportTokensDialog extends ConsumerStatefulWidget {
  final bool multiSelect;
  final Widget Function(Set<Token> tokens) dialogBuilder;

  /// Runs once the tokens are picked, before [dialogBuilder] shows them; the
  /// export stops when it returns false. Picking first lets it ask for the
  /// lock the picked tokens require.
  final Future<bool> Function(Set<Token> tokens)? authorize;
  const SelectExportTokensDialog({
    this.multiSelect = true,
    required this.dialogBuilder,
    this.authorize,
    super.key,
  });

  @override
  ConsumerState<SelectExportTokensDialog> createState() =>
      _SelectTokensDialogState();
}

class _SelectTokensDialogState extends ConsumerState<SelectExportTokensDialog> {
  final Set<Token> _selectedTokens = {};
  @override
  Widget build(BuildContext context) {
    final allTokens =
        ref.watch(tokenProvider).value?.tokens ?? [];
    final exportableTokens = allTokens.exportableTokens.toSet();
    final hiddenCount = allTokens.length - exportableTokens.length;
    final theme = Theme.of(context);
    final appLocalizations = AppLocalizations.of(context)!;
    return DefaultDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              appLocalizations.selectTokensToExport(widget.multiSelect ? 2 : 1),
            ),
          ),
          IconButton(
            tooltip: appLocalizations.selectTokensToExportHelpTitle,
            onPressed: _showHelpDialog,
            icon: Icon(
              Icons.help_outline_rounded,
              color: theme.textTheme.bodyMedium?.color,
            ),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hiddenCount > 0)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      appLocalizations.hiddenTokensAmountHint(hiddenCount),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          SelectTokensWidget(
            multiSelect: widget.multiSelect,
            tokens: exportableTokens,
            onSelect: widget.multiSelect
                ? (selected, _) {
                    setState(() {
                      _selectedTokens.clear();
                      _selectedTokens.addAll(selected);
                    });
                  }
                : (selected, _) {
                    _showExportDialog(selected);
                  },
          ),
        ],
      ),
      actions: [
        DialogAction(
          label: appLocalizations.cancel,
          intent: ActionIntent.cancel,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        if (widget.multiSelect)
          DialogAction(
            label: appLocalizations.export,
            intent: ActionIntent.confirm,
            onPressed: _selectedTokens.isNotEmpty
                ? () {
                    _showExportDialog(_selectedTokens);
                  }
                : null,
          ),
      ],
    );
  }

  Future<void> _showExportDialog(Set<Token> tokens) async {
    if (tokens.isEmpty) return;
    if (widget.authorize != null && !await widget.authorize!(tokens)) return;
    if (!mounted) return;
    final isExported = await showDialog<bool>(
      useRootNavigator: false,
      context: context,
      builder: (context) => widget.dialogBuilder(tokens),
    );
    if (isExported == true && mounted) Navigator.of(context).pop(isExported);
  }

  void _showHelpDialog() => showDialog(
    context: context,
    builder: (context) => DefaultDialog(
      title: Text(AppLocalizations.of(context)!.selectTokensToExportHelpTitle),
      content: SelectTokensToExportHelpContentWidget(),
    ),
  );
}

class SelectTokensToExportHelpContentWidget extends StatelessWidget {
  const SelectTokensToExportHelpContentWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(appLocalizations.selectTokensToExportHelpContent1),
        SizedBox(height: 8),
        Text(appLocalizations.selectTokensToExportHelpContent2),
      ],
    );
  }
}
