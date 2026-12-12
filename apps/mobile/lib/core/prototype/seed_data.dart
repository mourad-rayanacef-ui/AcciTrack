import 'package:mobile/core/prototype/prototype_registry.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/placeholder_image.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/evidence_link.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

final class SeedData {
  SeedData({Clock clock = const SystemClock()}) : _clock = clock {
    _initRegistries();
  }

  final Clock _clock;

  final vehicleRegistry = PrototypeRegistry<Vehicle>();
  final claimRegistry = PrototypeRegistry<ClaimSummary>();
  final evidenceRegistry = PrototypeRegistry<EvidenceItem>();
  final notificationRegistry = PrototypeRegistry<AppNotification>();

  final List<EvidenceLink> evidenceLinks = [];

  void _initRegistries() {
    final now = _clock.now();

    final v1 = Vehicle(
      id: 'veh_01',
      ownerUid: 'usr_driver_01',
      plate: '12345 116 16',
      make: 'Renault',
      model: 'Clio',
      year: 2021,
      color: 'Glacier White',
      vin: 'VF1RJA00012345678',
      insurerId: 'ins_saa',
      insurerName: 'SAA Assurances',
      policyNumber: 'POL-2024-9871',
      policyExpiry: now.add(const Duration(days: 180)),
      verificationStatus: VehicleVerificationStatus.verified,
      isPrimary: true,
      createdAt: now.subtract(const Duration(days: 60)),
      updatedAt: now.subtract(const Duration(days: 60)),
    );

    final v2 = Vehicle(
      id: 'veh_02',
      ownerUid: 'usr_driver_01',
      plate: '04567-119-16',
      make: 'Peugeot',
      model: '208',
      year: 2019,
      color: 'Onyx Black',
      vin: 'VF3CC000987654321',
      insurerId: 'ins_caat',
      insurerName: 'CAAT Assurances',
      policyNumber: 'POL-2023-1245',
      policyExpiry: now.add(const Duration(days: 45)),
      verificationStatus: VehicleVerificationStatus.verified,
      createdAt: now.subtract(const Duration(days: 120)),
      updatedAt: now.subtract(const Duration(days: 120)),
    );

    vehicleRegistry
      ..register('primary', v1)
      ..register('secondary', v2);

    final baseClaim = ClaimSummary(
      id: 'clm_base',
      claimNumber: 'ACC-2026-000100',
      driverUid: 'usr_driver_01',
      driverName: 'Karim Benali',
      plateKey: '00123-116-16',
      vehicleLabel: 'Renault Clio 5 2021',
      insurerId: 'ins_saa',
      branchId: 'br_algiers_centre',
      status: ClaimStatus.submitted,
      statusUpdatedAt: now.subtract(const Duration(days: 5)),
      accidentAt: now.subtract(const Duration(days: 5, hours: 2)),
      submittedAt: now.subtract(const Duration(days: 5)),
      deadlineAt: now.add(const Duration(days: 2)),
      hasInjuries: false,
      evidenceCount: 4,
      assignedAdjusterName: 'Samir Mansouri',
      createdAt: now.subtract(const Duration(days: 5)),
      updatedAt: now.subtract(const Duration(days: 5)),
    );
    claimRegistry.register('base', baseClaim);

    final claimInfoRequested = claimRegistry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'clm_01',
        claimNumber: 'AT-2026-0148',
        vehicleLabel: 'Road accident · Algiers Centre',
        status: ClaimStatus.requiresInfo,
        statusUpdatedAt: now.subtract(const Duration(hours: 4)),
        infoRequest: ClaimInfoRequest(
          status: 'open',
          itemCount: 2,
          requestedAt: now.subtract(const Duration(hours: 4)),
          message:
              'Please provide a clearer picture of the other party licence.',
        ),
        lastMessage: ClaimLastMessage(
          text: 'Additional documents required for file review.',
          senderRole: 'adjuster',
          at: now.subtract(const Duration(hours: 4)),
        ),
        unreadForDriver: 1,
      ),
    );
    claimRegistry.register('info_requested', claimInfoRequested);

    final claimApproved = claimRegistry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'clm_02',
        claimNumber: 'ACC-2026-000102',
        status: ClaimStatus.approved,
        statusUpdatedAt: now.subtract(const Duration(days: 1)),
        decision: ClaimDecision(
          type: 'approved',
          note: 'Damage assessment completed. Repair order authorized.',
          approvedAmountDzd: 85000,
          decidedAt: now.subtract(const Duration(days: 1)),
        ),
        officeVisit: ClaimOfficeVisit(
          branchId: 'br_algiers_centre',
          windowStart: now.add(const Duration(days: 2, hours: 9)),
          windowEnd: now.add(const Duration(days: 2, hours: 12)),
          documents: const [
            'National ID Card',
            'Original Insurance Certificate',
            'Carte Grise',
          ],
          instructions:
              'Visit counter 3 at Algiers Centre to collect repair voucher.',
          status: 'scheduled',
        ),
      ),
    );
    claimRegistry.register('approved', claimApproved);

    final claimUnderReview = claimRegistry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'clm_03',
        claimNumber: 'ACC-2026-000103',
        status: ClaimStatus.underReview,
        statusUpdatedAt: now.subtract(const Duration(days: 2)),
      ),
    );
    claimRegistry.register('under_review', claimUnderReview);

    final claimDraft = claimRegistry.spawn(
      'base',
      tweak: (c) => c.copyWith(
        id: 'clm_04',
        claimNumber: 'ACC-2026-000104',
        vehicleLabel: 'Collision with a vehicle',
        status: ClaimStatus.draft,
        statusUpdatedAt: now.subtract(const Duration(hours: 1)),
        evidenceCount: 2,
      ),
    );
    claimRegistry.register('draft', claimDraft);

    final sceneBytes = PlaceholderImageGenerator.createSolidPng(
      width: 200,
      height: 150,
      red: 15,
      green: 42,
      blue: 74,
    );
    final plateBytes = PlaceholderImageGenerator.createSolidPng(
      width: 200,
    );
    final damageBytes = PlaceholderImageGenerator.createSolidPng(
      width: 200,
      height: 150,
      red: 185,
      green: 28,
      blue: 28,
    );
    final constatBytes = PlaceholderImageGenerator.createSolidPng(
      width: 150,
      height: 200,
      red: 22,
      green: 101,
      blue: 52,
    );
    final otherBytes = PlaceholderImageGenerator.createSolidPng(
      width: 200,
      height: 150,
      red: 146,
      green: 64,
      blue: 14,
    );
    final docBytes = PlaceholderImageGenerator.createSolidPng(
      width: 150,
      height: 200,
      red: 71,
      green: 85,
      blue: 105,
    );

    final ev1 = EvidenceItem(
      id: 'evi_01',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.scene,
      webpPath: 'storage/evi_01.webp',
      thumbPath: 'storage/evi_01_thumb.webp',
      sha256Original:
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      sha256Webp:
          'ca978112ca1bbdcafac231b39a23dc4da786eff8147c4e72b9807785afee48bb',
      width: 1600,
      height: 1200,
      sizeBytes: 345600,
      capturedAt: now.subtract(const Duration(days: 3)),
      lat: 36.7538,
      lng: 3.0588,
      accuracyM: 4.5,
      createdAt: now.subtract(const Duration(days: 3)),
      imageBytes: sceneBytes,
    );

    final ev2 = EvidenceItem(
      id: 'evi_02',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.plate,
      webpPath: 'storage/evi_02.webp',
      thumbPath: 'storage/evi_02_thumb.webp',
      sha256Original:
          '4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a',
      sha256Webp:
          'ef2d127de37b942baad06145e54b0c619a1f22327b2ebbcfbec78f5564afe39d',
      width: 1600,
      height: 800,
      sizeBytes: 280000,
      capturedAt: now.subtract(const Duration(days: 3)),
      lat: 36.7538,
      lng: 3.0588,
      accuracyM: 4.5,
      createdAt: now.subtract(const Duration(days: 3)),
      imageBytes: plateBytes,
    );

    final ev3 = EvidenceItem(
      id: 'evi_03',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.damage,
      webpPath: 'storage/evi_03.webp',
      thumbPath: 'storage/evi_03_thumb.webp',
      sha256Original:
          'f7fbba6e0636f890e56fbbf3283e524c6fa3204ae298382d624748f888971f55',
      sha256Webp: 'c22b5f9178342609428d6f51b2c5af4c0bde6a42',
      width: 1600,
      height: 1200,
      sizeBytes: 412000,
      capturedAt: now.subtract(const Duration(days: 2)),
      lat: 36.7538,
      lng: 3.0588,
      accuracyM: 5,
      createdAt: now.subtract(const Duration(days: 2)),
      imageBytes: damageBytes,
    );

    final ev4 = EvidenceItem(
      id: 'evi_04',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.constat,
      webpPath: 'storage/evi_04.webp',
      thumbPath: 'storage/evi_04_thumb.webp',
      sha256Original: '36a92cc94a9e0fa442e66ee069a23b558fbde072',
      sha256Webp:
          '6b86b273ff34fce19d6b804eff5a3f5747ada4eaa22f1d49c01e52ddb7875b4b',
      width: 1200,
      height: 1600,
      sizeBytes: 520000,
      capturedAt: now.subtract(const Duration(days: 5)),
      lat: 36.7538,
      lng: 3.0588,
      accuracyM: 6,
      createdAt: now.subtract(const Duration(days: 5)),
      imageBytes: constatBytes,
    );

    final ev5 = EvidenceItem(
      id: 'evi_05',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.otherParty,
      webpPath: 'storage/evi_05.webp',
      thumbPath: 'storage/evi_05_thumb.webp',
      sha256Original:
          'd4735e3a265e16eee03f59718b9b5d03019c07d8b6c51f90da3a666eec13ab35',
      sha256Webp:
          '4e07408562bedb8b60ce05c1decfe3ad16b72230967de01f640b7e4729b49fce',
      width: 1600,
      height: 1200,
      sizeBytes: 310000,
      capturedAt: now.subtract(const Duration(days: 27)),
      lat: 36.7538,
      lng: 3.0588,
      accuracyM: 7.2,
      createdAt: now.subtract(const Duration(days: 27)),
      imageBytes: otherBytes,
    );

    final ev6 = EvidenceItem(
      id: 'evi_06',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.otherParty,
      webpPath: 'storage/evi_06.webp',
      thumbPath: 'storage/evi_06_thumb.webp',
      sha256Original:
          '4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a',
      sha256Webp:
          'ef2d127de37b942baad06145e54b0c619a1f22327b2ebbcfbec78f5564afe39d',
      width: 1600,
      height: 1200,
      sizeBytes: 312000,
      capturedAt: now.subtract(const Duration(days: 27)),
      lat: 36.7538,
      lng: 3.0588,
      accuracyM: 6.8,
      createdAt: now.subtract(const Duration(days: 27)),
      imageBytes: otherBytes,
    );

    final ev7 = EvidenceItem(
      id: 'evi_07',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.document,
      webpPath: 'storage/evi_07.webp',
      thumbPath: 'storage/evi_07_thumb.webp',
      sha256Original:
          '4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a',
      sha256Webp:
          'ef2d127de37b942baad06145e54b0c619a1f22327b2ebbcfbec78f5564afe39d',
      width: 1200,
      height: 1600,
      sizeBytes: 450000,
      capturedAt: now.subtract(const Duration(days: 3)),
      lat: 36.7525,
      lng: 3.0420,
      accuracyM: 8,
      createdAt: now.subtract(const Duration(days: 3)),
      imageBytes: docBytes,
    );

    final ev8 = EvidenceItem(
      id: 'evi_08',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.scene,
      webpPath: 'storage/evi_08.webp',
      thumbPath: 'storage/evi_08_thumb.webp',
      sha256Original:
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      sha256Webp:
          'ca978112ca1bbdcafac231b39a23dc4da786eff8147c4e72b9807785afee48bb',
      width: 1600,
      height: 1200,
      sizeBytes: 345600,
      capturedAt: now.subtract(const Duration(days: 3)),
      lat: 36.7538,
      lng: 3.0588,
      accuracyM: 4.5,
      createdAt: now.subtract(const Duration(days: 3)),
      imageBytes: sceneBytes,
    );

    final ev9 = EvidenceItem(
      id: 'evi_09',
      ownerUid: 'usr_driver_01',
      vehicleId: 'veh_01',
      type: EvidenceType.document,
      webpPath: 'storage/evi_09.webp',
      thumbPath: 'storage/evi_09_thumb.webp',
      sha256Original:
          '4b227777d4dd1fc61c6f884f48641d02b4d121d3fd328cb08b5531fcacdabf8a',
      sha256Webp:
          'ef2d127de37b942baad06145e54b0c619a1f22327b2ebbcfbec78f5564afe39d',
      width: 1200,
      height: 1600,
      sizeBytes: 450000,
      capturedAt: now.subtract(const Duration(days: 9)),
      lat: 36.7525,
      lng: 3.0420,
      accuracyM: 8,
      createdAt: now.subtract(const Duration(days: 9)),
      imageBytes: docBytes,
    );

    evidenceRegistry
      ..register('scene_01', ev1)
      ..register('scene_02', ev2)
      ..register('plate_01', ev3)
      ..register('constat_01', ev4)
      ..register('other_01', ev5)
      ..register('other_02', ev6)
      ..register('doc_01', ev7)
      ..register('scene_03', ev8)
      ..register('doc_02', ev9);

    evidenceLinks
      ..add(
        EvidenceLink(
          id: 'link_01',
          evidenceId: 'evi_02',
          claimId: 'clm_01',
          slotKey: 'accident_scene',
          attachedAt: now.subtract(const Duration(days: 3)),
        ),
      )
      ..add(
        EvidenceLink(
          id: 'link_02',
          evidenceId: 'evi_03',
          claimId: 'clm_01',
          slotKey: 'car_plate',
          attachedAt: now.subtract(const Duration(days: 3)),
        ),
      )
      ..add(
        EvidenceLink(
          id: 'link_03',
          evidenceId: 'evi_08',
          claimId: 'clm_01',
          slotKey: 'scene_photo',
          attachedAt: now.subtract(const Duration(days: 3)),
        ),
      )
      ..add(
        EvidenceLink(
          id: 'link_04',
          evidenceId: 'evi_09',
          claimId: 'clm_01',
          slotKey: 'police_doc',
          attachedAt: now.subtract(const Duration(days: 3)),
        ),
      );

    final notif1 = AppNotification(
      id: 'notif_01',
      type: 'info_requested',
      titleKey: 'Information requested',
      bodyKey: 'AT-2026-0148 · Your adjuster needs photos of the rear bumper',
      args: const {'claimNumber': 'AT-2026-0148'},
      deepLink: '/claims/clm_01/respond',
      createdAt: now.subtract(const Duration(minutes: 40)),
    );

    final notif2 = AppNotification(
      id: 'notif_02',
      type: 'chat_message',
      titleKey: 'New message from Nadia B.',
      bodyKey: 'Please confirm whether the other plate was Algerian',
      deepLink: '/claims/clm_01/chat',
      createdAt: now.subtract(const Duration(minutes: 19)),
    );

    final notif3 = AppNotification(
      id: 'notif_03',
      type: 'deadline_reminder',
      titleKey: '5 days left to declare',
      bodyKey: 'Complete your claim for 12 Jun',
      deepLink: '/claims/new',
      createdAt: now.subtract(const Duration(hours: 7)),
    );

    final notif4 = AppNotification(
      id: 'notif_04',
      type: 'tow_completed',
      titleKey: 'Tow completed',
      bodyKey: 'TR-2026-0194 · Rate Karim B.',
      deepLink: '/emergency',
      createdAt: now.subtract(const Duration(days: 1)),
      isRead: true,
    );

    final notif5 = AppNotification(
      id: 'notif_05',
      type: 'subscription_expiry',
      titleKey: 'Plan ends in 30 days',
      bodyKey: 'AcciTrack Plus · ask your insurer to renew',
      deepLink: '/settings/subscription',
      createdAt: now.subtract(const Duration(days: 3)),
      isRead: true,
    );

    final notif6 = AppNotification(
      id: 'notif_06',
      type: 'claim_sent',
      titleKey: 'Claim sent',
      bodyKey: 'AT-2026-0139 · Received by Assurance SAA',
      deepLink: '/claims/clm_01',
      createdAt: now.subtract(const Duration(days: 5)),
      isRead: true,
    );

    notificationRegistry
      ..register('notif_01', notif1)
      ..register('notif_02', notif2)
      ..register('notif_03', notif3)
      ..register('notif_04', notif4)
      ..register('notif_05', notif5)
      ..register('notif_06', notif6);
  }
}
