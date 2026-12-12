import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';

class Dr08InfoRequestScreen extends ConsumerStatefulWidget {
  const Dr08InfoRequestScreen({required this.claimId, super.key});

  final String claimId;

  @override
  ConsumerState<Dr08InfoRequestScreen> createState() =>
      _Dr08InfoRequestScreenState();
}

class _Dr08InfoRequestScreenState
    extends ConsumerState<Dr08InfoRequestScreen> {
  final _replyController = TextEditingController();
  final List<String> _photoIds = [];
  bool _isSubmitting = false;

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  void _addPhoto(String id) {
    setState(() => _photoIds.add(id));
  }

  void _removePhoto(String id) {
    setState(() => _photoIds.remove(id));
  }

  Future<void> _sendReply() async {
    final text = _replyController.text.trim();
    if (text.isEmpty && _photoIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a response or attach a photo'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    await ref.read(claimsControllerProvider.notifier).respondToInfoRequest(
          widget.claimId,
          text: text,
          photoIds: _photoIds,
        );
    ref.invalidate(claimByIdProvider(widget.claimId));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Response submitted to adjuster')),
      );
      if (context.canPop()) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final claimAsync = ref.watch(claimByIdProvider(widget.claimId));
    final infoRequest = claimAsync.valueOrNull?.infoRequest;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.dr08Title ?? 'Information request'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [

            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.warningSurface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.warningLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.help_outline,
                        color: AppColors.warning,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        l10n?.dr08AdjusterMessageTitle ?? "Adjuster's request",
                        style: AppTypography.label.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.warningDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    infoRequest?.message ??
                        'Please provide a clearer photo of the damage on the '
                        'rear bumper and state whether any third party was '
                        'involved.',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            AppTextField(
              controller: _replyController,
              label: l10n?.dr08YourReplyLabel ?? 'Your response',
              hint: 'Type your explanation here...',
              maxLines: 4,
            ),
            const SizedBox(height: AppSpacing.md),

            Text('Attach photos (optional)', style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),

            if (_photoIds.isNotEmpty) ...[
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final id in _photoIds)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHover,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo, size: 16),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            id.length > 12
                                ? '...${id.substring(id.length - 8)}'
                                : id,
                            style: AppTypography.caption,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          GestureDetector(
                            onTap: () => _removePhoto(id),
                            child: const Icon(Icons.close, size: 16),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
            ],

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final now = DateTime.now().millisecondsSinceEpoch;
                      _addPhoto('evi_cam_$now');
                    },
                    icon: const Icon(Icons.camera_alt, size: 16),
                    label: const Text('Camera'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final now = DateTime.now().millisecondsSinceEpoch;
                      _addPhoto('evi_sto_$now');
                    },
                    icon: const Icon(Icons.folder_open, size: 16),
                    label: const Text('Storage'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            AppButton(
              label: l10n?.dr08SendReplyButton ?? 'Send response',
              isLoading: _isSubmitting,
              onPressed: _sendReply,
            ),
          ],
        ),
      ),
    );
  }
}
