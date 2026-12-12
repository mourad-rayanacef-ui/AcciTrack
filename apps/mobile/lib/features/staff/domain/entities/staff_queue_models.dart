import 'package:equatable/equatable.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';

enum StaffQueueTab {
  newest,
  mine,
  all,
}

final class StaffQueueFilter extends Equatable {
  const StaffQueueFilter({
    this.searchQuery = '',
    this.status,
    this.branchId,
    this.fromDate,
    this.toDate,
  });

  final String searchQuery;
  final ClaimStatus? status;
  final String? branchId;
  final DateTime? fromDate;
  final DateTime? toDate;

  bool get hasActiveFilters =>
      status != null ||
      (branchId != null && branchId!.isNotEmpty) ||
      fromDate != null ||
      toDate != null;

  StaffQueueFilter copyWith({
    String? searchQuery,
    ClaimStatus? status,
    bool clearStatus = false,
    String? branchId,
    bool clearBranchId = false,
    DateTime? fromDate,
    DateTime? toDate,
    bool clearDateRange = false,
  }) {
    return StaffQueueFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      status: clearStatus ? null : (status ?? this.status),
      branchId: clearBranchId ? null : (branchId ?? this.branchId),
      fromDate: clearDateRange ? null : (fromDate ?? this.fromDate),
      toDate: clearDateRange ? null : (toDate ?? this.toDate),
    );
  }

  @override
  List<Object?> get props => [searchQuery, status, branchId, fromDate, toDate];
}

final class StaffQueueCounts extends Equatable {
  const StaffQueueCounts({
    this.newCount = 0,
    this.mineCount = 0,
    this.allCount = 0,
  });

  final int newCount;
  final int mineCount;
  final int allCount;

  @override
  List<Object?> get props => [newCount, mineCount, allCount];
}

final class StaffQueuePage extends Equatable {
  const StaffQueuePage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
    this.isFromCache = false,
  });

  final List<ClaimSummary> items;
  final bool hasMore;
  final Object? nextCursor;
  final bool isFromCache;

  @override
  List<Object?> get props => [items, hasMore, nextCursor, isFromCache];
}

enum InfoRequestItemType {
  text('text'),
  photo('photo');

  const InfoRequestItemType(this.value);
  final String value;
}

final class InfoRequestItemInput extends Equatable {
  const InfoRequestItemInput({
    required this.type,
    required this.label,
  });

  final InfoRequestItemType type;
  final String label;

  @override
  List<Object?> get props => [type, label];
}

final class ApproveVisitInput extends Equatable {
  const ApproveVisitInput({
    required this.branchId,
    required this.windowStart,
    required this.windowEnd,
    required this.documents,
    this.instructions,
    this.approvedAmountDzd,
  });

  final String branchId;
  final DateTime windowStart;
  final DateTime windowEnd;
  final List<String> documents;
  final String? instructions;
  final int? approvedAmountDzd;

  @override
  List<Object?> get props => [
        branchId,
        windowStart,
        windowEnd,
        documents,
        instructions,
        approvedAmountDzd,
      ];
}
