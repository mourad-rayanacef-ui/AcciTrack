import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/claims/application/claims_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

final isOfflineProvider = StateProvider<bool>((ref) => false);

class HomeDraftPreview extends Equatable {
  const HomeDraftPreview({
    required this.id,
    required this.currentStep,
    required this.totalSteps,
    required this.savedAt,
    this.vehicleLabel,
    this.daysLeft,
  });

  final String id;
  final int currentStep;
  final int totalSteps;
  final DateTime savedAt;
  final String? vehicleLabel;
  final int? daysLeft;

  @override
  List<Object?> get props => [
        id,
        currentStep,
        totalSteps,
        savedAt,
        vehicleLabel,
        daysLeft,
      ];
}

class HomeSummary extends Equatable {
  const HomeSummary({
    required this.userName,
    this.primaryVehicle,
    this.activeClaim,
    this.draftClaim,
    this.localDraft,
    this.unreadNotificationCount = 0,
    this.subscriptionPlan = 'AcciTrack Plus',
    this.subscriptionValidUntil = '30 Jun 2027',
    this.isSubscriptionActive = true,
  });

  final String userName;
  final Vehicle? primaryVehicle;
  final ClaimSummary? activeClaim;
  final ClaimSummary? draftClaim;
  final HomeDraftPreview? localDraft;
  final int unreadNotificationCount;
  final String subscriptionPlan;
  final String subscriptionValidUntil;
  final bool isSubscriptionActive;

  @override
  List<Object?> get props => [
        userName,
        primaryVehicle,
        activeClaim,
        draftClaim,
        localDraft,
        unreadNotificationCount,
        subscriptionPlan,
        subscriptionValidUntil,
        isSubscriptionActive,
      ];
}

final homeVehiclesStreamProvider = StreamProvider<List<Vehicle>>((ref) {
  final env = ref.watch(appEnvProvider);
  final uid = ref.watch(sessionProvider.select((s) => s.uid));
  final vehiclesRepo = ref.watch(vehiclesRepositoryProvider);
  return vehiclesRepo.watchVehicles(ownerUid: env.isProto ? null : uid);
});

final homeSummaryProvider = FutureProvider<HomeSummary>((ref) async {
  final env = ref.watch(appEnvProvider);
  final isAuthenticated = ref.watch(
    sessionProvider.select((s) => s.isAuthenticated),
  );
  final uid = ref.watch(sessionProvider.select((s) => s.uid));
  final sessionName = ref.watch(sessionProvider.select((s) => s.displayName));
  final profileName = ref.watch(userProfileProvider.select((p) => p.name));
  final vehiclesRepo = ref.watch(vehiclesRepositoryProvider);
  final claimsRepo = ref.watch(claimsRepositoryProvider);
  final notificationsRepo = ref.watch(notificationsRepositoryProvider);

  final vehiclesStreamAsync = ref.watch(homeVehiclesStreamProvider);
  final List<Vehicle> vehicles;
  if (vehiclesStreamAsync.hasValue) {
    vehicles = vehiclesStreamAsync.value!;
  } else {
    final vehiclesResult = await vehiclesRepo
        .getVehicles(ownerUid: env.isProto ? null : uid)
        .timeout(
          const Duration(seconds: 4),
          onTimeout: () => const Ok(<Vehicle>[]),
        );
    vehicles = vehiclesResult.valueOrNull ?? <Vehicle>[];
  }
  Vehicle? primaryVehicle;
  for (final v in vehicles) {
    if (v.isPrimary) {
      primaryVehicle = v;
      break;
    }
  }
  primaryVehicle ??= vehicles.isNotEmpty ? vehicles.first : null;

  final draftsStreamAsync = ref.watch(localDraftsProvider);
  var localDrafts = const <ClaimDraft>[];
  if (draftsStreamAsync.hasValue) {
    localDrafts = draftsStreamAsync.value!;
  } else {
    try {
      final draftsResult = await ref
          .read(claimDraftRepositoryProvider)
          .getDrafts(ownerUid: resolveDraftOwnerUid(ref))
          .timeout(
            const Duration(seconds: 2),
            onTimeout: () => const Ok(<ClaimDraft>[]),
          );
      localDrafts = draftsResult.valueOrNull ?? const <ClaimDraft>[];
    } catch (_) {
      localDrafts = const <ClaimDraft>[];
    }
  }

  HomeDraftPreview? localDraft;
  if (localDrafts.isNotEmpty) {
    final insurers =
        (await ref.read(insurersRepositoryProvider).getInsurers())
                .valueOrNull ??
            const [];
    final insurerDeadlines = {
      for (final ins in insurers) ins.id: ins.declarationDeadlineDays,
    };
    final summaries = await buildDraftCardSummaries(
      drafts: localDrafts,
      vehicles: vehicles,
      insurerDeadlines: insurerDeadlines,
      now: ref.read(clockProvider).now(),
    );
    final top = summaries.first;
    localDraft = HomeDraftPreview(
      id: top.draft.id,
      currentStep: top.step,
      totalSteps: top.totalSteps,
      savedAt: top.draft.updatedAt,
      vehicleLabel: top.vehicleLabel,
      daysLeft: top.daysLeft,
    );
  }

  final claimsResult = await claimsRepo.getClaims();
  final claims = claimsResult.valueOrNull ?? [];
  ClaimSummary? activeClaim;
  ClaimSummary? draftClaim;

  for (final c in claims) {
    if (c.status == ClaimStatus.draft && draftClaim == null) {
      draftClaim = c;
    } else if (c.status != ClaimStatus.draft &&
        c.status != ClaimStatus.approved &&
        c.status != ClaimStatus.rejected &&
        c.status != ClaimStatus.closed &&
        activeClaim == null) {
      activeClaim = c;
    }
  }

  final unreadResult = await notificationsRepo.getUnreadCount();
  final unreadCount = unreadResult.valueOrNull ?? 0;

  var userName = 'Amine';
  if (sessionName.isNotEmpty && sessionName != 'Karim Benali') {
    userName = sessionName;
  } else if (isAuthenticated &&
      profileName.isNotEmpty &&
      profileName != 'Amine Belkacem') {
    userName = profileName;
  }

  return HomeSummary(
    userName: userName,
    primaryVehicle: primaryVehicle,
    activeClaim: activeClaim,
    draftClaim: draftClaim,
    localDraft: localDraft,
    unreadNotificationCount: unreadCount,
  );
});
