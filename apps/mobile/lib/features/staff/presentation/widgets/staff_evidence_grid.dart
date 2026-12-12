import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/repositories/evidence_url_repository.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_formatters.dart';

final staffThumbFileProvider = FutureProvider.autoDispose
    .family<File?, ({String id, String thumbUrl})>((ref, args) async {
  final cache = ref.watch(evidenceImageCacheProvider);
  if (args.thumbUrl.isNotEmpty) {
    return cache.getOrFetch(args.id, url: args.thumbUrl, thumb: true);
  }
  return cache.getFile(args.id, thumb: true);
});

class StaffEvidenceGridCard extends ConsumerWidget {
  const StaffEvidenceGridCard({
    required this.claimId,
    required this.evidence,
    required this.onOpenPhoto,
    super.key,
  });

  final String claimId;
  final List<ClaimEvidenceItem> evidence;
  final ValueChanged<ClaimEvidenceItem> onOpenPhoto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ids = evidence.map((e) => e.id).toList(growable: false);
    final urlsAsync = ids.isEmpty
        ? const AsyncData<Map<String, EvidenceSignedUrlEntry>>(
            <String, EvidenceSignedUrlEntry>{},
          )
        : ref.watch(
            staffEvidenceUrlsProvider(
              (claimId: claimId, idsKey: ids.join(',')),
            ),
          );
    final urlsMap =
        urlsAsync.valueOrNull ?? const <String, EvidenceSignedUrlEntry>{};

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n?.ad02PhotosTitle(evidence.length) ??
                      'Photos · ${evidence.length}',
                  style: AppTypography.h3,
                ),
              ),
              if (evidence.isNotEmpty)
                TextButton(
                  onPressed: () => onOpenPhoto(evidence.first),
                  child: Text(l10n?.ad02ViewAll ?? 'View all'),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (evidence.isEmpty)
            Text(
              l10n?.emptyStateDefaultTitle ?? 'No photos',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            )
          else
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: evidence.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final item = evidence[index];
                  return _StaffEvidenceTile(
                    item: item,
                    urls: urlsMap[item.id],
                    onTap: () => onOpenPhoto(item),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _StaffEvidenceTile extends ConsumerWidget {
  const _StaffEvidenceTile({
    required this.item,
    required this.urls,
    required this.onTap,
  });

  final ClaimEvidenceItem item;
  final EvidenceSignedUrlEntry? urls;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final thumbUrl = urls?.thumbUrl ?? '';
    final fileAsync = thumbUrl.isEmpty
        ? const AsyncData<File?>(null)
        : ref.watch(staffThumbFileProvider((id: item.id, thumbUrl: thumbUrl)));
    final file = fileAsync.valueOrNull;
    final hasMismatch = item.integrityStatus == 'mismatch';

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.borderMd,
      child: SizedBox(
        width: 96,
        height: 112,
        child: ClipRRect(
          borderRadius: AppRadius.borderMd,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (file != null && file.existsSync())
                Image.file(file, fit: BoxFit.cover, cacheWidth: 240)
              else if (thumbUrl.isEmpty && urls == null)
                const SkeletonBox(width: 96, height: 112)
              else
                const ColoredBox(
                  color: AppColors.ink,
                  child: Icon(
                    Icons.photo_outlined,
                    color: AppColors.textMuted,
                  ),
                ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.1),
                        Colors.black.withValues(alpha: 0.65),
                      ],
                    ),
                  ),
                ),
              ),
              PositionedDirectional(
                top: 6,
                start: 6,
                end: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (item.addedLater)
                      _BadgePill(
                        label: l10n?.ad01BadgeAddedLater ?? 'Added later',
                        bg: AppColors.warningBg,
                        fg: AppColors.warning,
                      )
                    else
                      _BadgePill(
                        label: l10n?.ad02TakenAtClaimTime ??
                            'Taken at claim time',
                        bg: Colors.black54,
                        fg: Colors.white,
                      ),
                    if (hasMismatch) ...[
                      const SizedBox(height: 4),
                      _BadgePill(
                        label: l10n?.ad02IntegrityMismatch ?? 'Hash mismatch',
                        bg: AppColors.error,
                        fg: Colors.white,
                      ),
                    ],
                  ],
                ),
              ),
              PositionedDirectional(
                bottom: 6,
                start: 6,
                end: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.type,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      StaffFormatters.formatTimeHm(item.capturedAt),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  const _BadgePill({
    required this.label,
    required this.bg,
    required this.fg,
  });

  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.badge,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
