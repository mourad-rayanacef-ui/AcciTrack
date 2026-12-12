import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/bottom_sheet_scaffold.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';

class Pp20RequestInfoSheet extends ConsumerStatefulWidget {
  const Pp20RequestInfoSheet({required this.claim, super.key});

  final ClaimSummary claim;

  static Future<bool> show(BuildContext context, ClaimSummary claim) async {
    final res = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Pp20RequestInfoSheet(claim: claim),
    );
    return res ?? false;
  }

  @override
  ConsumerState<Pp20RequestInfoSheet> createState() =>
      _Pp20RequestInfoSheetState();
}

class _DraftInfoItem {
  _DraftInfoItem({
    this.type = InfoRequestItemType.text,
    String initialText = '',
  }) : controller = TextEditingController(text: initialText);

  InfoRequestItemType type;
  final TextEditingController controller;
}

class _Pp20RequestInfoSheetState extends ConsumerState<Pp20RequestInfoSheet> {
  final List<_DraftInfoItem> _items = [
    _DraftInfoItem(),
  ];
  final TextEditingController _messageController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorText;

  @override
  void dispose() {
    for (final item in _items) {
      item.controller.dispose();
    }
    _messageController.dispose();
    super.dispose();
  }

  void _addItem([
    InfoRequestItemType type = InfoRequestItemType.photo,
    String text = '',
  ]) {
    if (_items.length >= 10) return;
    setState(() {
      _items.add(_DraftInfoItem(type: type, initialText: text));
    });
  }

  void _applyTemplate(String key) {
    setState(() {
      if (key == 'plate') {
        _addItem(
          InfoRequestItemType.photo,
          'Close-up of the other vehicle plate',
        );
      } else if (key == 'papers') {
        _addItem(
          InfoRequestItemType.photo,
          'Clear photo of insurance certificate & driving licence',
        );
      } else {
        _addItem(
          InfoRequestItemType.text,
          'Clarify exact point of impact and lane direction',
        );
      }
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final validItems = <InfoRequestItemInput>[];
    for (final entry in _items) {
      final label = entry.controller.text.trim();
      if (label.isNotEmpty) {
        validItems.add(InfoRequestItemInput(type: entry.type, label: label));
      }
    }
    if (validItems.isEmpty) {
      setState(() {
        _errorText =
            l10n?.errorValidation ?? 'Please describe at least one item.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    final msg = _messageController.text.trim();
    final res = await ref.read(staffDecisionControllerProvider).requestInfo(
          claimId: widget.claim.id,
          items: validItems,
          message: msg.isEmpty ? null : msg,
        );
    if (!mounted) return;
    switch (res) {
      case Ok():
        Navigator.of(context).pop(true);
      case Err(:final failure):
        setState(() {
          _isSubmitting = false;
          _errorText = failure is NetworkFailure
              ? (l10n?.errorNetwork ?? 'Network unavailable.')
              : (l10n?.errorUnknown ?? 'Could not send request.');
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: BottomSheetScaffold(
        title: l10n?.pp20Title ?? 'Request information',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${widget.claim.claimNumber} · '
                      '${widget.claim.driverName}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (var i = 0; i < _items.length; i++) ...[
                      _InfoItemCard(
                        index: i + 1,
                        item: _items[i],
                        canRemove: _items.length > 1,
                        onTypeChanged: (t) =>
                            setState(() => _items[i].type = t),
                        onRemove: () => setState(() {
                          _items[i].controller.dispose();
                          _items.removeAt(i);
                        }),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    OutlinedButton.icon(
                      onPressed: _isSubmitting ? null : _addItem,
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n?.pp20AddItem ?? 'Add an item'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.button,
                        ),
                        side: const BorderSide(color: AppColors.border),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n?.pp20MessageLabel ??
                          'Message to the driver (optional)',
                      style: AppTypography.label,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextField(
                      controller: _messageController,
                      maxLines: 3,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(
                          borderRadius: AppRadius.borderMd,
                          borderSide: BorderSide(color: AppColors.border),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: PopupMenuButton<String>(
                        onSelected: _applyTemplate,
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'plate',
                            child: Text('Close-up of other vehicle plate'),
                          ),
                          PopupMenuItem(
                            value: 'papers',
                            child: Text('Clear insurance / licence photo'),
                          ),
                          PopupMenuItem(
                            value: 'clarify',
                            child: Text('Clarify accident circumstances'),
                          ),
                        ],
                        child: Chip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(l10n?.pp20UseTemplate ?? 'Use a template'),
                              const SizedBox(width: 4),
                              const Icon(Icons.keyboard_arrow_down, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_errorText != null) ...[
                    Text(
                      _errorText!,
                      style: AppTypography.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: l10n?.pp19Cancel ?? 'Cancel',
                          variant: AppButtonVariant.outlined,
                          onPressed: _isSubmitting
                              ? null
                              : () => Navigator.of(context).pop(false),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        flex: 2,
                        child: AppButton(
                          label: l10n?.pp20Send ?? 'Send request',
                          isLoading: _isSubmitting,
                          onPressed: _submit,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoItemCard extends StatelessWidget {
  const _InfoItemCard({
    required this.index,
    required this.item,
    required this.canRemove,
    required this.onTypeChanged,
    required this.onRemove,
  });

  final int index;
  final _DraftInfoItem item;
  final bool canRemove;
  final ValueChanged<InfoRequestItemType> onTypeChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppRadius.borderMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                l10n?.pp20ItemLabel(index) ?? 'Item $index',
                style: AppTypography.label,
              ),
              const Spacer(),
              SegmentedButton<InfoRequestItemType>(
                segments: [
                  ButtonSegment(
                    value: InfoRequestItemType.text,
                    label: Text(l10n?.pp20TypeAnswer ?? 'Answer'),
                  ),
                  ButtonSegment(
                    value: InfoRequestItemType.photo,
                    label: Text(l10n?.pp20TypePhoto ?? 'Photo'),
                  ),
                ],
                selected: {item.type},
                onSelectionChanged: (set) => onTypeChanged(set.first),
                style: const ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
              if (canRemove)
                IconButton(
                  onPressed: onRemove,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          TextField(
            controller: item.controller,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: l10n?.pp20ItemHint ??
                  'Describe what the driver needs to provide',
              filled: true,
              fillColor: AppColors.surface,
              border: const OutlineInputBorder(
                borderRadius: AppRadius.borderSm,
                borderSide: BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
