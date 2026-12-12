import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/status_chip.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';

abstract final class StaffFormatters {
  static (String label, StatusChipType type) statusBadge(
    ClaimSummary claim,
    AppLocalizations? l10n,
  ) {
    if (claim.status == ClaimStatus.underReview &&
        claim.infoRequest?.status == 'answered') {
      return (
        l10n?.ad01StatusAnswerReceived ?? 'Answer received',
        StatusChipType.success,
      );
    }
    return switch (claim.status) {
      ClaimStatus.submitted || ClaimStatus.awaitingReview => (
          l10n?.ad01StatusNew ?? 'New',
          StatusChipType.info,
        ),
      ClaimStatus.underReview => (
          l10n?.ad01StatusInReview ?? 'In review',
          StatusChipType.neutral,
        ),
      ClaimStatus.requiresInfo => (
          l10n?.ad01StatusInfoRequested ?? 'Information requested',
          StatusChipType.warning,
        ),
      ClaimStatus.approved => (
          l10n?.ad01StatusApproved ?? 'Approved',
          StatusChipType.success,
        ),
      ClaimStatus.rejected => (
          l10n?.ad01StatusRejected ?? 'Rejected',
          StatusChipType.error,
        ),
      ClaimStatus.closed => (
          l10n?.ad01StatusClosed ?? 'Closed',
          StatusChipType.neutral,
        ),
      ClaimStatus.withdrawn => (
          l10n?.ad01StatusWithdrawn ?? 'Withdrawn',
          StatusChipType.neutral,
        ),
      ClaimStatus.draft => ('Draft', StatusChipType.neutral),
    };
  }

  static String relativeAgo(DateTime when, DateTime now) {
    final diff = now.difference(when);
    if (diff.inMinutes < 1) return '1 min ago';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} h ago';
    return '${diff.inDays} d ago';
  }

  static String formatTimeHm(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  static String formatShortDateTime(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final mon = months[(dt.month - 1).clamp(0, 11)];
    return '${dt.day} $mon ${dt.year} · ${formatTimeHm(dt)}';
  }

  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    }
    final km = meters / 1000.0;
    return '${km.toStringAsFixed(1)} km';
  }
}
