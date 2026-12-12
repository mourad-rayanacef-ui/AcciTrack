import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/events/app_event_bus.dart';
import 'package:mobile/core/outbox/commands/attach_evidence_command.dart';
import 'package:mobile/core/outbox/commands/upload_evidence_command.dart';
import 'package:mobile/core/outbox/outbox_providers.dart';
import 'package:mobile/core/outbox/outbox_repository.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/claims/domain/entities/claim_detail.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/entities/claim_status.dart';
import 'package:mobile/features/claims/domain/entities/claim_summary.dart';
import 'package:mobile/features/claims/domain/form_engine/deadline_calculator.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/repositories/evidence_url_repository.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.claimId,
    required this.senderRole,
    required this.senderName,
    required this.text,
    required this.sentAt,
    this.isPending = false,
  });

  final String id;
  final String claimId;
  final String senderRole;
  final String senderName;
  final String text;
  final DateTime sentAt;
  final bool isPending;

  ChatMessage copyWith({
    String? id,
    String? claimId,
    String? senderRole,
    String? senderName,
    String? text,
    DateTime? sentAt,
    bool? isPending,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      claimId: claimId ?? this.claimId,
      senderRole: senderRole ?? this.senderRole,
      senderName: senderName ?? this.senderName,
      text: text ?? this.text,
      sentAt: sentAt ?? this.sentAt,
      isPending: isPending ?? this.isPending,
    );
  }
}

String resolveDraftOwnerUid(Ref ref) {
  final uid = ref.watch(sessionProvider.select((s) => s.uid));
  return uid.trim().isNotEmpty ? uid : 'usr_driver_01';
}

final driverClaimsStreamProvider = StreamProvider<List<ClaimSummary>>((ref) {
  final uid = resolveDraftOwnerUid(ref);
  final repo = ref.watch(claimsRepositoryProvider);
  return repo
      .watchDriverClaims(driverUid: uid)
      .distinct(_listEquals);
});

bool _listEquals(List<ClaimSummary> a, List<ClaimSummary> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

final class MyClaimsState extends Equatable {
  const MyClaimsState({
    required this.claims,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.nextCursor,
    this.loadMoreFailure,
  });

  final List<ClaimSummary> claims;
  final bool hasMore;
  final bool isLoadingMore;
  final Object? nextCursor;
  final Failure? loadMoreFailure;

  MyClaimsState copyWith({
    List<ClaimSummary>? claims,
    bool? hasMore,
    bool? isLoadingMore,
    Object? nextCursor,
    Failure? loadMoreFailure,
    bool clearLoadMoreFailure = false,
  }) {
    return MyClaimsState(
      claims: claims ?? this.claims,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      nextCursor: nextCursor ?? this.nextCursor,
      loadMoreFailure: clearLoadMoreFailure
          ? null
          : (loadMoreFailure ?? this.loadMoreFailure),
    );
  }

  @override
  List<Object?> get props => [
        claims,
        hasMore,
        isLoadingMore,
        nextCursor,
        loadMoreFailure,
      ];
}

class MyClaimsController extends AsyncNotifier<MyClaimsState> {
  final List<ClaimSummary> _extraPages = <ClaimSummary>[];
  Object? _extraCursor;
  bool _extraHasMore = false;
  bool _initialCursorFetched = false;

  @override
  FutureOr<MyClaimsState> build() async {
    final liveClaims = await ref.watch(driverClaimsStreamProvider.future);
    if (!_initialCursorFetched && liveClaims.length >= 25) {
      unawaited(_primeCursor());
    }
    return MyClaimsState(
      claims: _mergeLiveAndExtra(liveClaims, _extraPages),
      hasMore: _extraHasMore || liveClaims.length >= 25,
      nextCursor: _extraCursor,
    );
  }

  Future<void> _primeCursor() async {
    if (_initialCursorFetched) return;
    _initialCursorFetched = true;
    final uid = resolveDraftOwnerUid(ref);
    final repo = ref.read(claimsRepositoryProvider);
    final res = await ref.read(inFlightDeduperProvider).run(
          'claims:mine:page:0:$uid',
          () => repo.fetchDriverClaimsPage(driverUid: uid),
        );
    if (res is Ok<ClaimsPage>) {
      _extraCursor = res.value.nextCursor;
      _extraHasMore = res.value.hasMore;
      final cur = state.valueOrNull;
      if (cur != null) {
        state = AsyncData(
          cur.copyWith(hasMore: _extraHasMore, nextCursor: _extraCursor),
        );
      }
    }
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || current.isLoadingMore || !current.hasMore) {
      return;
    }

    if (!_initialCursorFetched) {
      await _primeCursor();
    }
    if (_extraCursor == null && !_extraHasMore) {
      state = AsyncData(current.copyWith(hasMore: false));
      return;
    }

    state = AsyncData(
      current.copyWith(isLoadingMore: true, clearLoadMoreFailure: true),
    );

    final uid = resolveDraftOwnerUid(ref);
    final repo = ref.read(claimsRepositoryProvider);
    final cursor = _extraCursor;
    final res = await ref.read(inFlightDeduperProvider).run(
          'claims:mine:page:${cursor.hashCode}:$uid',
          () => repo.fetchDriverClaimsPage(
            driverUid: uid,
            cursor: cursor,
          ),
        );

    final latest = state.valueOrNull ?? current;
    switch (res) {
      case Ok(:final value):
        for (final item in value.items) {
          final idx = _extraPages.indexWhere((e) => e.id == item.id);
          if (idx >= 0) {
            _extraPages[idx] = item;
          } else {
            _extraPages.add(item);
          }
        }
        _extraCursor = value.nextCursor;
        _extraHasMore = value.hasMore;
        final live = ref.read(driverClaimsStreamProvider).valueOrNull ??
            latest.claims;
        state = AsyncData(
          latest.copyWith(
            claims: _mergeLiveAndExtra(live, _extraPages),
            hasMore: _extraHasMore,
            isLoadingMore: false,
            nextCursor: _extraCursor,
            clearLoadMoreFailure: true,
          ),
        );
      case Err(:final failure):
        state = AsyncData(
          latest.copyWith(isLoadingMore: false, loadMoreFailure: failure),
        );
    }
  }

  Future<void> refresh() async {
    _extraPages.clear();
    _extraCursor = null;
    _extraHasMore = false;
    _initialCursorFetched = false;
    ref.invalidate(driverClaimsStreamProvider);
  }

  static List<ClaimSummary> _mergeLiveAndExtra(
    List<ClaimSummary> live,
    List<ClaimSummary> extra,
  ) {
    final byId = <String, ClaimSummary>{};
    for (final c in extra) {
      byId[c.id] = c;
    }
    for (final c in live) {
      byId[c.id] = c;
    }
    final merged = byId.values.toList()
      ..sort((a, b) => b.submittedAt.compareTo(a.submittedAt));
    return List<ClaimSummary>.unmodifiable(merged);
  }
}

final myClaimsProvider =
    AsyncNotifierProvider<MyClaimsController, MyClaimsState>(
  MyClaimsController.new,
);

class ClaimsController extends AsyncNotifier<List<ClaimSummary>> {
  @override
  FutureOr<List<ClaimSummary>> build() async {
    final liveState = await ref.watch(myClaimsProvider.future);
    return liveState.claims;
  }

  Future<void> refresh() async {
    await ref.read(myClaimsProvider.notifier).refresh();
  }

  Future<Result<void>> withdrawClaim(String id, {String? reason}) async {
    final repo = ref.read(claimsRepositoryProvider);
    final res = await repo.withdrawClaim(claimId: id, reason: reason);
    if (res is Ok<void>) {
      await refresh();
      ref.invalidate(claimByIdProvider(id));
      ref.invalidate(claimDetailBundleProvider(id));
    }
    return res;
  }

  Future<void> respondToInfoRequest(
    String id, {
    required String text,
    List<String> photoIds = const [],
  }) async {
    final repo = ref.read(claimsRepositoryProvider);
    final existingRes = await repo.getClaimById(id);
    if (existingRes is Ok<ClaimSummary>) {
      final updated = existingRes.value.copyWith(
        status: ClaimStatus.underReview,
        statusUpdatedAt: ref.read(clockProvider).now(),
        evidenceCount: existingRes.value.evidenceCount + photoIds.length,
        addedLaterCount: existingRes.value.addedLaterCount + photoIds.length,
      );
      await repo.saveClaim(updated);
      await refresh();
    }
  }

  Future<void> acknowledgeOfficeVisit(String id) async {
    final repo = ref.read(claimsRepositoryProvider);
    final existingRes = await repo.getClaimById(id);
    if (existingRes is Ok<ClaimSummary>) {
      final visit = existingRes.value.officeVisit;
      if (visit != null) {
        final updatedVisit = ClaimOfficeVisit(
          branchId: visit.branchId,
          windowStart: visit.windowStart,
          windowEnd: visit.windowEnd,
          documents: visit.documents,
          instructions: visit.instructions,
          status: 'acknowledged',
        );
        final updated = existingRes.value.copyWith(
          officeVisit: updatedVisit,
          statusUpdatedAt: ref.read(clockProvider).now(),
        );
        await repo.saveClaim(updated);
        await refresh();
      }
    }
  }

  Future<void> addEvidence(
    String id,
    List<String> evidenceIds, {
    String category = 'document',
    String? notes,
  }) async {
    if (evidenceIds.isEmpty) return;
    final storageRepo = ref.read(storageRepositoryProvider);
    final clock = ref.read(clockProvider);
    final now = clock.now();

    final pendingItems = <ClaimEvidenceItem>[];
    for (final evidenceId in evidenceIds) {
      await storageRepo.linkEvidence(
        evidenceId: evidenceId,
        slotKey: 'added_later',
        claimId: id,
        addedLater: true,
      );
      final itemRes = await storageRepo.getEvidenceItemById(evidenceId);
      final localItem = itemRes.valueOrNull;
      pendingItems.add(
        ClaimEvidenceItem(
          id: evidenceId,
          slotKey: 'added_later',
          kind: category == 'document' || category == 'other_party'
              ? 'document'
              : 'photo',
          type: category,
          storagePath: '',
          thumbPath: '',
          sha256: localItem?.sha256Webp ?? '',
          originalSha256: localItem?.sha256Original ?? '',
          width: localItem?.width ?? 1200,
          height: localItem?.height ?? 1600,
          sizeBytes: localItem?.sizeBytes ?? 1024,
          capturedAt: localItem?.capturedAt ?? now,
          uploadedAt: now,
          addedLater: true,
          isSendingOptimistic: true,
          localThumbPath: localItem?.thumbPath,
        ),
      );
    }

    ref.read(attachRejectionFailureProvider(id).notifier).state = null;
    ref
        .read(optimisticAddedEvidenceProvider.notifier)
        .addPending(id, pendingItems);

    final env = ref.read(appEnvProvider);
    if (env.useFakes) {
      final repo = ref.read(claimsRepositoryProvider);
      final existingRes = await repo.getClaimById(id);
      if (existingRes is Ok<ClaimSummary>) {
        final updated = existingRes.value.copyWith(
          evidenceCount: existingRes.value.evidenceCount + evidenceIds.length,
          addedLaterCount:
              existingRes.value.addedLaterCount + evidenceIds.length,
          statusUpdatedAt: now,
        );
        await repo.saveClaim(updated);
      }
      ref
          .read(optimisticAddedEvidenceProvider.notifier)
          .clearIds(id, evidenceIds);
      await refresh();
      ref.invalidate(claimDetailBundleProvider(id));
      return;
    }

    final uid = resolveDraftOwnerUid(ref);
    final requests = <OutboxEnqueueRequest>[];
    final uploadCmdIds = <String>[];
    for (final eid in evidenceIds) {
      final uploadCmdId = 'up_add_${id}_${eid}_${generateUuidV4()}';
      uploadCmdIds.add(uploadCmdId);
      requests.add(
        OutboxEnqueueRequest(
          command: UploadEvidenceCommand(
            id: uploadCmdId,
            idempotencyKey: 'upload:$id:$eid:${generateUuidV4()}',
            attempts: 0,
            createdAt: now,
            evidenceId: eid,
            uid: uid,
          ),
        ),
      );
    }

    final attachCmdId = 'attach_${id}_${generateUuidV4()}';
    requests.add(
      OutboxEnqueueRequest(
        command: AttachEvidenceCommand(
          id: attachCmdId,
          idempotencyKey: generateUuidV4(),
          attempts: 0,
          createdAt: now,
          claimId: id,
          uid: uid,
          evidenceIds: List.of(evidenceIds),
          category: category,
          notes: notes,
        ),
        dependsOnIds: uploadCmdIds,
      ),
    );

    await ref.read(outboxRepositoryProvider).enqueue(requests);
    unawaited(ref.read(outboxWorkerProvider).drain());
    unawaited(ref.read(outboxSchedulerProvider).scheduleDrain());
  }
}

final claimsControllerProvider =
    AsyncNotifierProvider<ClaimsController, List<ClaimSummary>>(
  ClaimsController.new,
);

final attachRejectionFailureProvider =
    StateProvider.family<Failure?, String>((ref, claimId) => null);

class OptimisticAddedEvidenceNotifier
    extends StateNotifier<Map<String, List<ClaimEvidenceItem>>> {
  OptimisticAddedEvidenceNotifier(this._ref) : super(const {}) {
    final bus = _ref.read(eventBusProvider);
    _attachedSub = bus.on<EvidenceAttachedEvent>().listen((event) {
      clearIds(event.claimId, event.evidenceIds);
      _ref.invalidate(claimDetailBundleProvider(event.claimId));
    });
    _rejectedSub = bus.on<EvidenceAttachRejectedEvent>().listen((event) {
      unawaited(_rollback(event));
    });
  }

  final Ref _ref;
  StreamSubscription<EvidenceAttachedEvent>? _attachedSub;
  StreamSubscription<EvidenceAttachRejectedEvent>? _rejectedSub;

  void addPending(String claimId, List<ClaimEvidenceItem> items) {
    final existing = List<ClaimEvidenceItem>.from(
      state[claimId] ?? const <ClaimEvidenceItem>[],
    );
    for (final item in items) {
      if (!existing.any((e) => e.id == item.id)) {
        existing.add(item);
      }
    }
    state = {...state, claimId: List<ClaimEvidenceItem>.unmodifiable(existing)};
  }

  void clearIds(String claimId, List<String> ids) {
    final existing = state[claimId];
    if (existing == null || existing.isEmpty) return;
    final idSet = ids.toSet();
    final remaining = existing
        .where((e) => !idSet.contains(e.id))
        .toList(growable: false);
    final next = Map<String, List<ClaimEvidenceItem>>.from(state);
    if (remaining.isEmpty) {
      next.remove(claimId);
    } else {
      next[claimId] = List<ClaimEvidenceItem>.unmodifiable(remaining);
    }
    state = Map<String, List<ClaimEvidenceItem>>.unmodifiable(next);
  }

  Future<void> _rollback(EvidenceAttachRejectedEvent event) async {
    clearIds(event.claimId, event.evidenceIds);
    final storageRepo = _ref.read(storageRepositoryProvider);
    for (final eid in event.evidenceIds) {
      await storageRepo.unlinkEvidence(
        evidenceId: eid,
        slotKey: 'added_later',
        claimId: event.claimId,
      );
    }
    _ref
        .read(attachRejectionFailureProvider(event.claimId).notifier)
        .state = event.failure;
  }

  @override
  void dispose() {
    unawaited(_attachedSub?.cancel());
    unawaited(_rejectedSub?.cancel());
    super.dispose();
  }
}

final optimisticAddedEvidenceProvider = StateNotifierProvider<
    OptimisticAddedEvidenceNotifier, Map<String, List<ClaimEvidenceItem>>>(
  OptimisticAddedEvidenceNotifier.new,
);

final claimByIdProvider =
    FutureProvider.family<ClaimSummary?, String>((ref, id) async {
  final repo = ref.watch(claimsRepositoryProvider);
  final res = await repo.getClaimById(id);
  return res.valueOrNull;
});

final claimDetailBundleProvider =
    FutureProvider.autoDispose.family<ClaimDetailBundle?, String>(
  (ref, claimId) async {
    ref.watch(
      driverClaimsStreamProvider.select((async) {
        final match = async.valueOrNull
            ?.where((c) => c.id == claimId)
            .firstOrNull;
        return match == null
            ? null
            : (
                match.status,
                match.statusUpdatedAt,
                match.evidenceCount,
                match.addedLaterCount,
              );
      }),
    );

    final repo = ref.watch(claimsRepositoryProvider);
    final res = await ref.read(inFlightDeduperProvider).run(
          'claim:detail:$claimId',
          () => repo.loadClaimDetailParallel(claimId),
        );
    return switch (res) {
      Ok(:final value) => value,
      Err(:final failure) when failure is NotFoundFailure => null,
      Err(:final failure) => throw _ClaimFailureException(failure),
    };
  },
);

final claimDetailSchemaProvider =
    FutureProvider<ClaimFormSchema?>((ref) async {
  final repo = ref.watch(formSchemaRepositoryProvider);
  final res = await repo.getLatestSchema();
  return res.valueOrNull;
});

final claimEvidenceUrlsProvider = FutureProvider.autoDispose.family<
    Map<String, EvidenceSignedUrlEntry>, ({String claimId, String idsKey})>(
  (ref, args) async {
    final ids = args.idsKey
        .split(',')
        .where((e) => e.trim().isNotEmpty)
        .toList(growable: false);
    if (ids.isEmpty) return const <String, EvidenceSignedUrlEntry>{};
    final repo = ref.watch(evidenceUrlRepositoryProvider);
    final res = await repo.getEvidenceUrls(
      claimId: args.claimId,
      evidenceIds: ids,
    );
    return res.valueOrNull ?? const <String, EvidenceSignedUrlEntry>{};
  },
);

class ClaimChatController extends StateNotifier<List<ChatMessage>> {
  ClaimChatController(this.claimId) : super([]) {
    _loadInitialMessages();
  }

  final String claimId;

  void _loadInitialMessages() {
    final now = DateTime.now();
    state = [
      ChatMessage(
        id: 'msg_01',
        claimId: claimId,
        senderRole: 'adjuster',
        senderName: 'Karim Mansouri',
        text: 'Hello. I have received your accident declaration and started '
            'reviewing your file.',
        sentAt: now.subtract(const Duration(hours: 4)),
      ),
      ChatMessage(
        id: 'msg_02',
        claimId: claimId,
        senderRole: 'adjuster',
        senderName: 'Karim Mansouri',
        text: 'Please make sure all details match the paper constat. You can '
            'send any supplementary photos directly here.',
        sentAt: now.subtract(const Duration(hours: 3)),
      ),
    ];
  }

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final now = DateTime.now();
    final tempId = 'msg_opt_${now.millisecondsSinceEpoch}';

    final optimisticMessage = ChatMessage(
      id: tempId,
      claimId: claimId,
      senderRole: 'driver',
      senderName: 'You',
      text: text.trim(),
      sentAt: now,
      isPending: true,
    );

    state = [...state, optimisticMessage];
    await Future<void>.delayed(const Duration(milliseconds: 300));
    state = [
      for (final msg in state)
        if (msg.id == tempId) msg.copyWith(isPending: false) else msg,
    ];
  }
}

final claimChatProvider = StateNotifierProvider.family<ClaimChatController,
    List<ChatMessage>, String>((ref, claimId) {
  return ClaimChatController(claimId);
});

class DraftCardSummary {
  const DraftCardSummary({
    required this.draft,
    required this.step,
    required this.totalSteps,
    this.vehicleLabel,
    this.daysLeft,
  });

  final ClaimDraft draft;
  final int step;
  final int totalSteps;
  final String? vehicleLabel;
  final int? daysLeft;
}

final localDraftsProvider = StreamProvider<List<ClaimDraft>>((ref) {
  final ownerUid = resolveDraftOwnerUid(ref);
  final repo = ref.watch(claimDraftRepositoryProvider);
  return repo.watchDrafts(ownerUid: ownerUid).transform(
        StreamTransformer<List<ClaimDraft>, List<ClaimDraft>>.fromHandlers(
          handleData: (data, sink) => sink.add(data),
          handleError: (_, __, sink) => sink.add(const <ClaimDraft>[]),
        ),
      );
});

Future<List<DraftCardSummary>> buildDraftCardSummaries({
  required List<ClaimDraft> drafts,
  required List<Vehicle> vehicles,
  required Map<String, int> insurerDeadlines,
  required DateTime now,
}) async {
  final vehicleMap = {for (final v in vehicles) v.id: v};
  return [
    for (final draft in drafts)
      () {
        final vehId =
            draft.vehicleId ?? draft.answers['vehicle']?.toString();
        final veh = vehId != null ? vehicleMap[vehId] : null;
        final deadlineDays =
            veh != null ? (insurerDeadlines[veh.insurerId] ?? 7) : 7;
        final occurredAt =
            DeadlineCalculator.parseOccurredAt(draft.answers['accident_at']);
        final daysLeft = occurredAt != null
            ? DeadlineCalculator.daysRemaining(
                occurredAt: occurredAt,
                now: now,
                declarationDeadlineDays: deadlineDays,
              )
            : null;
        return DraftCardSummary(
          draft: draft,
          step: draft.currentStep.clamp(1, 11),
          totalSteps: 11,
          vehicleLabel: veh != null ? '${veh.make} ${veh.model}' : null,
          daysLeft: daysLeft,
        );
      }(),
  ];
}

class _ClaimFailureException implements Exception {
  const _ClaimFailureException(this.failure);
  final Failure failure;
}

final localDraftSummariesProvider =
    FutureProvider<List<DraftCardSummary>>((ref) async {
  final draftsAsync = ref.watch(localDraftsProvider);
  final drafts = draftsAsync.valueOrNull ??
      (await ref
              .read(claimDraftRepositoryProvider)
              .getDrafts(ownerUid: resolveDraftOwnerUid(ref)))
          .valueOrNull ??
      const <ClaimDraft>[];
  if (drafts.isEmpty) return const <DraftCardSummary>[];

  final vehicles =
      (await ref.read(vehiclesRepositoryProvider).getVehicles()).valueOrNull ??
          const <Vehicle>[];
  final insurers =
      (await ref.read(insurersRepositoryProvider).getInsurers()).valueOrNull ??
          const [];
  final insurerDeadlines = {
    for (final ins in insurers) ins.id: ins.declarationDeadlineDays,
  };
  final clock = ref.read(clockProvider);

  return buildDraftCardSummaries(
    drafts: drafts,
    vehicles: vehicles,
    insurerDeadlines: insurerDeadlines,
    now: clock.now(),
  );
});
