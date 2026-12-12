import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/result/result.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/vehicles/application/vehicles_providers.dart';
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

class Dr04VehicleFormScreen extends ConsumerStatefulWidget {
  const Dr04VehicleFormScreen({super.key, this.vehicleId});

  final String? vehicleId;

  @override
  ConsumerState<Dr04VehicleFormScreen> createState() =>
      _Dr04VehicleFormScreenState();
}

class _Dr04VehicleFormScreenState extends ConsumerState<Dr04VehicleFormScreen> {
  final _plateController = TextEditingController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _inspectionController = TextEditingController();
  final _policyNumberController = TextEditingController();
  final _policyExpiresController = TextEditingController();

  String _selectedInsurer = 'Assurances Atlas';
  bool _isPrimary = false;
  DateTime? _policyExpiryDate;
  bool _isSubmitting = false;

  String? _plateError;
  String? _makeError;
  String? _modelError;
  String? _yearError;
  String? _policyError;
  String? _expiryError;

  static const _insurers = [
    'Assurances Atlas',
    'SAA Assurances',
    'CAAT Assurances',
    'CAAR',
    'CIAR',
    'CASH Assurances',
    'Trust Assurances',
    'Alliance Assurances',
    'AXA Assurances',
  ];

  static const _insurerMap = {
    'Assurances Atlas': 'ins_atlas',
    'SAA Assurances': 'ins_saa',
    'CAAT Assurances': 'ins_caat',
    'CAAR': 'ins_caar',
    'CIAR': 'ins_ciar',
    'CASH Assurances': 'ins_cash',
    'Trust Assurances': 'ins_trust',
    'Alliance Assurances': 'ins_alliance',
    'AXA Assurances': 'ins_axa',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadVehicleData());
  }

  Future<void> _loadVehicleData() async {
    if (widget.vehicleId != null) {
      final repo = ref.read(vehiclesRepositoryProvider);
      final result = await repo.getVehicleById(widget.vehicleId!);
      final vehicle = result.valueOrNull;
      if (vehicle != null && mounted) {
        setState(() {
          _plateController.text =
              VehicleValidators.formatPlateForDisplay(vehicle.plate);
          _makeController.text = vehicle.make;
          _modelController.text = vehicle.model;
          _yearController.text = vehicle.year.toString();
          if (_insurers.contains(vehicle.insurerName)) {
            _selectedInsurer = vehicle.insurerName;
          } else {
            final matched = _insurerMap.entries.firstWhere(
              (e) => e.value == vehicle.insurerId,
              orElse: () => MapEntry(_insurers.first, ''),
            );
            _selectedInsurer = matched.key;
          }
          _policyNumberController.text = vehicle.policyNumber;
          _policyExpiryDate = vehicle.policyExpiry;
          _policyExpiresController.text =
              '${vehicle.policyExpiry.day.toString().padLeft(2, '0')}/'
              '${vehicle.policyExpiry.month.toString().padLeft(2, '0')}/'
              '${vehicle.policyExpiry.year}';
          _isPrimary = vehicle.isPrimary;
        });
      }
    }
  }

  @override
  void dispose() {
    _plateController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _inspectionController.dispose();
    _policyNumberController.dispose();
    _policyExpiresController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _policyExpiryDate ?? now.add(const Duration(days: 180)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() {
        _policyExpiryDate = picked;
        _policyExpiresController.text =
            '${picked.day.toString().padLeft(2, '0')}/'
            '${picked.month.toString().padLeft(2, '0')}/'
            '${picked.year}';
        _expiryError = null;
      });
    }
  }

  bool _validate() {
    final l10n = AppLocalizations.of(context);
    final rawPlate = _plateController.text.trim();
    if (rawPlate.isEmpty || VehicleValidators.validatePlate(rawPlate) != null) {
      _plateError = l10n?.dr04ErrorPlate ??
          'Please enter a valid plate (e.g. 12345 116 16)';
    } else {
      _plateError = null;
    }

    if (VehicleValidators.validateMake(_makeController.text) != null) {
      _makeError = l10n?.dr04ErrorMake ?? 'Make is required';
    } else {
      _makeError = null;
    }

    if (VehicleValidators.validateModel(_modelController.text) != null) {
      _modelError = l10n?.dr04ErrorModel ?? 'Model is required';
    } else {
      _modelError = null;
    }

    final yearVal = int.tryParse(_yearController.text.trim());
    if (VehicleValidators.validateYear(yearVal) != null) {
      _yearError = l10n?.dr04ErrorYear ?? 'Please enter a valid year';
    } else {
      _yearError = null;
    }

    if (VehicleValidators.validatePolicyNumber(_policyNumberController.text) !=
        null) {
      _policyError = l10n?.dr04ErrorPolicy ?? 'Policy number is required';
    } else {
      _policyError = null;
    }

    if (VehicleValidators.validatePolicyExpiry(_policyExpiryDate) != null) {
      _expiryError = l10n?.dr04ErrorExpiry ?? 'Expiry date is required';
    } else {
      _expiryError = null;
    }

    final valid = _plateError == null &&
        _makeError == null &&
        _modelError == null &&
        _yearError == null &&
        _policyError == null &&
        _expiryError == null;

    setState(() {});
    return valid;
  }

  Future<void> _submit() async {
    if (!_validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please correct the errors in the form before saving.'),
          backgroundColor: Color(0xFFB91C1C),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final now = DateTime.now();
    final isEditing = widget.vehicleId != null;
    final existing = isEditing
        ? ref.read(vehicleByIdProvider(widget.vehicleId!))
        : null;

    final normalizedPlate =
        VehicleValidators.normalizePlate(_plateController.text);

    final authUser = ref.read(authRepositoryProvider).currentUser;
    final session = ref.read(sessionProvider);
    final currentUid = (authUser?.uid.isNotEmpty ?? false)
        ? authUser!.uid
        : (session.userId.isNotEmpty ? session.userId : 'usr_driver_01');

    final ownerUid = existing?.ownerUid ?? currentUid;
    final insurerId = _insurerMap[_selectedInsurer] ?? 'ins_atlas';

    final vehicle = Vehicle(
      id: widget.vehicleId ?? 'veh_${now.millisecondsSinceEpoch}',
      ownerUid: ownerUid,
      plate: normalizedPlate,
      make: _makeController.text.trim(),
      model: _modelController.text.trim(),
      year: int.parse(_yearController.text.trim()),
      insurerId: insurerId,
      insurerName: _selectedInsurer,
      policyNumber: _policyNumberController.text.trim(),
      policyExpiry: _policyExpiryDate!,
      verificationStatus: existing?.verificationStatus ??
          VehicleVerificationStatus.unverified,
      isPrimary: _isPrimary,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    final result = await ref
        .read(vehiclesControllerProvider.notifier)
        .saveVehicle(vehicle);

    if (mounted) {
      setState(() => _isSubmitting = false);
      if (result.isOk) {
        ref.invalidate(homeSummaryProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing
                  ? 'Vehicle updated successfully'
                  : 'Vehicle saved successfully',
            ),
            backgroundColor: Colors.green.shade700,
          ),
        );
        context.pop();
      } else {
        final failure = (result as Err).failure;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              failure.cause?.toString() ??
                  'Failed to save vehicle: ${failure.code}',
            ),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = widget.vehicleId != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => context.pop(),
                    borderRadius: AppRadius.card,
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.card,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.chevron_left_rounded,
                        color: AppColors.ink,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    isEditing
                        ? (l10n?.dr04TitleEdit ?? 'Edit vehicle')
                        : (l10n?.dr04TitleAdd ?? 'Add a vehicle'),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                children: [

                  AppTextField(
                    controller: _plateController,
                    label: l10n?.dr04PlateNumber ?? 'Plate number',
                    hint: l10n?.dr04PlateHint ?? '12345 116 16',
                    errorText: _plateError,
                    keyboardType: TextInputType.text,
                    onChanged: (_) {
                      if (_plateError != null) {
                        setState(() {
                          final rawPlate = _plateController.text.trim();
                          final isInvalid = rawPlate.isEmpty ||
                              VehicleValidators.validatePlate(rawPlate) != null;
                          _plateError = isInvalid
                              ? (l10n?.dr04ErrorPlate ??
                                  'Please enter a valid plate '
                                      '(e.g. 12345 116 16)')
                              : null;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _makeController,
                          label: l10n?.dr04Make ?? 'Make',
                          hint: l10n?.dr04MakeHint ?? 'Renault',
                          errorText: _makeError,
                          onChanged: (_) {
                            if (_makeError != null) {
                              setState(() {
                                final err = VehicleValidators.validateMake(
                                  _makeController.text,
                                );
                                _makeError = err != null
                                    ? (l10n?.dr04ErrorMake ??
                                        'Make is required')
                                    : null;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          controller: _modelController,
                          label: l10n?.dr04Model ?? 'Model',
                          hint: l10n?.dr04ModelHint ?? 'Clio',
                          errorText: _modelError,
                          onChanged: (_) {
                            if (_modelError != null) {
                              setState(() {
                                final err = VehicleValidators.validateModel(
                                  _modelController.text,
                                );
                                _modelError = err != null
                                    ? (l10n?.dr04ErrorModel ??
                                        'Model is required')
                                    : null;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _yearController,
                          label: l10n?.dr04Year ?? 'Year',
                          hint: l10n?.dr04YearHint ?? '2021',
                          keyboardType: TextInputType.number,
                          errorText: _yearError,
                          onChanged: (_) {
                            if (_yearError != null) {
                              setState(() {
                                final y =
                                    int.tryParse(_yearController.text.trim());
                                _yearError =
                                    VehicleValidators.validateYear(y) != null
                                        ? (l10n?.dr04ErrorYear ??
                                            'Please enter a valid year')
                                        : null;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppTextField(
                          controller: _inspectionController,
                          label: l10n?.dr04TechInspection ??
                              'Technical inspection (optional)',
                          hint: l10n?.dr04TechInspectionHint ?? 'dd/mm/yyyy',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n?.dr04InsuranceCompany ?? 'Insurance company',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: AppRadius.input,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedInsurer,
                            isExpanded: true,
                            icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: AppColors.textSecondary,
                            ),
                            items: _insurers.map((ins) {
                              return DropdownMenuItem(
                                value: ins,
                                child: Text(
                                  ins,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _selectedInsurer = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: _policyNumberController,
                          label: l10n?.dr04PolicyNumber ?? 'Policy number',
                          hint: l10n?.dr04PolicyNumberHint ?? 'POL-2041',
                          errorText: _policyError,
                          onChanged: (_) {
                            if (_policyError != null) {
                              setState(() {
                                final err =
                                    VehicleValidators.validatePolicyNumber(
                                  _policyNumberController.text,
                                );
                                _policyError = err != null
                                    ? (l10n?.dr04ErrorPolicy ??
                                        'Policy number is required')
                                    : null;
                              });
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: GestureDetector(
                          onTap: _pickExpiryDate,
                          child: AbsorbPointer(
                            child: AppTextField(
                              controller: _policyExpiresController,
                              label: l10n?.dr04PolicyExpires ??
                                  'Policy expires',
                              hint: l10n?.dr04PolicyExpiresHint ??
                                  '30/09/2026',
                              errorText: _expiryError,
                              suffixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n?.dr04PrimaryVehicle ?? 'Primary vehicle',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n?.dr04PrimarySubtitle ??
                                    'Used first when you start a claim.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isPrimary,
                          activeColor: AppColors.blue,
                          onChanged: (val) => setState(() => _isPrimary = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          l10n?.dr04FooterNotice ??
                              'Your insurer will verify this policy.'
                              ' Changing the insurer or policy resets'
                              ' verification.',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  AppButton(
                    label: l10n?.dr04SaveButton ?? 'Save vehicle',
                    isLoading: _isSubmitting,
                    onPressed: _submit,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
