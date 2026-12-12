import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/features/claims/application/claim_form_controller.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/presentation/widgets/form_field_factory.dart';
import 'package:mobile/features/notifications/application/notifications_providers.dart';
import 'package:mobile/features/notifications/domain/entities/app_notification.dart';
import 'package:mobile/features/settings/domain/entities/user_profile.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';
import 'package:mobile/features/storage/domain/entities/evidence_link.dart';
import 'package:mobile/features/subscription/application/subscription_providers.dart';
import 'package:mobile/features/subscription/domain/entities/subscription_info.dart';
import 'package:mobile/features/vehicles/application/vehicles_providers.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

void main() {
  group('S1 Coverage Boost Tests', () {
    test('Entities copyWith and methods', () {
      final now = DateTime.now();

      // 1. Vehicle
      final v = Vehicle(
        id: 'v1',
        ownerUid: 'u1',
        plate: '12345 116 16',
        make: 'Renault',
        model: 'Clio',
        year: 2020,
        color: 'White',
        insurerId: 'saa',
        insurerName: 'SAA',
        policyNumber: 'P123',
        policyExpiry: now,
        createdAt: now,
        updatedAt: now,
      );
      final vClone = v.clone();
      final vCopy = v.copyWith(color: 'Blue');
      expect(vClone.plate, v.plate);
      expect(vCopy.color, 'Blue');
      expect(v.displayName, 'Renault Clio 2020');
      expect(v.props, isNotEmpty);

      // 2. ClaimStatus
      expect(ClaimStatus.values, contains(ClaimStatus.submitted));
      expect(ClaimStatus.fromValue('submitted'), ClaimStatus.submitted);
      expect(ClaimStatus.fromValue('unknown_status'), ClaimStatus.submitted);

      // 3. EvidenceItem & EvidenceLink
      final item = EvidenceItem(
        id: 'e1',
        ownerUid: 'u1',
        type: EvidenceType.scene,
        sha256Original: 'hash1',
        sha256Webp: 'hash2',
        webpPath: '/wm.webp',
        thumbPath: '/thumb.webp',
        width: 1920,
        height: 1080,
        sizeBytes: 1024,
        capturedAt: now,
        createdAt: now,
      );
      final itemClone = item.clone();
      final itemCopy = item.copyWith(uploadState: EvidenceUploadState.uploaded);
      expect(itemClone.id, item.id);
      expect(itemCopy.uploadState, EvidenceUploadState.uploaded);
      expect(item.daysRemaining, greaterThanOrEqualTo(0));
      expect(item.props, isNotEmpty);

      final link = EvidenceLink(
        id: 'l1',
        evidenceId: 'e1',
        claimId: 'c1',
        slotKey: 'front',
        attachedAt: now,
      );
      expect(link.id, 'l1');
      expect(link.props, contains('l1'));

      // 4. UserProfile
      const p = UserProfile(
        name: 'Karim',
        phone: '0550123456',
        wilaya: 'Alger',
        licenceNumber: 'L123',
      );
      final pCopy = p.copyWith(name: 'Samir');
      expect(pCopy.name, 'Samir');

      // 5. AppNotification
      final notif = AppNotification(
        id: 'n1',
        type: 'info',
        titleKey: 't',
        bodyKey: 'b',
        createdAt: now,
      );
      final notifClone = notif.clone();
      final notifCopy = notif.copyWith(isRead: true);
      expect(notifClone.id, notif.id);
      expect(notifCopy.isRead, isTrue);
      expect(notif.props, isNotEmpty);

      // 6. ClaimDraft
      final draft = ClaimDraft(
        id: 'd1',
        driverUid: 'u1',
        createdAt: now,
        updatedAt: now,
      );
      expect(draft.clone().id, draft.id);
      expect(draft.props, isNotEmpty);

      // 7. ClaimSummary and sub-entities
      final infoReq = ClaimInfoRequest(
        status: 'pending',
        itemCount: 2,
        requestedAt: now,
        message: 'Please provide photos',
      );
      expect(infoReq.clone().status, 'pending');
      expect(infoReq.props, contains('pending'));

      final dec = ClaimDecision(
        type: 'approved',
        decidedAt: now,
        reasonCode: 'ok',
        note: 'all good',
        approvedAmountDzd: 50000,
      );
      expect(dec.clone().type, 'approved');
      expect(dec.props, contains('approved'));

      final visit = ClaimOfficeVisit(
        branchId: 'br_1',
        windowStart: now,
        windowEnd: now.add(const Duration(hours: 2)),
        documents: const ['doc1'],
        instructions: 'Bring ID',
        status: 'scheduled',
      );
      expect(visit.clone().branchId, 'br_1');
      expect(visit.props, contains('br_1'));

      final lastMsg = ClaimLastMessage(
        text: 'Hello',
        senderRole: 'adjuster',
        at: now,
      );
      expect(lastMsg.clone().text, 'Hello');
      expect(lastMsg.props, contains('Hello'));

      final summary = ClaimSummary(
        id: 'c1',
        claimNumber: 'CLM-01',
        driverUid: 'u1',
        driverName: 'Karim',
        plateKey: '12345 116 16',
        vehicleLabel: 'Clio',
        insurerId: 'saa',
        branchId: 'alger',
        status: ClaimStatus.submitted,
        statusUpdatedAt: now,
        accidentAt: now,
        submittedAt: now,
        hasInjuries: false,
        evidenceCount: 1,
        createdAt: now,
        updatedAt: now,
        infoRequest: infoReq,
        decision: dec,
        officeVisit: visit,
        lastMessage: lastMsg,
      );
      final sumClone = summary.clone();
      final sumCopy = summary.copyWith(status: ClaimStatus.approved);
      expect(sumClone.claimNumber, summary.claimNumber);
      expect(sumCopy.status, ClaimStatus.approved);

      // 8. SubscriptionInfo
      final sub = SubscriptionInfo(
        id: 's1',
        planName: 'Pro',
        status: SubscriptionStatus.active,
        companyName: 'SAA',
        renewalDate: now,
        features: const ['f1'],
      );
      expect(sub.planName, 'Pro');

      // 9. Failures
      const f1 = NetworkFailure(cause: 'net');
      const f2 = NotFoundFailure(cause: 'not found');
      const f3 = TimeoutFailure(cause: 'timeout');
      const f4 = UnauthenticatedFailure(cause: 'auth');
      const f5 = ValidationFailure({'field': 'error'});
      const f6 = PermissionFailure(cause: 'perm');
      const f7 = EntitlementFailure('entitlement');
      const f8 = RateLimitedFailure(Duration(seconds: 30));
      const f9 = ConflictFailure(cause: 'conflict');
      const f10 = SchemaOutdatedFailure(cause: 'schema');
      const f11 = EvidenceIntegrityFailure(cause: 'hash');
      const f12 = EvidenceTooLargeFailure(cause: 'size');
      const f13 = LocationUnavailableFailure(cause: 'gps');
      const f14 = ClaimClosedFailure(cause: 'closed');
      const f15 = IllegalTransitionFailure(cause: 'trans');
      const f16 = TenantMismatchFailure(cause: 'tenant');
      const f17 = OfferTakenFailure(cause: 'taken');
      const f18 = OfferExpiredFailure(cause: 'expired');
      const f19 = MaintenanceFailure(cause: 'maint');
      const f20 = UpdateRequiredFailure(cause: 'update');
      const f21 = AppCheckFailure(cause: 'appcheck');
      const f22 = UnknownFailure(cause: 'unknown');

      expect(f1.code, 'network');
      expect(f2.code, 'not_found');
      expect(f3.code, 'timeout');
      expect(f4.code, 'unauthenticated');
      expect(f5.code, 'validation');
      expect(f6.code, 'permission_denied');
      expect(f7.code, 'entitlement_required');
      expect(f8.code, 'rate_limited');
      expect(f9.code, 'conflict');
      expect(f10.code, 'schema_outdated');
      expect(f11.code, 'evidence_hash_mismatch');
      expect(f12.code, 'evidence_too_large');
      expect(f13.code, 'location_unavailable');
      expect(f14.code, 'claim_closed');
      expect(f15.code, 'illegal_transition');
      expect(f16.code, 'tenant_mismatch');
      expect(f17.code, 'offer_taken');
      expect(f18.code, 'offer_expired');
      expect(f19.code, 'maintenance');
      expect(f20.code, 'update_required');
      expect(f21.code, 'app_check_failed');
      expect(f22.code, 'unknown');

      for (final f in [
        f1, f2, f3, f4, f5, f6, f7, f8, f9, f10,
        f11, f12, f13, f14, f15, f16, f17, f18, f19, f20, f21, f22,
      ]) {
        expect(f.props, isNotEmpty);
      }
    });

    test('ClaimsController actions and subscriptions', () async {
      final container = ProviderContainer(
        overrides: [
          hasActiveSubscriptionProvider.overrideWithValue(true),
        ],
      );
      expect(container.read(hasActiveSubscriptionProvider), isTrue);

      final notifNotifier = container.read(notificationsProvider.notifier);
      await notifNotifier.markAllAsRead();

      final claimsNotifier =
          container.read(claimsControllerProvider.notifier);
      await claimsNotifier.acknowledgeOfficeVisit('clm_02');
      await claimsNotifier.withdrawClaim('clm_01', reason: 'User cancelled');
    });

    test('VehiclesController CRUD operations', () async {
      final container = ProviderContainer();
      final controller = container.read(vehiclesControllerProvider.notifier);

      final list = await container.read(vehiclesControllerProvider.future);
      expect(list, isNotEmpty);

      // Save vehicle
      final now = DateTime.now();
      final newVeh = Vehicle(
        id: 'test_v_new',
        ownerUid: 'usr_01',
        plate: '99999 116 16',
        make: 'Peugeot',
        model: '208',
        year: 2022,
        insurerId: 'ins_saa',
        insurerName: 'SAA',
        policyNumber: 'P999',
        policyExpiry: now,
        isPrimary: true,
        createdAt: now,
        updatedAt: now,
      );
      final saveRes = await controller.saveVehicle(newVeh);
      expect(saveRes.isOk, isTrue);

      // Set primary
      final primaryRes = await controller.setPrimary('test_v_new');
      expect(primaryRes.isOk, isTrue);

      // Check vehicleByIdProvider
      final found = container.read(vehicleByIdProvider('test_v_new'));
      expect(found?.id, 'test_v_new');

      // Delete vehicle
      final delRes = await controller.deleteVehicle('test_v_new');
      expect(delRes.isOk, isTrue);
    });

    test('ClaimFormController state mutations and visibility', () {
      final container = ProviderContainer();
      final controller =
          container.read(claimFormControllerProvider('test_cov').notifier);

      controller.setAnswer('notes', 'some note');
      expect(
        controller.state.workingDraft.answers['notes'],
        'some note',
      );

      controller.addEvidence('scene_photos', 'evi_01');
      expect(
        controller.state.workingDraft.evidenceSlots['scene_photos'],
        contains('evi_01'),
      );

      controller.removeEvidence('scene_photos', 'evi_01');
      expect(
        controller.state.workingDraft.evidenceSlots['scene_photos'],
        isEmpty,
      );

      controller.setDeclaration(accepted: true);
      expect(
        controller.state.workingDraft.declarationAccepted,
        isTrue,
      );

      controller.setSignature([
        [10.0, 20.0],
      ]);
      expect(
        controller.state.workingDraft.signatureStrokes,
        isNotEmpty,
      );

      // isItemVisible test with condition
      final itemNoCond = {'key': 'k1'};
      expect(controller.isItemVisible(itemNoCond), isTrue);

      final itemWithCond = {
        'key': 'k2',
        'condition': {'field': 'no_other_vehicle', 'equals': false},
      };
      expect(controller.isItemVisible(itemWithCond), isTrue);
    });

    testWidgets('FormFieldFactory builds fields for various types',
        (tester) async {
      String? changedKey;
      dynamic changedVal;

      Widget buildFieldHelper(Map<String, dynamic> item, dynamic val) {
        return ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => FormFieldFactory.buildField(
                  context: context,
                  ref: ref,
                  item: item,
                  currentValue: val,
                  errorMessage: 'Error message',
                  onAnswerChanged: (k, v) {
                    changedKey = k;
                    changedVal = v;
                  },
                ),
              ),
            ),
          ),
        );
      }

      // 1. Boolean field
      await tester.pumpWidget(
        buildFieldHelper(
          {
            'key': 'has_injuries',
            'type': 'boolean',
            'label': {'en': 'Injuries'},
            'hint': {'en': 'Any injuries'},
          },
          false,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Injuries'), findsOneWidget);
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      expect(changedKey, 'has_injuries');
      expect(changedVal, isTrue);

      // 2. SingleSelect field
      await tester.pumpWidget(
        buildFieldHelper(
          {
            'key': 'side',
            'type': 'singleSelect',
            'label': {'en': 'Side'},
            'options': [
              {
                'value': 'A',
                'label': {'en': 'Vehicle A'},
              },
              {
                'value': 'B',
                'label': {'en': 'Vehicle B'},
              },
            ],
          },
          'A',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Vehicle B'), findsOneWidget);
      await tester.tap(find.text('Vehicle B'));
      await tester.pumpAndSettle();
      expect(changedKey, 'side');
      expect(changedVal, 'B');

      // 3. MultiSelect field
      await tester.pumpWidget(
        buildFieldHelper(
          {
            'key': 'circumstances',
            'type': 'multiSelect',
            'label': {'en': 'Circumstances'},
            'options': [
              {
                'value': 'parked',
                'label': {'en': 'Was parked'},
              },
            ],
          },
          <String>[],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Was parked'), findsOneWidget);
      await tester.tap(find.text('Was parked'));
      await tester.pumpAndSettle();
      expect(changedKey, 'circumstances');

      // 4. VehicleRef field
      await tester.pumpWidget(
        buildFieldHelper(
          {
            'key': 'vehicle',
            'type': 'vehicleRef',
            'label': {'en': 'Vehicle'},
          },
          'v1',
        ),
      );
      await tester.pumpAndSettle();

      // 5. Location field
      await tester.pumpWidget(
        buildFieldHelper(
          {
            'key': 'location',
            'type': 'location',
            'label': {'en': 'Location'},
          },
          {
            'address': 'Place des Martyrs, Alger',
            'lat': 36.75,
            'lng': 3.05,
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Place des Martyrs, Alger'), findsOneWidget);

      // 6. Textarea, text, number, date fields
      for (final type in ['textarea', 'text', 'number', 'date', 'datetime']) {
        await tester.pumpWidget(
          buildFieldHelper(
            {
              'key': 'field_$type',
              'type': type,
              'label': {'en': 'Field $type'},
            },
            'val',
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Field $type'), findsOneWidget);
      }
    });
  });
}
