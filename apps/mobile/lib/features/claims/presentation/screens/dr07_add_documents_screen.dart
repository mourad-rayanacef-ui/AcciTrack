import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';

class Dr07AddDocumentsScreen extends ConsumerStatefulWidget {
  const Dr07AddDocumentsScreen({required this.claimId, super.key});

  final String claimId;

  @override
  ConsumerState<Dr07AddDocumentsScreen> createState() =>
      _Dr07AddDocumentsScreenState();
}

class _Dr07AddDocumentsScreenState
    extends ConsumerState<Dr07AddDocumentsScreen> {
  final _notesController = TextEditingController();
  final List<String> _attachedIds = [];
  String _selectedCategory = 'document';
  bool _isSubmitting = false;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _toggleEvidenceId(String id) {
    setState(() {
      if (_attachedIds.contains(id)) {
        _attachedIds.remove(id);
      } else {
        _attachedIds.add(id);
      }
    });
  }

  void _addEvidenceIds(List<String>? ids) {
    if (ids == null || ids.isEmpty) return;
    setState(() {
      for (final id in ids) {
        if (!_attachedIds.contains(id)) {
          _attachedIds.add(id);
        }
      }
    });
  }

  Future<void> _openCamera() async {
    final captured = await context.push<List<String>>(
      '/camera?type=$_selectedCategory',
    );
    if (mounted) {
      _addEvidenceIds(captured);
    }
  }

  Future<void> _openStoragePicker() async {
    final picked = await context.push<List<String>>(
      '/storage/pick?type=$_selectedCategory&slot=Additional+documents',
    );
    if (mounted) {
      _addEvidenceIds(picked);
    }
  }

  Future<void> _submit() async {
    if (_attachedIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one document')),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await ref.read(claimsControllerProvider.notifier).addEvidence(
          widget.claimId,
          List.of(_attachedIds),
          category: _selectedCategory,
          notes: _notesController.text.trim(),
        );

    if (mounted) {
      if (context.canPop()) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final storageAsync = ref.watch(allStorageItemsWithUsageProvider);
    final unusedItems = (storageAsync.valueOrNull ?? const [])
        .where((r) => !r.isUsed)
        .take(6)
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.dr07Title ?? 'Add documents'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.primaryLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n?.dr07InfoBanner ??
                          'Photos you add now are marked added later and '
                              'shown to your adjuster.',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            if (_attachedIds.isNotEmpty) ...[
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final id in _attachedIds)
                    Chip(
                      label: Text(
                        id.length > 12
                            ? '...${id.substring(id.length - 8)}'
                            : id,
                        style: AppTypography.caption,
                      ),
                      deleteIcon: const Icon(Icons.close, size: 16),
                      onDeleted: () => _toggleEvidenceId(id),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _openCamera,
                    icon: const Icon(Icons.camera_alt, size: 16),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _openStoragePicker,
                    icon: const Icon(Icons.folder_open, size: 16),
                    label: const Text('Storage'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            if (unusedItems.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n?.dr07StorageGridTitle ??
                          'Or choose from My storage',
                      style: AppTypography.label,
                    ),
                  ),
                  Text(
                    l10n?.dr07UnusedCount(unusedItems.length) ??
                        '${unusedItems.length} unused',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: unusedItems.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisExtent: 92,
                  mainAxisSpacing: AppSpacing.xs,
                  crossAxisSpacing: AppSpacing.xs,
                ),
                itemBuilder: (context, index) {
                  final rec = unusedItems[index];
                  final selected = _attachedIds.contains(rec.item.id);
                  return _StorageGridTile(
                    key: ValueKey('dr07_grid_${rec.item.id}'),
                    record: rec,
                    selected: selected,
                    onTap: () => _toggleEvidenceId(rec.item.id),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
            ],

            Text(
              l10n?.dr07CategoryQuestion ?? 'What are these?',
              style: AppTypography.label,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _CategoryChip(
                  label:
                      l10n?.dr07CatOtherPapers ?? "Other driver's papers",
                  selected: _selectedCategory == 'other_party',
                  onTap: () =>
                      setState(() => _selectedCategory = 'other_party'),
                ),
                _CategoryChip(
                  label: l10n?.dr07CatDamage ?? 'Damage',
                  selected: _selectedCategory == 'damage',
                  onTap: () => setState(() => _selectedCategory = 'damage'),
                ),
                _CategoryChip(
                  label: l10n?.dr07CatOther ?? 'Other',
                  selected: _selectedCategory == 'document',
                  onTap: () => setState(() => _selectedCategory = 'document'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            AppTextField(
              controller: _notesController,
              label: l10n?.dr07NotesLabel ?? 'Document notes',
              hint: 'e.g. Estimate from garage Sidi Yahia',
              maxLines: 2,
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(AppSpacing.md),
        child: AppButton(
          label: l10n?.dr07SubmitButton ?? 'Send documents',
          isLoading: _isSubmitting,
          onPressed: _submit,
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.ink,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppColors.ink,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
    );
  }
}

class _StorageGridTile extends StatelessWidget {
  const _StorageGridTile({
    required this.record,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final EvidenceItemWithUsage record;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final thumbFile = File(record.item.thumbPath);
    Widget preview;
    if (record.item.imageBytes != null) {
      preview = Image.memory(record.item.imageBytes!, fit: BoxFit.cover);
    } else if (thumbFile.existsSync()) {
      preview = Image.file(thumbFile, fit: BoxFit.cover, cacheWidth: 240);
    } else {
      preview = const ColoredBox(
        color: AppColors.surfaceHover,
        child: Icon(Icons.image_outlined, color: AppColors.textTertiary),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 2.5 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md - 1),
          child: Stack(
            fit: StackFit.expand,
            children: [
              preview,
              PositionedDirectional(
                top: 6,
                end: 6,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : Colors.black38,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: selected
                      ? const Icon(Icons.check, size: 14, color: Colors.white)
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
