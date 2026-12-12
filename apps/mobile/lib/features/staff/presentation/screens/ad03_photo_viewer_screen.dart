import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/utils/geo.dart';
import 'package:mobile/core/widgets/error_view.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/repositories/evidence_url_repository.dart';
import 'package:mobile/features/staff/application/staff_providers.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_evidence_grid.dart';
import 'package:mobile/features/staff/presentation/widgets/staff_formatters.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

final _staffFullImageFileProvider = FutureProvider.autoDispose
    .family<File?, ({String id, String url})>((ref, args) async {
  final cache = ref.watch(evidenceImageCacheProvider);
  if (args.url.isNotEmpty) {
    return cache.getOrFetch(args.id, url: args.url);
  }
  return cache.getFile(args.id);
});

class Ad03PhotoViewerScreen extends ConsumerStatefulWidget {
  const Ad03PhotoViewerScreen({
    required this.claimId,
    required this.initialEvidenceId,
    this.readOnly = false,
    super.key,
  });

  final String claimId;
  final String initialEvidenceId;
  final bool readOnly;

  @override
  ConsumerState<Ad03PhotoViewerScreen> createState() =>
      _Ad03PhotoViewerScreenState();
}

class _Ad03PhotoViewerScreenState extends ConsumerState<Ad03PhotoViewerScreen> {
  PageController? _pageController;
  int _currentIndex = 0;
  bool _initialized = false;

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  void _ensureController(List<ClaimEvidenceItem> evidence) {
    if (_initialized) return;
    _initialized = true;
    final found = evidence.indexWhere((e) => e.id == widget.initialEvidenceId);
    _currentIndex = found >= 0 ? found : 0;
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final effectiveReadOnly =
        widget.readOnly || ref.watch(staffIsReadOnlyProvider);
    final isBusy = ref.watch(staffActionBusyProvider);
    final bundleAsync = ref.watch(staffCaseReviewProvider(widget.claimId));

    return bundleAsync.when(
      loading: () => const Scaffold(
        backgroundColor: AppColors.ink,
        body: Center(child: SkeletonBox(width: 240, height: 240)),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: AppColors.ink,
        appBar: AppBar(backgroundColor: Colors.transparent),
        body: ErrorView(
          error: err,
          onRetry: () =>
              ref.invalidate(staffCaseReviewProvider(widget.claimId)),
        ),
      ),
      data: (bundle) {
        final evidence = bundle.evidence;
        if (evidence.isEmpty) {
          return Scaffold(
            backgroundColor: AppColors.ink,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              foregroundColor: Colors.white,
            ),
            body: Center(
              child: Text(
                l10n?.emptyStateDefaultTitle ?? 'No photos',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          );
        }

        _ensureController(evidence);
        final current = evidence[_currentIndex.clamp(0, evidence.length - 1)];
        final ids = evidence.map((e) => e.id).toList(growable: false);
        final urlsAsync = ref.watch(
          staffEvidenceUrlsProvider(
            (claimId: widget.claimId, idsKey: ids.join(',')),
          ),
        );
        final urlsMap =
            urlsAsync.valueOrNull ?? const <String, EvidenceSignedUrlEntry>{};

        return Scaffold(
          backgroundColor: const Color(0xFF0B1220),
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            title: Column(
              children: [
                Text(
                  l10n?.ad03PhotoCounter(
                        current.type,
                        _currentIndex + 1,
                        evidence.length,
                      ) ??
                      '${current.type} · ${_currentIndex + 1} '
                          'of ${evidence.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  bundle.claim.claimNumber,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: evidence.length,
                    onPageChanged: (idx) => setState(() => _currentIndex = idx),
                    itemBuilder: (context, idx) {
                      final ev = evidence[idx];
                      final url = urlsMap[ev.id]?.url ?? '';
                      return _ZoomablePhotoPage(
                        evidenceId: ev.id,
                        url: url,
                      );
                    },
                  ),
                ),
                SizedBox(
                  height: 60,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: evidence.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.xs),
                    itemBuilder: (context, idx) {
                      final selected = idx == _currentIndex;
                      final ev = evidence[idx];
                      final thumbUrl = urlsMap[ev.id]?.thumbUrl ?? '';
                      return _ThumbStripItem(
                        evidenceId: ev.id,
                        thumbUrl: thumbUrl,
                        index: idx,
                        selected: selected,
                        onTap: () {
                          _pageController?.animateToPage(
                            idx,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOut,
                          );
                        },
                      );
                    },
                  ),
                ),
                _MetadataPanel(
                  claim: bundle.claim,
                  evidence: current,
                  answers: bundle.answers,
                ),
                if (!effectiveReadOnly)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      0,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isBusy
                                ? null
                                : () => _submitPlateCheck('mismatch'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white30),
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.button,
                              ),
                            ),
                            child: Text(
                              l10n?.ad03ButtonDoesNotMatch ?? 'Does not match',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: isBusy
                                ? null
                                : () => _submitPlateCheck('match'),
                            icon: const Icon(Icons.check, size: 18),
                            label: Text(
                              l10n?.ad03ButtonPlateMatches ?? 'Plate matches',
                            ),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                              backgroundColor: AppColors.success,
                              foregroundColor: Colors.white,
                              shape: const RoundedRectangleBorder(
                                borderRadius: AppRadius.button,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submitPlateCheck(String result) async {
    ref.read(staffActionBusyProvider.notifier).state = true;
    final res = await ref
        .read(staffDecisionControllerProvider)
        .setPlateCheck(claimId: widget.claimId, result: result);
    if (!mounted) return;
    ref.read(staffActionBusyProvider.notifier).state = false;
    if (res is Ok<PlateCheckResult>) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result == 'match'
                ? (l10n?.ad02PlateMatchedBadge ?? 'Plate matches')
                : (l10n?.ad02PlateMismatchedBadge ?? 'Plate does not match'),
          ),
        ),
      );
    }
  }
}

class _ThumbStripItem extends ConsumerWidget {
  const _ThumbStripItem({
    required this.evidenceId,
    required this.thumbUrl,
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final String evidenceId;
  final String thumbUrl;
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fileAsync = thumbUrl.isEmpty
        ? const AsyncData<File?>(null)
        : ref.watch(
            staffThumbFileProvider((id: evidenceId, thumbUrl: thumbUrl)),
          );
    final file = fileAsync.valueOrNull;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: AppRadius.borderSm,
          border: Border.all(
            color: selected ? Colors.white : Colors.white24,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        child: file != null && file.existsSync()
            ? Image.file(
                file,
                width: 48,
                height: 48,
                fit: BoxFit.cover,
                cacheWidth: 120,
              )
            : Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

class _ZoomablePhotoPage extends ConsumerWidget {
  const _ZoomablePhotoPage({
    required this.evidenceId,
    required this.url,
  });

  final String evidenceId;
  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fileAsync = url.isEmpty
        ? const AsyncData<File?>(null)
        : ref.watch(_staffFullImageFileProvider((id: evidenceId, url: url)));
    final file = fileAsync.valueOrNull;

    if (file == null || !file.existsSync()) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: ClipRRect(
        borderRadius: AppRadius.borderLg,
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: Image.file(file, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class _MetadataPanel extends StatelessWidget {
  const _MetadataPanel({
    required this.claim,
    required this.evidence,
    required this.answers,
  });

  final ClaimSummary claim;
  final ClaimEvidenceItem evidence;
  final ClaimAnswersBundle? answers;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final gps = evidence.gps;
    final acc = gps?['accuracyM'];
    final accText = acc != null ? ' · ±${acc.round()} m' : '';
    final gpsText = gps == null
        ? (l10n?.ad03GpsUnavailable ?? 'Unavailable')
        : '${gps['lat']?.toStringAsFixed(4)}, '
            '${gps['lng']?.toStringAsFixed(4)}$accText';

    final distanceStr = _computeDistanceText(gps, answers);
    final timingTag = evidence.addedLater
        ? (l10n?.ad01BadgeAddedLater ?? 'Added later')
        : (l10n?.ad02TakenAtClaimTime ?? 'Taken at claim time');

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: const Color(0xFF161F30),
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          _MetaRow(
            label: l10n?.ad03TakenLabel ?? 'Taken',
            value: '${StaffFormatters.formatShortDateTime(evidence.capturedAt)}'
                ' · $timingTag',
          ),
          const SizedBox(height: 6),
          _MetaRow(
            label: l10n?.ad03UploadedLabel ?? 'Server upload',
            value: StaffFormatters.formatShortDateTime(evidence.uploadedAt),
          ),
          const SizedBox(height: 6),
          _MetaRow(
            label: l10n?.ad03GpsLabel ?? 'GPS',
            value: gpsText,
          ),
          if (distanceStr != null) ...[
            const SizedBox(height: 6),
            _MetaRow(
              label: l10n?.ad03DeclaredPlaceLabel ?? 'Declared place',
              value: l10n?.ad03DistanceFromPhoto(distanceStr) ??
                  '$distanceStr from the photo',
              highlightGreen: true,
            ),
          ],
          if (evidence.integrityStatus == 'mismatch') ...[
            const SizedBox(height: 6),
            _MetaRow(
              label: 'Integrity',
              value: l10n?.ad02IntegrityMismatch ?? 'Hash mismatch',
              highlightError: true,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text(
                l10n?.ad03RegisteredPlateLabel ?? 'Registered plate',
                style: const TextStyle(color: Colors.white60, fontSize: 12),
              ),
              const Spacer(),
              PlateBadge(
                plateNumber:
                    VehicleValidators.formatPlateForDisplay(claim.plateKey),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _computeDistanceText(
    Map<String, double>? photoGps,
    ClaimAnswersBundle? bundle,
  ) {
    if (photoGps == null || bundle == null) return null;
    final photoLat = photoGps['lat'];
    final photoLng = photoGps['lng'];
    if (photoLat == null || photoLng == null) return null;

    final rawLoc = bundle.answers['accident_location'];
    if (rawLoc is! Map) return null;
    final declLat = (rawLoc['lat'] as num?)?.toDouble();
    final declLng = (rawLoc['lng'] as num?)?.toDouble();
    if (declLat == null || declLng == null) return null;

    final meters = GeoUtils.haversineDistanceMeters(
      lat1: photoLat,
      lng1: photoLng,
      lat2: declLat,
      lng2: declLng,
    );
    return StaffFormatters.formatDistance(meters);
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.label,
    required this.value,
    this.highlightGreen = false,
    this.highlightError = false,
  });

  final String label;
  final String value;
  final bool highlightGreen;
  final bool highlightError;

  @override
  Widget build(BuildContext context) {
    final valueColor = highlightError
        ? AppColors.errorBorder
        : (highlightGreen ? AppColors.successBorder : Colors.white);
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 12),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: valueColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
