import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/config/app_env.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/error/failure.dart';
import 'package:mobile/core/rate_limit/debouncer.dart';
import 'package:mobile/core/utils/clock.dart';
import 'package:mobile/core/utils/uuid.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/claims/application/claim_submission_facade.dart';
import 'package:mobile/features/claims/domain/entities/claim_draft.dart';
import 'package:mobile/features/claims/domain/form_engine/condition_evaluator.dart';
import 'package:mobile/features/claims/domain/form_engine/deadline_calculator.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema_migrator.dart';
import 'package:mobile/features/claims/domain/validators/claim_form_validator.dart';
import 'package:mobile/features/reference/application/reference_providers.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mobile/features/vehicles/domain/entities/wilaya.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

class ClaimFormState {
  const ClaimFormState({
    required this.currentStep,
    required this.committedDraft,
    required this.workingDraft,
    this.schema,
    this.declarationDeadlineDays = 7,
    this.validationErrors = const {},
    this.migrationWarnings = const [],
    this.newRequiredFields = const {},
    this.isLoading = false,
    this.isSaving = false,
    this.isSubmitting = false,
    this.submissionSuccess = false,
    this.submittedDraftId,
    this.submittedClaimNumber,
    this.submittedOffline = false,
  });

  final int currentStep;
  final ClaimDraft committedDraft;
  final ClaimDraft workingDraft;
  final Map<String, dynamic>? schema;
  final int declarationDeadlineDays;
  final Map<String, String> validationErrors;
  final List<SchemaMigrationWarning> migrationWarnings;
  final Set<String> newRequiredFields;
  final bool isLoading;
  final bool isSaving;
  final bool isSubmitting;
  final bool submissionSuccess;
  final String? submittedDraftId;
  final String? submittedClaimNumber;
  final bool submittedOffline;

  int? deadlineDaysLeft(DateTime now) {
    var occurredKey = 'accident_at';
    if (schema != null) {
      final parsed = ClaimFormSchema.fromJson(schema!);
      occurredKey =
          parsed.fieldKeyBySemantic('accident.occurredAt') ?? 'accident_at';
    }
    final occurredAt =
        DeadlineCalculator.parseOccurredAt(workingDraft.answers[occurredKey]);
    if (occurredAt == null) return null;
    return DeadlineCalculator.daysRemaining(
      occurredAt: occurredAt,
      now: now,
      declarationDeadlineDays: declarationDeadlineDays,
    );
  }

  int missingRequiredSlotsCount() {
    final raw = schema;
    if (raw == null) return 0;
    final parsed = ClaimFormSchema.fromJson(raw);
    var missing = 0;
    for (final slot in parsed.evidenceStepSlots()) {
      if (!ConditionEvaluator.isVisible(slot.visibleIf, workingDraft.answers)) {
        continue;
      }
      final minRequired = slot.min ?? (slot.required ? 1 : 0);
      if (minRequired <= 0) continue;
      final attached = workingDraft.evidenceSlots[slot.key]?.length ?? 0;
      if (attached < minRequired) {
        missing++;
      }
    }
    return missing;
  }

  ClaimFormState copyWith({
    int? currentStep,
    ClaimDraft? committedDraft,
    ClaimDraft? workingDraft,
    Map<String, dynamic>? schema,
    int? declarationDeadlineDays,
    Map<String, String>? validationErrors,
    List<SchemaMigrationWarning>? migrationWarnings,
    Set<String>? newRequiredFields,
    bool? isLoading,
    bool? isSaving,
    bool? isSubmitting,
    bool? submissionSuccess,
    String? submittedDraftId,
    String? submittedClaimNumber,
    bool? submittedOffline,
  }) {
    return ClaimFormState(
      currentStep: currentStep ?? this.currentStep,
      committedDraft: committedDraft ?? this.committedDraft,
      workingDraft: workingDraft ?? this.workingDraft,
      schema: schema ?? this.schema,
      declarationDeadlineDays:
          declarationDeadlineDays ?? this.declarationDeadlineDays,
      validationErrors: validationErrors ?? this.validationErrors,
      migrationWarnings: migrationWarnings ?? this.migrationWarnings,
      newRequiredFields: newRequiredFields ?? this.newRequiredFields,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      submissionSuccess: submissionSuccess ?? this.submissionSuccess,
      submittedDraftId: submittedDraftId ?? this.submittedDraftId,
      submittedClaimNumber: submittedClaimNumber ?? this.submittedClaimNumber,
      submittedOffline: submittedOffline ?? this.submittedOffline,
    );
  }
}

class ClaimFormController extends StateNotifier<ClaimFormState> {
  ClaimFormController(this._ref, {String? draftId})
      : _autosaveDebouncer = Debouncer(const Duration(milliseconds: 800)),
        super(
          ClaimFormState(
            currentStep: 1,
            committedDraft: _createInitialDraft(
              draftId,
              _readOwnerUid(_ref),
              _readClock(_ref).now(),
            ),
            workingDraft: _createInitialDraft(
              draftId,
              _readOwnerUid(_ref),
              _readClock(_ref).now(),
            ).clone(),
            schema: cachedSchema,
            isLoading: true,
          ),
        ) {
    _initFuture = _initialize(draftId: draftId);
  }

  static Map<String, dynamic>? cachedSchema;
  static Set<String>? _cachedWilayaCodes;

  final Ref _ref;
  final Debouncer _autosaveDebouncer;
  late final Future<void> _initFuture;
  Future<void> _saveQueue = Future<void>.value();
  bool _hasDirtyChanges = false;

  Future<void> get initFuture => _initFuture;
  Future<void> get saveIdle => _saveQueue;

  int? get deadlineDaysLeft => state.deadlineDaysLeft(_clock.now());

  Clock get _clock => _readClock(_ref);

  Set<String> get _validWilayaCodes =>
      _cachedWilayaCodes ?? VehicleValidators.validWilayaCodes;

  static Clock _readClock(Ref ref) {
    try {
      return ref.read(clockProvider);
    } catch (_) {
      return const SystemClock();
    }
  }

  static String _readOwnerUid(Ref ref) {
    try {
      final uid = ref.read(sessionProvider).uid;
      if (uid.trim().isNotEmpty) return uid;
    } catch (_) {}
    return 'usr_driver_01';
  }

  static ClaimDraft _createInitialDraft(
    String? id,
    String driverUid,
    DateTime now,
  ) {
    final draftId = id ?? generateUuidV4();
    return ClaimDraft(
      id: draftId,
      driverUid: driverUid,
      clientRequestId: generateUuidV4(),
      answers: const {
        'party_side': 'A',
        'no_other_vehicle': false,
        'driver_is_insured': true,
        'other_damage': false,
        'gendarmerie_report': false,
        'police_report': false,
        'injuries': false,
        'vehicle_stolen': false,
        'vehicle_pledged': false,
        'heavy_vehicle': false,
        'towing_other': false,
      },
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<void> _initialize({String? draftId}) async {
    try {
      final schemaRepo = _ref.read(formSchemaRepositoryProvider);
      final latestRes = await schemaRepo.getLatestSchema();
      ClaimFormSchema parsedSchema;
      if (latestRes.valueOrNull != null) {
        parsedSchema = latestRes.valueOrNull!;
        cachedSchema = parsedSchema.rawJson;
      } else {
        if (cachedSchema == null) {
          final jsonStr = await rootBundle.loadString(
            'assets/forms/claim_form.v1.json',
          );
          cachedSchema = jsonDecode(jsonStr) as Map<String, dynamic>;
        }
        parsedSchema = ClaimFormSchema.fromJson(cachedSchema!);
      }

      var activeSchemaMap = parsedSchema.rawJson;
      state = state.copyWith(schema: activeSchemaMap);

      if (_cachedWilayaCodes == null) {
        try {
          final wilayas = await Wilaya.loadFromAsset();
          _cachedWilayaCodes = wilayas.map((w) => w.code).toSet();
        } catch (_) {}
      }

      ClaimDraft? existing;
      if (draftId != null) {
        final draftRepo = _ref.read(claimDraftRepositoryProvider);
        final res = await draftRepo.getDraftById(draftId);
        existing = res.valueOrNull;
      }

      if (existing != null) {
        var warnings = const <SchemaMigrationWarning>[];
        var newReq = const <String>{};
        var activeDraft = existing;

        if (existing.schemaVersion != parsedSchema.version) {
          final pinnedRes = await schemaRepo.getSchemaVersion(
            schemaId: existing.schemaId,
            version: existing.schemaVersion,
          );
          final pinnedSchema = pinnedRes.valueOrNull;
          if (pinnedSchema != null) {
            if (FormSchemaMigrator.isPinnedVersionAccepted(
              pinnedSchema,
              now: _clock.now(),
              latestVersion: parsedSchema.version,
            )) {
              activeSchemaMap = pinnedSchema.rawJson;
            } else {
              final mig = FormSchemaMigrator.migrate(
                fromSchema: pinnedSchema,
                toSchema: parsedSchema,
                draft: existing,
                now: _clock.now(),
              );
              activeDraft = mig.draft;
              warnings = mig.warnings;
              newReq = mig.newRequiredKeys;
              unawaited(_persistDraft(activeDraft));
            }
          }
        }

        final existingVehId = activeDraft.answers['vehicle']?.toString();
        var deadlineDays = 7;
        if (existingVehId != null && existingVehId.isNotEmpty) {
          try {
            final veh = (await _ref
                    .read(vehiclesRepositoryProvider)
                    .getVehicleById(existingVehId))
                .valueOrNull;
            if (veh != null) {
              deadlineDays = await _resolveDeadlineDays(veh.insurerId);
            }
          } catch (_) {}
        }
        state = state.copyWith(
          schema: activeSchemaMap,
          declarationDeadlineDays: deadlineDays,
          currentStep: activeDraft.currentStep.clamp(1, 11),
          committedDraft: activeDraft,
          workingDraft: activeDraft.clone(),
          migrationWarnings: warnings,
          newRequiredFields: newReq,
          isLoading: false,
        );
        return;
      }

      final updatedAnswers = Map<String, dynamic>.from(
        state.workingDraft.answers,
      );
      _applySchemaDefaults(parsedSchema, updatedAnswers);
      final deadlineDays = await _applyDefaultFromPrefills(
        parsedSchema,
        updatedAnswers,
      );

      final vehicleId = updatedAnswers['vehicle']?.toString();
      final newCommitted = state.committedDraft.copyWith(
        schemaId: parsedSchema.schemaId,
        schemaVersion: parsedSchema.version,
        vehicleId: vehicleId,
        answers: updatedAnswers,
      );
      state = state.copyWith(
        schema: activeSchemaMap,
        declarationDeadlineDays: deadlineDays,
        committedDraft: newCommitted,
        workingDraft: newCommitted.clone(),
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  void _applySchemaDefaults(
    ClaimFormSchema schema,
    Map<String, dynamic> target,
  ) {
    for (final section in schema.sections) {
      for (final item in section.items) {
        if (item.defaultValue != null && _isEmptyAnswer(target[item.key])) {
          target[item.key] = item.defaultValue;
        }
      }
    }
  }

  static bool _isEmptyAnswer(Object? val) {
    if (val == null) return true;
    if (val is String) return val.trim().isEmpty;
    if (val is List) return val.isEmpty;
    if (val is Map) return val.isEmpty;
    return false;
  }

  Future<int> _resolveDeadlineDays(String insurerId) async {
    try {
      final insurersRes =
          await _ref.read(insurersRepositoryProvider).getInsurers();
      final insurers = insurersRes.valueOrNull ?? const [];
      for (final ins in insurers) {
        if (ins.id == insurerId) {
          return ins.declarationDeadlineDays;
        }
      }
    } catch (_) {}
    return 7;
  }

  Future<int> _applyDefaultFromPrefills(
    ClaimFormSchema schema,
    Map<String, dynamic> target,
  ) async {
    Vehicle? primaryVeh;
    try {
      final vehiclesRepo = _ref.read(vehiclesRepositoryProvider);
      final primaryRes = await vehiclesRepo.getPrimaryVehicle();
      primaryVeh = primaryRes.valueOrNull;
    } catch (_) {}

    String? displayName;
    String? phone;
    try {
      final session = _ref.read(sessionProvider);
      if (session.isAuthenticated && session.displayName.trim().isNotEmpty) {
        displayName = session.displayName;
      }
      if (session.isAuthenticated) {
        final currentUser = _ref.read(authRepositoryProvider).currentUser;
        final rawPhone = currentUser?.phone?.trim();
        if (rawPhone != null && rawPhone.isNotEmpty) {
          phone = rawPhone;
        }
      }
    } catch (_) {}

    final now = _clock.now();
    for (final section in schema.sections) {
      for (final item in section.items) {
        final source = item.defaultFrom;
        if (source == null || !_isEmptyAnswer(target[item.key])) continue;
        switch (source) {
          case 'vehicle.primary':
            if (primaryVeh != null) target[item.key] = primaryVeh.id;
          case 'vehicle.insurerName':
            if (primaryVeh != null) target[item.key] = primaryVeh.insurerName;
          case 'vehicle.policyNumber':
            if (primaryVeh != null) target[item.key] = primaryVeh.policyNumber;
          case 'vehicle.policyExpiry':
            if (primaryVeh != null) {
              target[item.key] =
                  primaryVeh.policyExpiry.toIso8601String().substring(0, 10);
            }
          case 'user.displayName':
            if (displayName != null) target[item.key] = displayName;
          case 'user.phone':
            if (phone != null) target[item.key] = phone;
          case 'scene.capturedAt':
            target[item.key] = now.toIso8601String().substring(0, 16);
          case 'scene.location':
            target[item.key] = {
              'lat': 36.7538,
              'lng': 3.0588,
              'address': 'Rue Didouche Mourad, Algiers Centre',
              'accuracyM': 8.0,
            };
        }
      }
    }

    if (primaryVeh != null) {
      return _resolveDeadlineDays(primaryVeh.insurerId);
    }
    return 7;
  }

  Future<void> prefillFromSceneSession(String sceneId) async {
    await _initFuture;
    await _applySceneSessionPrefill(sceneId);
  }

  Future<void> _applySceneSessionPrefill(String sceneId) async {
    final sessionRes =
        await _ref.read(sceneSessionRepositoryProvider).getSessionById(sceneId);
    final session = sessionRes.valueOrNull;
    if (session == null) return;

    final storageRepo = _ref.read(storageRepositoryProvider);
    final itemsRes = await storageRepo.getEvidenceItems();
    final scenePhotoIds = (itemsRes.valueOrNull ?? const [])
        .where((e) => e.sceneId == sceneId)
        .map((e) => e.id)
        .toList();

    final updatedAnswers = Map<String, dynamic>.from(
      state.workingDraft.answers,
    );
    updatedAnswers['accident_at'] =
        session.createdAt.toIso8601String().substring(0, 16);
    if (session.lat != null && session.lng != null) {
      updatedAnswers['accident_location'] = {
        'lat': session.lat,
        'lng': session.lng,
        'address': '${session.lat!.toStringAsFixed(4)}, '
            '${session.lng!.toStringAsFixed(4)}',
        if (session.accuracyM != null) 'accuracyM': session.accuracyM,
      };
    }

    final updatedSlots = Map<String, List<String>>.from(
      state.workingDraft.evidenceSlots,
    );
    if (scenePhotoIds.isNotEmpty) {
      final existing = List<String>.from(updatedSlots['scene_photos'] ?? []);
      for (final id in scenePhotoIds) {
        if (!existing.contains(id)) existing.add(id);
      }
      updatedSlots['scene_photos'] = existing;
    }

    final newCommitted = state.committedDraft.copyWith(
      answers: updatedAnswers,
      evidenceSlots: updatedSlots,
      updatedAt: _clock.now(),
    );
    state = state.copyWith(
      committedDraft: newCommitted,
      workingDraft: newCommitted.clone(),
    );
    await _persistDraft(newCommitted);

    for (final id in scenePhotoIds) {
      await storageRepo.linkEvidence(
        evidenceId: id,
        slotKey: 'scene_photos',
        draftId: newCommitted.id,
      );
    }

    await _ref.read(sceneSessionRepositoryProvider).markAttached(sceneId);
  }

  void setAnswer(String key, dynamic value) {
    if (key == 'vehicle' && value is String) {
      unawaited(selectVehicle(value));
      return;
    }
    final updated = Map<String, dynamic>.from(state.workingDraft.answers);
    updated[key] = value;
    state = state.copyWith(
      workingDraft: state.workingDraft.copyWith(
        answers: updated,
        updatedAt: _clock.now(),
      ),
      validationErrors: Map<String, String>.from(state.validationErrors)
        ..remove(key),
    );
    _scheduleAutosave();
  }

  Future<void> selectVehicle(String vehicleId) async {
    final updated = Map<String, dynamic>.from(state.workingDraft.answers);
    updated['vehicle'] = vehicleId;
    var deadlineDays = state.declarationDeadlineDays;

    try {
      final vehiclesRepo = _ref.read(vehiclesRepositoryProvider);
      final res = await vehiclesRepo.getVehicleById(vehicleId);
      final veh = res.valueOrNull;
      if (veh != null) {
        updated['insurer_name'] = veh.insurerName;
        updated['policy_number'] = veh.policyNumber;
        updated['certificate_valid_to'] =
            veh.policyExpiry.toIso8601String().substring(0, 10);
        deadlineDays = await _resolveDeadlineDays(veh.insurerId);
      }
    } catch (_) {}

    state = state.copyWith(
      declarationDeadlineDays: deadlineDays,
      workingDraft: state.workingDraft.copyWith(
        vehicleId: vehicleId,
        answers: updated,
        updatedAt: _clock.now(),
      ),
      validationErrors: Map<String, String>.from(state.validationErrors)
        ..remove('vehicle'),
    );
    _scheduleAutosave();
  }

  void setDeclaration({required bool accepted}) {
    final updatedAnswers = Map<String, dynamic>.from(state.workingDraft.answers)
      ..['declaration_accepted'] = accepted;
    state = state.copyWith(
      workingDraft: state.workingDraft.copyWith(
        declarationAccepted: accepted,
        answers: updatedAnswers,
        updatedAt: _clock.now(),
      ),
    );
    _scheduleAutosave();
  }

  void setSignature(List<List<double>> strokes) {
    final updatedAnswers = Map<String, dynamic>.from(state.workingDraft.answers)
      ..['signature'] = strokes;
    state = state.copyWith(
      workingDraft: state.workingDraft.copyWith(
        signatureStrokes: strokes,
        answers: updatedAnswers,
        updatedAt: _clock.now(),
      ),
      validationErrors: Map<String, String>.from(state.validationErrors)
        ..remove('signature'),
    );
    _scheduleAutosave();
  }

  void setSignatureData(Map<String, dynamic>? data) {
    final updatedAnswers = Map<String, dynamic>.from(
      state.workingDraft.answers,
    );
    if (data == null) {
      updatedAnswers.remove('signature');
    } else {
      updatedAnswers['signature'] = data;
    }
    state = state.copyWith(
      workingDraft: state.workingDraft.copyWith(
        signatureData: data,
        clearSignature: data == null,
        answers: updatedAnswers,
        updatedAt: _clock.now(),
      ),
      validationErrors: Map<String, String>.from(state.validationErrors)
        ..remove('signature'),
    );
    _scheduleAutosave();
  }

  void addGroupEntry(String groupKey) {
    final groups = Map<String, List<Map<String, dynamic>>>.from(
      state.workingDraft.groups.map(
        (k, v) => MapEntry(k, v.map(Map<String, dynamic>.from).toList()),
      ),
    );
    final entries = groups[groupKey] ?? <Map<String, dynamic>>[];
    entries.add(<String, dynamic>{});
    groups[groupKey] = entries;

    final errors = Map<String, String>.from(state.validationErrors)
      ..remove(groupKey);
    state = state.copyWith(
      workingDraft: state.workingDraft.copyWith(
        groups: groups,
        updatedAt: _clock.now(),
      ),
      validationErrors: errors,
    );
    _scheduleAutosave();
  }

  void updateGroupEntryField(
    String groupKey,
    int index,
    String fieldKey,
    dynamic value,
  ) {
    final groups = Map<String, List<Map<String, dynamic>>>.from(
      state.workingDraft.groups.map(
        (k, v) => MapEntry(k, v.map(Map<String, dynamic>.from).toList()),
      ),
    );
    final entries = groups[groupKey] ?? <Map<String, dynamic>>[];
    if (index < 0 || index >= entries.length) return;
    entries[index][fieldKey] = value;
    groups[groupKey] = entries;

    final errors = Map<String, String>.from(state.validationErrors)
      ..remove('$groupKey.$index.$fieldKey')
      ..remove(groupKey);
    state = state.copyWith(
      workingDraft: state.workingDraft.copyWith(
        groups: groups,
        updatedAt: _clock.now(),
      ),
      validationErrors: errors,
    );
    _scheduleAutosave();
  }

  void removeGroupEntry(String groupKey, int index) {
    final groups = Map<String, List<Map<String, dynamic>>>.from(
      state.workingDraft.groups.map(
        (k, v) => MapEntry(k, v.map(Map<String, dynamic>.from).toList()),
      ),
    );
    final entries = groups[groupKey];
    if (entries == null || index < 0 || index >= entries.length) return;
    entries.removeAt(index);
    groups[groupKey] = entries;

    final errors = Map<String, String>.from(state.validationErrors)
      ..removeWhere((k, _) => k == groupKey || k.startsWith('$groupKey.'));
    state = state.copyWith(
      workingDraft: state.workingDraft.copyWith(
        groups: groups,
        updatedAt: _clock.now(),
      ),
      validationErrors: errors,
    );
    _scheduleAutosave();
  }

  Future<void> addEvidence(String slotKey, String evidenceId) async {
    final currentSlots = Map<String, List<String>>.from(
      state.workingDraft.evidenceSlots,
    );
    final list = List<String>.from(currentSlots[slotKey] ?? []);
    if (!list.contains(evidenceId)) {
      list.add(evidenceId);
      currentSlots[slotKey] = list;
      state = state.copyWith(
        workingDraft: state.workingDraft.copyWith(
          evidenceSlots: currentSlots,
          updatedAt: _clock.now(),
        ),
        validationErrors: Map<String, String>.from(state.validationErrors)
          ..remove(slotKey),
      );
      final snapshot = state.workingDraft.copyWith(
        currentStep: state.currentStep,
      );
      await (_saveQueue = _saveQueue.then((_) async {
        try {
          await _ref.read(claimDraftRepositoryProvider).saveDraft(snapshot);
          await _ref.read(storageRepositoryProvider).linkEvidence(
                evidenceId: evidenceId,
                slotKey: slotKey,
                draftId: snapshot.id,
              );
          await _syncDeadlineReminder(snapshot);
        } catch (_) {}
      }));
    }
  }

  Future<void> removeEvidence(String slotKey, String evidenceId) async {
    final currentSlots = Map<String, List<String>>.from(
      state.workingDraft.evidenceSlots,
    );
    final list = List<String>.from(currentSlots[slotKey] ?? []);
    list.remove(evidenceId);
    currentSlots[slotKey] = list;
    state = state.copyWith(
      workingDraft: state.workingDraft.copyWith(
        evidenceSlots: currentSlots,
        updatedAt: _clock.now(),
      ),
    );
    final snapshot = state.workingDraft.copyWith(
      currentStep: state.currentStep,
    );
    await (_saveQueue = _saveQueue.then((_) async {
      try {
        await _ref.read(storageRepositoryProvider).unlinkEvidence(
              evidenceId: evidenceId,
              slotKey: slotKey,
              draftId: snapshot.id,
            );
        await _ref.read(claimDraftRepositoryProvider).saveDraft(snapshot);
      } catch (_) {}
    }));
  }

  bool isItemVisible(Map<String, dynamic> item) {
    return ConditionEvaluator.isRawVisible(
      item['visibleIf'],
      state.workingDraft.answers,
    );
  }

  bool validateCurrentStep() {
    if (_ref.read(appEnvProvider).isProto) {
      if (state.validationErrors.isNotEmpty) {
        state = state.copyWith(validationErrors: const {});
      }
      return true;
    }

    final schema = state.schema;
    if (schema == null) return true;

    final errors = ClaimFormValidator.validateStep(
      state.currentStep,
      schema,
      state.workingDraft,
      validWilayaCodes: _validWilayaCodes,
      now: _clock.now(),
    );
    state = state.copyWith(validationErrors: errors);
    return errors.isEmpty;
  }

  void nextStep() {
    if (!validateCurrentStep()) return;

    if (state.currentStep < 11) {
      _autosaveDebouncer.cancel();
      _hasDirtyChanges = false;
      final next = state.currentStep + 1;

      final newCommitted = state.workingDraft.clone().copyWith(
            currentStep: next,
            updatedAt: _clock.now(),
          );
      state = state.copyWith(
        currentStep: next,
        committedDraft: newCommitted,
        workingDraft: newCommitted.clone(),
        validationErrors: const {},
      );
      unawaited(_persistDraft(newCommitted));
    }
  }

  void previousStep() {
    if (state.currentStep > 1) {
      _autosaveDebouncer.cancel();
      _hasDirtyChanges = false;
      final prev = state.currentStep - 1;
      final restored = state.committedDraft.clone().copyWith(
            currentStep: prev,
            updatedAt: _clock.now(),
          );

      state = state.copyWith(
        currentStep: prev,
        committedDraft: restored,
        workingDraft: restored.clone(),
        validationErrors: const {},
      );
      unawaited(_persistDraft(restored));
    }
  }

  void goToStep(int step) {
    if (step >= 1 && step <= 11) {
      _autosaveDebouncer.cancel();
      _hasDirtyChanges = false;
      final updatedCommitted = state.committedDraft.clone().copyWith(
            currentStep: step,
            updatedAt: _clock.now(),
          );
      state = state.copyWith(
        currentStep: step,
        committedDraft: updatedCommitted,
        workingDraft: updatedCommitted.clone(),
        validationErrors: const {},
      );
      unawaited(_persistDraft(updatedCommitted));
    }
  }

  Future<void> flushAutosave() async {
    _autosaveDebouncer.cancel();
    if (!_hasDirtyChanges && state.currentStep == 1) {

      final toSave = state.workingDraft.copyWith(
        currentStep: state.currentStep,
        updatedAt: _clock.now(),
      );
      await _persistDraft(toSave);
      state = state.copyWith(committedDraft: toSave.clone());
      return;
    }
    _hasDirtyChanges = false;
    final toSave = state.workingDraft.copyWith(
      currentStep: state.currentStep,
      updatedAt: _clock.now(),
    );
    await _persistDraft(toSave);
    state = state.copyWith(committedDraft: toSave.clone());
  }

  void cancelPendingAutosave() {
    _autosaveDebouncer.cancel();
  }

  Future<void> discardDraft() async {
    _autosaveDebouncer.cancel();
    _hasDirtyChanges = false;
    final draftId = state.committedDraft.id;
    await _ref.read(claimDraftRepositoryProvider).deleteDraft(draftId);
    try {
      await _ref
          .read(deadlineNotificationServiceProvider)
          .cancelForTarget('draft:$draftId');
    } catch (_) {}
  }

  void _scheduleAutosave() {
    _hasDirtyChanges = true;
    _autosaveDebouncer.run(() {
      _hasDirtyChanges = false;
      final snapshot = state.workingDraft.copyWith(
        currentStep: state.currentStep,
        updatedAt: _clock.now(),
      );
      unawaited(_persistDraft(snapshot));
    });
  }

  Future<void> _persistDraft(ClaimDraft draft) {
    return _saveQueue = _saveQueue.then((_) async {
      try {
        await _ref.read(claimDraftRepositoryProvider).saveDraft(draft);
        await _syncDeadlineReminder(draft);
      } catch (_) {}
    });
  }

  Future<void> _syncDeadlineReminder(ClaimDraft draft) async {
    try {
      var occurredKey = 'accident_at';
      final schema = state.schema;
      if (schema != null) {
        final parsed = ClaimFormSchema.fromJson(schema);
        occurredKey =
            parsed.fieldKeyBySemantic('accident.occurredAt') ?? 'accident_at';
      }
      final occurredAt =
          DeadlineCalculator.parseOccurredAt(draft.answers[occurredKey]);
      if (occurredAt == null) return;
      final deadlineAt = DeadlineCalculator.computeDeadline(
        occurredAt: occurredAt,
        declarationDeadlineDays: state.declarationDeadlineDays,
      );
      await _ref.read(deadlineNotificationServiceProvider).scheduleForTarget(
            targetId: 'draft:${draft.id}',
            deadlineAt: deadlineAt,
            deepLinkRoute: '/claims/draft/${draft.id}',
          );
    } catch (_) {}
  }

  Future<void> submitClaim() async {
    if (state.isSubmitting || state.submissionSuccess) return;
    if (!validateCurrentStep()) return;

    _autosaveDebouncer.cancel();
    _hasDirtyChanges = false;
    state = state.copyWith(isSubmitting: true);

    final res = await _ref.read(claimSubmissionFacadeProvider).enqueueAndSubmit(
          draft: state.workingDraft,
          schema: state.schema,
          validWilayaCodes: _validWilayaCodes,
        );

    res.when(
      ok: (launch) {
        final frozen = state.workingDraft.clone().copyWith(
              status: _ref.read(appEnvProvider).isProto ? 'sent' : 'queued',
              currentStep: 11,
              clientRequestId: launch.clientRequestId,
              updatedAt: _clock.now(),
            );
        state = state.copyWith(
          committedDraft: frozen,
          workingDraft: frozen.clone(),
          isSubmitting: false,
          submissionSuccess: true,
          submittedDraftId: launch.draftId,
          submittedClaimNumber: launch.claimNumber,
          submittedOffline: launch.isQueuedOffline,
        );
      },
      err: (failure) {
        if (failure is ValidationFailure) {
          final stepStr = failure.fields['_step'];
          final badStep = int.tryParse(stepStr ?? '') ?? state.currentStep;
          final cleaned = Map<String, String>.from(failure.fields)
            ..remove('_step');
          state = state.copyWith(
            isSubmitting: false,
            currentStep: badStep,
            validationErrors: cleaned,
          );
          return;
        }
        state = state.copyWith(
          isSubmitting: false,
          validationErrors: const {'signature': 'Could not submit claim'},
        );
      },
    );
  }

  @override
  void dispose() {
    _autosaveDebouncer.cancel();
    super.dispose();
  }
}

final claimFormControllerProvider = StateNotifierProvider.autoDispose
    .family<ClaimFormController, ClaimFormState, String?>((ref, draftId) {
  return ClaimFormController(ref, draftId: draftId);
});
