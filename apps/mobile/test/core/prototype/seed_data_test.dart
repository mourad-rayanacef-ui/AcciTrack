import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/prototype/seed_data.dart';
import 'package:mobile/core/utils/placeholder_image.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';

void main() {
  group('SeedData & PrototypeRegistry', () {
    test('seeds 2 vehicles in registry', () {
      final seed = SeedData();
      expect(seed.vehicleRegistry.keys.length, 2);
      expect(seed.vehicleRegistry.containsKey('primary'), isTrue);
      expect(seed.vehicleRegistry.containsKey('secondary'), isTrue);

      final v1 = seed.vehicleRegistry.spawn('primary');
      expect(v1.plate, '12345 116 16');
      expect(v1.isPrimary, isTrue);

      final v2 = seed.vehicleRegistry.spawn('secondary');
      expect(v2.plate, '04567-119-16');
      expect(v2.isPrimary, isFalse);
    });

    test('spawns claims from base prototype with tweaks', () {
      final seed = SeedData();
      expect(seed.claimRegistry.containsKey('base'), isTrue);
      expect(seed.claimRegistry.containsKey('info_requested'), isTrue);
      expect(seed.claimRegistry.containsKey('approved'), isTrue);
      expect(seed.claimRegistry.containsKey('under_review'), isTrue);
      expect(seed.claimRegistry.containsKey('draft'), isTrue);

      final infoClaim = seed.claimRegistry.spawn('info_requested');
      expect(infoClaim.status, ClaimStatus.requiresInfo);
      expect(infoClaim.infoRequest, isNotNull);
      expect(infoClaim.infoRequest?.status, 'open');

      final approvedClaim = seed.claimRegistry.spawn('approved');
      expect(approvedClaim.status, ClaimStatus.approved);
      expect(approvedClaim.decision?.type, 'approved');
      expect(approvedClaim.decision?.approvedAmountDzd, 85000);
      expect(approvedClaim.officeVisit, isNotNull);

      final underReviewClaim = seed.claimRegistry.spawn('under_review');
      expect(underReviewClaim.status, ClaimStatus.underReview);

      final draftClaim = seed.claimRegistry.spawn('draft');
      expect(draftClaim.status, ClaimStatus.draft);
    });

    test('seeds evidence items and fake links in My Storage', () {
      final seed = SeedData();
      expect(seed.evidenceRegistry.keys.length, 9);
      expect(seed.evidenceLinks.length, 4);

      final ev1 = seed.evidenceRegistry.spawn('scene_01');
      expect(ev1.imageBytes, isNotNull);
      expect(ev1.daysRemaining, inInclusiveRange(0, 30));

      // Link points to evi_02
      expect(seed.evidenceLinks.first.evidenceId, 'evi_02');
      expect(seed.evidenceLinks.first.claimId, 'clm_01');
    });

    test('seeds notifications correctly', () {
      final seed = SeedData();
      expect(seed.notificationRegistry.keys.length, 6);
      final notif = seed.notificationRegistry.spawn('notif_01');
      expect(notif.type, 'info_requested');
      expect(notif.isRead, isFalse);
    });

    test('placeholder generator creates valid PNG signature and chunks', () {
      final bytes = PlaceholderImageGenerator.createSolidPng(
        width: 10,
        height: 10,
        red: 255,
        green: 0,
        blue: 0,
      );
      // PNG signature: 137, 80, 78, 71, 13, 10, 26, 10
      expect(bytes.sublist(0, 8), [137, 80, 78, 71, 13, 10, 26, 10]);
      expect(bytes.length, greaterThan(20));
    });
  });
}
