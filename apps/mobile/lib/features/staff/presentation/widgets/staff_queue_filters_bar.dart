import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/reference/domain/entities/branch.dart';
import 'package:mobile/features/staff/domain/entities/staff_queue_models.dart';

class StaffQueueFiltersBar extends StatelessWidget {
  const StaffQueueFiltersBar({
    required this.searchController,
    required this.activeTab,
    required this.counts,
    required this.filter,
    required this.branches,
    required this.onSearchChanged,
    required this.onTabChanged,
    required this.onPickStatus,
    required this.onPickDateRange,
    required this.onPickBranch,
    required this.onClearFilters,
    super.key,
  });

  final TextEditingController searchController;
  final StaffQueueTab activeTab;
  final StaffQueueCounts counts;
  final StaffQueueFilter filter;
  final List<Branch> branches;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<StaffQueueTab> onTabChanged;
  final VoidCallback onPickStatus;
  final VoidCallback onPickDateRange;
  final VoidCallback onPickBranch;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selectedBranchName = branches
        .where((b) => b.id == filter.branchId)
        .map((b) => b.name)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: searchController,
          onChanged: onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l10n?.ad01SearchHint ?? 'Claim number or plate',
            prefixIcon: const Icon(Icons.search, color: AppColors.textMuted),
            suffixIcon: filter.searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      searchController.clear();
                      onSearchChanged('');
                    },
                  )
                : null,
            filled: true,
            fillColor: AppColors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            border: const OutlineInputBorder(
              borderRadius: AppRadius.borderLg,
              borderSide: BorderSide(color: AppColors.border),
            ),
            enabledBorder: const OutlineInputBorder(
              borderRadius: AppRadius.borderLg,
              borderSide: BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: AppRadius.borderLg,
          ),
          child: Row(
            children: [
              _SegmentTab(
                label: l10n?.ad01TabNew(counts.newCount) ??
                    'New · ${counts.newCount}',
                selected: activeTab == StaffQueueTab.newest,
                onTap: () => onTabChanged(StaffQueueTab.newest),
              ),
              _SegmentTab(
                label: l10n?.ad01TabMine(counts.mineCount) ??
                    'Mine · ${counts.mineCount}',
                selected: activeTab == StaffQueueTab.mine,
                onTap: () => onTabChanged(StaffQueueTab.mine),
              ),
              _SegmentTab(
                label: l10n?.ad01TabAll(counts.allCount) ??
                    'All · ${counts.allCount}',
                selected: activeTab == StaffQueueTab.all,
                onTap: () => onTabChanged(StaffQueueTab.all),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterChipButton(
                label: filter.status != null
                    ? _statusLabel(filter.status!, l10n)
                    : (l10n?.ad01FilterStatus ?? 'Status'),
                active: filter.status != null,
                onTap: onPickStatus,
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipButton(
                label: filter.fromDate != null
                    ? '${filter.fromDate!.day}/${filter.fromDate!.month}'
                    : (l10n?.ad01FilterDate ?? 'Date'),
                active: filter.fromDate != null,
                onTap: onPickDateRange,
              ),
              const SizedBox(width: AppSpacing.xs),
              _FilterChipButton(
                label: selectedBranchName ??
                    (l10n?.ad01FilterBranch ?? 'Branch'),
                active: filter.branchId != null,
                onTap: onPickBranch,
              ),
              if (filter.hasActiveFilters) ...[
                const SizedBox(width: AppSpacing.xs),
                TextButton(
                  onPressed: onClearFilters,
                  child: Text(l10n?.ad01ClearFilters ?? 'Clear'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _statusLabel(ClaimStatus s, AppLocalizations? l10n) {
    return switch (s) {
      ClaimStatus.awaitingReview => l10n?.ad01StatusNew ?? 'New',
      ClaimStatus.underReview => l10n?.ad01StatusInReview ?? 'In review',
      ClaimStatus.requiresInfo =>
        l10n?.ad01StatusInfoRequested ?? 'Information requested',
      ClaimStatus.approved => l10n?.ad01StatusApproved ?? 'Approved',
      ClaimStatus.rejected => l10n?.ad01StatusRejected ?? 'Rejected',
      ClaimStatus.closed => l10n?.ad01StatusClosed ?? 'Closed',
      _ => s.value,
    };
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.borderMd,
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: AppRadius.borderMd,
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x110F2A4A),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTypography.label.copyWith(
              fontSize: 13,
              color: selected ? AppColors.ink : AppColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      backgroundColor: active ? AppColors.blueLight : AppColors.surface,
      side: BorderSide(color: active ? AppColors.blue : AppColors.border),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: active ? AppColors.blue : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: 2),
          Icon(
            Icons.keyboard_arrow_down,
            size: 16,
            color: active ? AppColors.blue : AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
