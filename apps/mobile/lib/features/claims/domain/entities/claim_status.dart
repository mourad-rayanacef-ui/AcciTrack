enum ClaimStatus {
  submitted('submitted'),
  awaitingReview('awaiting_review'),
  underReview('under_review'),
  requiresInfo('requires_info'),
  approved('approved'),
  rejected('rejected'),
  closed('closed'),
  withdrawn('withdrawn'),
  draft('draft');

  const ClaimStatus(this.value);
  final String value;

  static ClaimStatus fromValue(String value) {
    return ClaimStatus.values.firstWhere(
      (e) => e.value == value,
      orElse: () => ClaimStatus.submitted,
    );
  }
}
