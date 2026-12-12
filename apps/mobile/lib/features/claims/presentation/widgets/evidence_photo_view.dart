import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/repositories/evidence_url_repository.dart';

class ClaimEvidenceStrip extends ConsumerWidget {
  const ClaimEvidenceStrip({
    required this.claimId,
    required this.evidence,
    super.key,
  });

  final String claimId;
  final List<ClaimEvidenceItem> evidence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (evidence.isEmpty) return const SizedBox.shrink();

    final remoteIds = evidence
        .where((e) => !e.isSendingOptimistic && e.localThumbPath == null)
        .map((e) => e.id)
        .toList(growable: false);

    final urlsAsync = remoteIds.isEmpty
        ? const AsyncData<Map<String, EvidenceSignedUrlEntry>>(
            <String, EvidenceSignedUrlEntry>{},
          )
        : ref.watch(
            claimEvidenceUrlsProvider(
              (
                claimId: claimId,
                idsKey: remoteIds.join(','),
              ),
            ),
          );

    final urlsMap =
        urlsAsync.valueOrNull ?? const <String, EvidenceSignedUrlEntry>{};

    return SizedBox(
      height: 86,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: evidence.length,
        separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.xs),
        itemBuilder: (context, index) {
          final item = evidence[index];
          return _EvidenceThumbTile(
            key: ValueKey('dr06_ev_thumb_${item.id}'),
            item: item,
            urls: urlsMap[item.id],
          );
        },
      ),
    );
  }
}

final _evidenceThumbFileProvider = FutureProvider.autoDispose
    .family<File?, ({String id, String thumbUrl})>((ref, args) async {
  final cache = ref.watch(evidenceImageCacheProvider);
  if (args.thumbUrl.isNotEmpty) {
    return cache.getOrFetch(args.id, url: args.thumbUrl, thumb: true);
  }
  return cache.getFile(args.id, thumb: true);
});

class _EvidenceThumbTile extends ConsumerWidget {
  const _EvidenceThumbTile({
    required this.item,
    required this.urls,
    super.key,
  });

  final ClaimEvidenceItem item;
  final EvidenceSignedUrlEntry? urls;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final decodeWidth = (76 * dpr).round().clamp(64, 320);

    final localPath = item.localThumbPath;
    if (localPath != null && File(localPath).existsSync()) {
      return _wrapTile(
        context,
        ref,
        Image.file(
          File(localPath),
          width: 76,
          height: 76,
          fit: BoxFit.cover,
          cacheWidth: decodeWidth,
        ),
        l10n: l10n,
      );
    }

    final fileAsync = ref.watch(
      _evidenceThumbFileProvider(
        (id: item.id, thumbUrl: urls?.thumbUrl ?? ''),
      ),
    );
    return fileAsync.when(
      loading: () => const SkeletonBox(width: 76, height: 76),
      error: (_, __) => _wrapTile(
        context,
        ref,
        _placeholderBox(),
        l10n: l10n,
      ),
      data: (file) {
        if (file == null || !file.existsSync()) {
          return _wrapTile(context, ref, _placeholderBox(), l10n: l10n);
        }
        return _wrapTile(
          context,
          ref,
          Image.file(
            file,
            width: 76,
            height: 76,
            fit: BoxFit.cover,
            cacheWidth: decodeWidth,
          ),
          l10n: l10n,
        );
      },
    );
  }

  Widget _placeholderBox() {
    return Container(
      width: 76,
      height: 76,
      color: AppColors.surfaceHover,
      child: const Icon(
        Icons.image_outlined,
        color: AppColors.textTertiary,
      ),
    );
  }

  Widget _wrapTile(
    BuildContext context,
    WidgetRef ref,
    Widget child, {
    required AppLocalizations? l10n,
  }) {
    return GestureDetector(
      onTap: item.isSendingOptimistic
          ? null
          : () => _openFullViewer(context, ref),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Stack(
          children: [
            SizedBox(width: 76, height: 76, child: child),
            if (item.isSendingOptimistic)
              Positioned.fill(
                child: Container(
                  color: Colors.black45,
                  alignment: Alignment.center,
                  child: const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
              )
            else if (item.addedLater)
              PositionedDirectional(
                bottom: 3,
                start: 3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningDark.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    l10n?.dr06AddedLaterBadge ?? 'Added later',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openFullViewer(BuildContext context, WidgetRef ref) async {
    final cache = ref.read(evidenceImageCacheProvider);
    final url = urls?.url ?? '';
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: const EdgeInsets.all(AppSpacing.md),
        child: FutureBuilder<File?>(
          future: url.isNotEmpty
              ? cache.getOrFetch(item.id, url: url)
              : cache.getFile(item.id),
          builder: (context, snapshot) {
            final file = snapshot.data;
            return Stack(
              alignment: Alignment.center,
              children: [
                if (file != null && file.existsSync())
                  InteractiveViewer(
                    child: Image.file(
                      file,
                      cacheWidth: 1080,
                      fit: BoxFit.contain,
                    ),
                  )
                else if (snapshot.connectionState == ConnectionState.waiting)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: SkeletonBox(width: 240, height: 240),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white70,
                      size: 48,
                    ),
                  ),
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
