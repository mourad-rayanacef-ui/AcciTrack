import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/bootstrap.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/notifications/notification_permission_sheet.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/application/submission_progress_provider.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/presentation/widgets/deadline_strip.dart';
import 'package:mobile/features/claims/presentation/widgets/evidence_slots_view.dart';
import 'package:mobile/features/claims/presentation/widgets/form_field_factory.dart';
import 'package:mobile/features/claims/presentation/widgets/pp02_save_exit_dialog.dart';
import 'package:mobile/features/claims/presentation/widgets/pp05_send_result_dialog.dart';
import 'package:mobile/features/claims/presentation/widgets/review_step_view.dart';
import 'package:mobile/features/claims/presentation/widgets/step_plate_slot_row.dart';
import 'package:mobile/features/security/domain/services/flag_secure_service.dart';
import 'package:mobile/features/storage/application/storage_providers.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

class Pp01ClaimFormSheet extends ConsumerStatefulWidget {
  const Pp01ClaimFormSheet({this.draftId, this.sceneId, super.key});

  final String? draftId;
  final String? sceneId;

  @override
  ConsumerState<Pp01ClaimFormSheet> createState() => _Pp01ClaimFormSheetState();
}

class _Pp01ClaimFormSheetState extends ConsumerState<Pp01ClaimFormSheet>
    with WidgetsBindingObserver {
  ClaimFormController? _controller;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller =
        ref.read(claimFormControllerProvider(widget.draftId).notifier);
    if (widget.sceneId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _controller?.prefillFromSceneSession(widget.sceneId!);
      });
    }
  }

  @override
  void dispose() {
    _controller?.cancelPendingAutosave();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.hidden) {
      unawaited(
        ref
            .read(claimFormControllerProvider(widget.draftId).notifier)
            .flushAutosave(),
      );
    }
  }

  Future<List<String>?> _openStoragePicker(
    BuildContext context,
    String slotName,
    EvidenceType type,
  ) {
    final encodedSlot = Uri.encodeComponent(slotName);
    return context.push<List<String>>(
      '/storage/pick?type=${type.value}&slot=$encodedSlot',
    );
  }

  Future<List<String>?> _openCamera(
    BuildContext context,
    EvidenceType type,
  ) {
    return context.push<List<String>>('/camera?type=${type.value}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final draftId = widget.draftId;
    final state = ref.watch(claimFormControllerProvider(draftId));
    final controller = ref.read(claimFormControllerProvider(draftId).notifier);
    final clock = ref.read(clockProvider);

    ref.listen<ClaimFormState>(
      claimFormControllerProvider(draftId),
      (prev, next) {
        if (!(prev?.submissionSuccess ?? false) && next.submissionSuccess) {
          _showSubmissionResult(context, next);
        }
      },
    );

    final schema = state.schema;
    if (schema == null || state.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n?.pp01Title ?? 'New claim')),
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: const [
            SkeletonLine(width: 180, height: 24),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(width: double.infinity, height: 84),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(width: double.infinity, height: 84),
            SizedBox(height: AppSpacing.md),
            SkeletonBox(width: double.infinity, height: 110),
          ],
        ),
      );
    }

    final rawSections = schema['sections'] as List?;
    final sections = rawSections?.cast<Map<String, dynamic>>() ?? [];
    final totalSteps = sections.isEmpty ? 11 : sections.length;
    final currentSection = sections.firstWhere(
      (s) => s['step'] == state.currentStep,
      orElse: () => sections.first,
    );

    final logger = ref.read(loggerProvider);
    final sectionTitle =
        LocalizedText.fromJson(currentSection['title']).resolve(
      localeCode,
      contextKey: 'section:${currentSection['key']}',
      onFallback: (k, req, fb) => logger.info(
        'Section title fallback',
        {'key': k, 'requested': req, 'fallback': fb},
      ),
    );
    final resolvedSectionTitle =
        sectionTitle.isNotEmpty ? sectionTitle : 'Step ${state.currentStep}';

    final rawItems = currentSection['items'] as List?;
    final items = rawItems?.cast<Map<String, dynamic>>() ?? [];
    final daysLeft = state.deadlineDaysLeft(clock.now());
    final isHitAndRun = state.workingDraft.answers['no_other_vehicle'] == true;
    final missingSlots =
        state.currentStep == 9 ? state.missingRequiredSlotsCount() : 0;
    final evidenceById = state.currentStep == 9
        ? {
            for (final rec
                in ref.watch(allStorageItemsWithUsageProvider).valueOrNull ??
                    const <EvidenceItemWithUsage>[])
              rec.item.id: rec.item,
          }
        : const <String, EvidenceItem>{};

    return FlagSecureScope(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final action = await Pp02SaveExitDialog.show(context);
          if (action == Pp02Action.saveAndExit) {
            await controller.flushAutosave();
            if (context.mounted && !ref.read(appEnvProvider).isProto) {
              await maybeRequestDeadlineNotificationPermission(
                context,
                ref.read(deadlineNotificationServiceProvider),
              );
            }
            if (context.mounted) {
              context.pop();
            }
          } else if (action == Pp02Action.discard) {
            await controller.discardDraft();
            if (context.mounted) {
              context.pop();
            }
          }
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () async {
                final action = await Pp02SaveExitDialog.show(context);
                if (action == Pp02Action.saveAndExit) {
                  await controller.flushAutosave();
                  if (context.mounted && !ref.read(appEnvProvider).isProto) {
                    await maybeRequestDeadlineNotificationPermission(
                      context,
                      ref.read(deadlineNotificationServiceProvider),
                    );
                  }
                  if (context.mounted) {
                    context.pop();
                  }
                } else if (action == Pp02Action.discard) {
                  await controller.discardDraft();
                  if (context.mounted) {
                    context.pop();
                  }
                }
              },
            ),
            title: Column(
              children: [
                Text(
                  l10n?.pp01Title ?? 'New claim',
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  l10n?.pp01StepProgress(state.currentStep, totalSteps) ??
                      'Step ${state.currentStep} of $totalSteps · '
                          'Saved on this device',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            centerTitle: true,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(6),
              child: _buildProgressBar(state.currentStep, totalSteps),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      if (daysLeft != null) ...[
                        DeadlineStrip(daysLeft: daysLeft),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (state.migrationWarnings.isNotEmpty ||
                          state.newRequiredFields.isNotEmpty) ...[
                        _MigrationBanner(
                          warningsCount: state.migrationWarnings.length,
                          newRequiredCount: state.newRequiredFields.length,
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      Text(resolvedSectionTitle, style: AppTypography.h2),
                      const SizedBox(height: AppSpacing.md),

                      if (state.currentStep == 9)
                        EvidenceSlotsView(
                          draft: state.workingDraft,
                          schema: schema,
                          evidenceItemsById: evidenceById,
                          errors: state.validationErrors,
                          onAddEvidence: controller.addEvidence,
                          onRemoveEvidence: controller.removeEvidence,
                          onPickStorage: _openStoragePicker,
                          onCameraTap: (ctx, _, type) => _openCamera(ctx, type),
                        )
                      else if (state.currentStep == 11)
                        ReviewStepView(
                          draft: state.workingDraft,
                          errors: state.validationErrors,
                          declarationText: ref
                              .watch(remoteConfigProvider)
                              .claimDeclarationText,
                          onEditStep: controller.goToStep,
                          onDeclarationChanged: (val) =>
                              controller.setDeclaration(accepted: val),
                          onSignatureChanged: controller.setSignatureData,
                        )
                      else ...[
                        for (final item in items)
                          if (controller.isItemVisible(item)) ...[
                            if (item['type'] == 'photoSlot' ||
                                item['type'] == 'documentSlot')
                              _buildInlineSlotRow(
                                context: context,
                                item: item,
                                localeCode: localeCode,
                                state: state,
                                controller: controller,
                              )
                            else
                              FormFieldFactory.buildField(
                                context: context,
                                ref: ref,
                                item: item,
                                currentValue: item['type'] == 'group'
                                    ? state.workingDraft.groups[item['key']]
                                    : state.workingDraft.answers[item['key']],
                                errorMessage:
                                    state.validationErrors[item['key']] ??
                                        (state.newRequiredFields
                                                .contains(item['key'])
                                            ? 'New required field'
                                            : null),
                                allErrors: state.validationErrors,
                                onAnswerChanged: controller.setAnswer,
                                onAddGroupEntry: () {
                                  final gk = item['key'] as String?;
                                  if (gk != null) controller.addGroupEntry(gk);
                                },
                                onGroupEntryChanged: (idx, subKey, val) {
                                  final gk = item['key'] as String?;
                                  if (gk != null) {
                                    controller.updateGroupEntryField(
                                      gk,
                                      idx,
                                      subKey,
                                      val,
                                    );
                                  }
                                },
                                onRemoveGroupEntry: (idx) {
                                  final gk = item['key'] as String?;
                                  if (gk != null) {
                                    controller.removeGroupEntry(gk, idx);
                                  }
                                },
                              ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                        if (state.currentStep == 4 && isHitAndRun)
                          _HitAndRunNotice(
                            message: l10n?.pp01HitAndRunNote ??
                                'Hit-and-run selected: other vehicle details '
                                    'and papers are skipped.',
                          ),
                        if (state.currentStep == 10)
                          _NotesReassuranceCard(
                            reassuranceText: l10n?.pp01Step10Reassurance ??
                                'Your notes are shown to your adjuster '
                                    'exactly as you type them. We do not add '
                                    'or change anything.',
                            optionalText: l10n?.pp01Step10Optional ??
                                'Optional. You can leave this empty.',
                          ),
                      ],
                    ],
                  ),
                ),

                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (state.currentStep == 9 && missingSlots > 0) ...[
                        Text(
                          l10n?.pp01Step9MissingCount(missingSlots) ??
                              '$missingSlots required items are missing.',
                          key: const ValueKey('pp01_step9_missing_hint'),
                          style: AppTypography.caption.copyWith(
                            color: AppColors.warningDark,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      Row(
                        children: [
                          if (state.currentStep > 1) ...[
                            Expanded(
                              child: AppButton(
                                label: l10n?.pp01Back ?? 'Back',
                                variant: AppButtonVariant.outlined,
                                onPressed: controller.previousStep,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                          ],
                          Expanded(
                            flex: state.currentStep == 1 ? 1 : 2,
                            child: AppButton(
                              label: state.currentStep == 11
                                  ? (l10n?.pp01SendClaim ?? 'Send claim')
                                  : (l10n?.pp01Next ?? 'Next'),
                              isLoading: state.isSubmitting,
                              onPressed: state.isSubmitting
                                  ? null
                                  : state.currentStep == 11
                                      ? controller.submitClaim
                                      : (state.currentStep == 9 &&
                                              missingSlots > 0)
                                          ? null
                                          : controller.nextStep,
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
        ),
      ),
    );
  }

  Widget _buildInlineSlotRow({
    required BuildContext context,
    required Map<String, dynamic> item,
    required String localeCode,
    required ClaimFormState state,
    required ClaimFormController controller,
  }) {
    final slotKey = item['key']?.toString() ?? '';
    final slotTitle = LocalizedText.fromJson(item['label']).resolve(localeCode);
    final min = (item['min'] as num?)?.toInt() ?? 0;
    final max = (item['max'] as num?)?.toInt() ?? 1;
    final rawType = item['evidenceType']?.toString() ?? 'document';
    final evidenceType = EvidenceType.values.firstWhere(
      (t) => t.value == rawType,
      orElse: () => EvidenceType.document,
    );
    final attachedIds = state.workingDraft.evidenceSlots[slotKey] ?? const [];

    return StepSlotRow(
      slotKey: slotKey,
      title: slotTitle.isNotEmpty ? slotTitle : slotKey,
      attachedIds: attachedIds,
      min: min,
      max: max,
      errorMessage: state.validationErrors[slotKey],
      onRemoveEvidence: (id) => controller.removeEvidence(slotKey, id),
      onCameraTap: () async {
        final captured = await _openCamera(context, evidenceType);
        if (captured != null) {
          for (final id in captured) {
            await controller.addEvidence(slotKey, id);
          }
        }
      },
      onPickStorageTap: () async {
        final picked = await _openStoragePicker(
          context,
          slotTitle,
          evidenceType,
        );
        if (picked != null) {
          for (final id in picked) {
            await controller.addEvidence(slotKey, id);
          }
        }
      },
    );
  }

  Widget _buildProgressBar(int currentStep, int totalSteps) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          for (var i = 1; i <= totalSteps; i++) ...[
            if (i > 1) const SizedBox(width: 3),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color:
                      i <= currentStep ? AppColors.primary : AppColors.border,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showSubmissionResult(BuildContext context, ClaimFormState state) {
    Pp05SendResultDialog.show(
      context,
      claimNumber: state.submittedClaimNumber ?? 'ACC-2026',
      draftId:
          state.submittedClaimNumber != null ? null : state.submittedDraftId,
      isQueuedOffline: state.submittedOffline,
    ).then((_) {
      if (context.mounted) {
        ref.invalidate(claimsControllerProvider);
        ref.invalidate(queuedSubmissionsProvider);
        ref.invalidate(localDraftSummariesProvider);
        context.go('/claims');
      }
    });
  }
}

class _MigrationBanner extends StatelessWidget {
  const _MigrationBanner({
    required this.warningsCount,
    required this.newRequiredCount,
  });

  final int warningsCount;
  final int newRequiredCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('pp01_migration_banner'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.warningSurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline,
            size: 18,
            color: AppColors.warningDark,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Form updated ($warningsCount changed, '
              '$newRequiredCount new required).',
              style: AppTypography.caption.copyWith(
                color: AppColors.warningDark,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HitAndRunNotice extends StatelessWidget {
  const _HitAndRunNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('pp01_hit_and_run_note'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotesReassuranceCard extends StatelessWidget {
  const _NotesReassuranceCard({
    required this.reassuranceText,
    required this.optionalText,
  });

  final String reassuranceText;
  final String optionalText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const ValueKey('pp01_step10_reassurance'),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  reassuranceText,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          optionalText,
          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
