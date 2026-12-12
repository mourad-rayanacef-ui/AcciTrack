import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/core_providers.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/utils/dz_phone.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/core/widgets/skeleton.dart';
import 'package:mobile/features/claims/domain/form_engine/form_schema.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/impact_picker.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/signature_pad.dart';
import 'package:mobile/features/claims/presentation/widgets/custom_fields/sketch_pad.dart'
    deferred as sketch_lib;
import 'package:mobile/features/vehicles/domain/entities/vehicle.dart';
import 'package:mobile/features/vehicles/domain/entities/wilaya.dart';
import 'package:mobile/features/vehicles/domain/validators/vehicle_validators.dart';

typedef FieldWidgetFactory = FormFieldFactory;

final claimWilayasProvider = FutureProvider<List<Wilaya>>(
  (ref) => Wilaya.loadFromAsset(),
);

class FormFieldFactory {
  const FormFieldFactory._();

  static Widget buildField({
    required BuildContext context,
    required WidgetRef ref,
    required Map<String, dynamic> item,
    required dynamic currentValue,
    required void Function(String key, dynamic value) onAnswerChanged,
    String? errorMessage,
    Map<String, String> allErrors = const {},
    VoidCallback? onAddGroupEntry,
    void Function(int index, String fieldKey, dynamic value)?
        onGroupEntryChanged,
    void Function(int index)? onRemoveGroupEntry,
  }) {
    final key = item['key'] as String? ?? '';
    final type = item['type'] as String? ?? 'text';
    final localeCode =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final logger = ref.read(loggerProvider);

    String resolveText(Object? raw, String ctxKey) {
      return LocalizedText.fromJson(raw).resolve(
        localeCode,
        contextKey: ctxKey,
        onFallback: (k, req, fb) {
          logger.info(
            'Form label fallback',
            {'key': k, 'requested': req, 'fallback': fb},
          );
        },
      );
    }

    final rawLabel = resolveText(item['label'], 'label:$key');
    final label = rawLabel.isNotEmpty ? rawLabel : key;
    final rawHint = resolveText(item['hint'], 'hint:$key');
    final hint = rawHint.isNotEmpty ? rawHint : null;
    final isReadOnly = item['readOnly'] == true;
    final validationMap = item['validation'] is Map
        ? Map<String, dynamic>.from(item['validation'] as Map)
        : const <String, dynamic>{};
    final maxLength = (validationMap['maxLength'] as num?)?.toInt();

    switch (type) {
      case 'infoText':
        final rawInfo = resolveText(item['text'], 'text:$key');
        final infoText = rawInfo.isNotEmpty ? rawInfo : label;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  infoText,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );

      case 'boolean':
        final requiresExplicitChoice =
            item['required'] == true && item['defaultValue'] == null;
        if (requiresExplicitChoice) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: AppTypography.label),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  _buildOptionChip(
                    label: 'Yes',
                    isSelected: currentValue == true,
                    onSelected: (selected) {
                      if (selected) onAnswerChanged(key, true);
                    },
                  ),
                  _buildOptionChip(
                    label: 'No',
                    isSelected: currentValue == false,
                    onSelected: (selected) {
                      if (selected) onAnswerChanged(key, false);
                    },
                  ),
                ],
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  errorMessage,
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
              ],
            ],
          );
        }
        final boolVal = currentValue == true;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(
                  color:
                      errorMessage != null ? AppColors.error : AppColors.border,
                ),
              ),
              child: SwitchListTile(
                value: boolVal,
                onChanged: (val) => onAnswerChanged(key, val),
                title: Text(label, style: AppTypography.bodySmall),
                subtitle: (hint != null && hint.isNotEmpty)
                    ? Text(
                        hint,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      )
                    : null,
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorMessage,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        );

      case 'singleSelect':
        if (item['optionsFrom'] == 'wilayas') {
          return _WilayaDropdownField(
            fieldKey: key,
            label: label,
            hint: hint,
            currentValue: currentValue?.toString(),
            errorMessage: errorMessage,
            onChanged: (val) => onAnswerChanged(key, val),
          );
        }
        final rawOptions = item['options'] as List?;
        final options = rawOptions?.cast<Map<String, dynamic>>() ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: [
                for (final opt in options)
                  _buildOptionChip(
                    label: resolveText(
                      opt['label'],
                      'opt:$key:${opt['value']}',
                    ),
                    isSelected: currentValue == opt['value'],
                    onSelected: (selected) {
                      if (selected) {
                        onAnswerChanged(key, opt['value']);
                      }
                    },
                  ),
              ],
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorMessage,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        );

      case 'multiSelect':
        final rawMulti = item['options'] as List?;
        final options = rawMulti?.cast<Map<String, dynamic>>() ?? [];
        final selectedList = List<String>.from(
          currentValue is List ? currentValue : const <String>[],
        );
        final showCount = item['showCount'] == true;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: AppTypography.label)),
                if (showCount)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: AppRadius.badge,
                    ),
                    child: Text(
                      '${selectedList.length} / ${options.length}',
                      style: AppTypography.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
              ],
            ),
            if (hint != null && hint.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                hint,
                style: AppTypography.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: BorderSide(
                  color:
                      errorMessage != null ? AppColors.error : AppColors.border,
                ),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < options.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _buildMultiSelectItem(
                      item: options[i],
                      labelText: resolveText(
                        options[i]['label'],
                        'opt:$key:${options[i]['value']}',
                      ),
                      isSelected: selectedList.contains(options[i]['value']),
                      onToggled: (checked) {
                        final updated = List<String>.from(selectedList);
                        final val = options[i]['value'].toString();
                        if (checked) {
                          if (!updated.contains(val)) updated.add(val);
                        } else {
                          updated.remove(val);
                        }
                        onAnswerChanged(key, updated);
                      },
                    ),
                  ],
                ],
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorMessage,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        );

      case 'vehicleRef':
        return _VehicleRefPicker(
          currentValue: currentValue?.toString(),
          errorMessage: errorMessage,
          onSelected: (vehId) => onAnswerChanged(key, vehId),
        );

      case 'location':
        final locMap = currentValue is Map ? currentValue : null;
        final address = locMap?['address']?.toString() ?? 'Select location';
        final lat = (locMap?['lat'] as num?)?.toDouble() ?? 36.7538;
        final lng = (locMap?['lng'] as num?)?.toDouble() ?? 3.0588;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color:
                      errorMessage != null ? AppColors.error : AppColors.border,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          address,
                          style: AppTypography.bodySmall.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${lat.toStringAsFixed(4)}° N, '
                          '${lng.toStringAsFixed(4)}° E',
                          style: AppTypography.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () async {
                      final picked = await context.push<Map<String, dynamic>>(
                        '/location-picker',
                        extra: {
                          'lat': lat,
                          'lng': lng,
                          'address': address,
                        },
                      );
                      if (picked != null) {
                        onAnswerChanged(key, picked);
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                      ),
                    ),
                    child: const Text('Change'),
                  ),
                ],
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorMessage,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        );

      case 'impactPoint':
        final initialZone = currentValue is Map
            ? currentValue['zone']?.toString()
            : currentValue?.toString();
        final initialKind = currentValue is Map
            ? (currentValue['kind']?.toString() ?? 'car')
            : 'car';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            RepaintBoundary(
              child: ImpactPicker(
                initialZone: initialZone,
                initialKind: initialKind,
                onChanged: (point) => onAnswerChanged(key, point),
              ),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorMessage,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        );

      case 'sketch':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            _DeferredSketchField(
              initialData: currentValue,
              onChanged: (sketchData) => onAnswerChanged(key, sketchData),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorMessage,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        );

      case 'signature':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            SignaturePad(
              initialData: currentValue,
              onChanged: (val) => onAnswerChanged(key, val),
            ),
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorMessage,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        );

      case 'group':
        final entries = currentValue is List
            ? currentValue
                .whereType<Map<Object?, Object?>>()
                .map(Map<String, dynamic>.from)
                .toList()
            : const <Map<String, dynamic>>[];
        final subItems =
            (item['items'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
        final maxEntries = item['max'] as int?;
        return _GroupFieldEditor(
          groupKey: key,
          label: label,
          entries: entries,
          subItems: subItems,
          maxEntries: maxEntries,
          errorMessage: errorMessage,
          allErrors: allErrors,
          onAddEntry: onAddGroupEntry,
          onEntryChanged: onGroupEntryChanged,
          onRemoveEntry: onRemoveGroupEntry,
        );

      case 'textarea':
        return _CounterTextField(
          initialValue: currentValue?.toString(),
          label: label,
          hint: hint,
          maxLines: 4,
          maxLength: maxLength,
          readOnly: isReadOnly,
          errorText: errorMessage,
          onChanged: (val) => onAnswerChanged(key, val),
        );

      case 'integer':
        return AppTextField(
          initialValue: currentValue?.toString(),
          label: label,
          hint: hint,
          keyboardType: TextInputType.number,
          readOnly: isReadOnly,
          errorText: errorMessage,
          onChanged: (val) {
            final parsed = int.tryParse(val.trim());
            onAnswerChanged(key, parsed ?? val);
          },
        );

      case 'phone':
        return _NormalizedTextField(
          initialValue: currentValue?.toString(),
          label: label,
          hint: (hint != null && hint.isNotEmpty) ? hint : '0550 12 34 56',
          keyboardType: TextInputType.phone,
          readOnly: isReadOnly,
          forceLtr: true,
          errorText: errorMessage,
          normalize: (raw) => DzPhone.normalize(raw) ?? raw.trim(),
          onChanged: (val) => onAnswerChanged(key, val),
        );

      case 'plate':
        return _NormalizedTextField(
          initialValue: currentValue != null
              ? VehicleValidators.formatPlateForDisplay(currentValue.toString())
              : null,
          label: label,
          hint: (hint != null && hint.isNotEmpty) ? hint : '12345 116 16',
          readOnly: isReadOnly,
          forceLtr: true,
          errorText: errorMessage,
          normalize: VehicleValidators.normalizePlate,
          displayTransform: VehicleValidators.formatPlateForDisplay,
          onChanged: (val) => onAnswerChanged(key, val),
        );

      case 'time':
        return AppTextField(
          initialValue: currentValue?.toString(),
          label: label,
          hint: (hint != null && hint.isNotEmpty) ? hint : 'HH:MM',
          readOnly: isReadOnly,
          errorText: errorMessage,
          suffixIcon: IconButton(
            icon: const Icon(Icons.access_time_outlined, size: 18),
            onPressed: isReadOnly
                ? null
                : () async {
                    final now = ref.read(clockProvider).now();
                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(now),
                    );
                    if (pickedTime == null) return;
                    final hh = pickedTime.hour.toString().padLeft(2, '0');
                    final mm = pickedTime.minute.toString().padLeft(2, '0');
                    onAnswerChanged(key, '$hh:$mm');
                  },
          ),
          onChanged: (val) => onAnswerChanged(key, val),
        );

      case 'date':
      case 'datetime':
        final isDateTime = type == 'datetime';
        final formatHint = isDateTime ? 'YYYY-MM-DD HH:MM' : 'YYYY-MM-DD';
        return AppTextField(
          initialValue: currentValue?.toString(),
          label: label,
          hint: (hint != null && hint.isNotEmpty) ? hint : formatHint,
          readOnly: isReadOnly,
          errorText: errorMessage,
          suffixIcon: IconButton(
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            onPressed: isReadOnly
                ? null
                : () async {
                    final now = ref.read(clockProvider).now();
                    final pickedDate = await showDatePicker(
                      context: context,
                      initialDate: now,
                      firstDate: DateTime(1920),
                      lastDate: DateTime(now.year + 10),
                    );
                    if (pickedDate == null || !context.mounted) return;
                    final dStr =
                        '${pickedDate.year.toString().padLeft(4, '0')}-'
                        '${pickedDate.month.toString().padLeft(2, '0')}-'
                        '${pickedDate.day.toString().padLeft(2, '0')}';
                    if (!isDateTime) {
                      onAnswerChanged(key, dStr);
                      return;
                    }
                    final pickedTime = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(now),
                    );
                    if (pickedTime == null) {
                      onAnswerChanged(key, '${dStr}T00:00');
                      return;
                    }
                    final hh = pickedTime.hour.toString().padLeft(2, '0');
                    final mm = pickedTime.minute.toString().padLeft(2, '0');
                    onAnswerChanged(key, '${dStr}T$hh:$mm');
                  },
          ),
          onChanged: (val) => onAnswerChanged(key, val),
        );

      case 'text':
      default:
        return _CounterTextField(
          initialValue: currentValue?.toString(),
          label: label,
          hint: hint,
          maxLength: maxLength,
          readOnly: isReadOnly,
          errorText: errorMessage,
          onChanged: (val) => onAnswerChanged(key, val),
        );
    }
  }

  static Widget _buildOptionChip({
    required String label,
    required bool isSelected,
    required ValueChanged<bool> onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: onSelected,
    );
  }

  static Widget _buildMultiSelectItem({
    required Map<String, dynamic> item,
    required String labelText,
    required bool isSelected,
    required ValueChanged<bool> onToggled,
  }) {
    final rawNum = item['number'];
    final valStr = item['value']?.toString();
    final isNumericVal = valStr != null && int.tryParse(valStr) != null;
    final numLabel = rawNum ?? (isNumericVal ? valStr : null);
    final prefix = numLabel != null ? '$numLabel. ' : '';
    return CheckboxListTile(
      value: isSelected,
      onChanged: (v) => onToggled(v ?? false),
      title: Text(
        '$prefix$labelText',
        style: AppTypography.bodySmall,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      dense: true,
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}

class _DeferredSketchField extends StatefulWidget {
  const _DeferredSketchField({
    required this.initialData,
    required this.onChanged,
  });

  final dynamic initialData;
  final ValueChanged<Map<String, dynamic>> onChanged;

  @override
  State<_DeferredSketchField> createState() => _DeferredSketchFieldState();
}

class _DeferredSketchFieldState extends State<_DeferredSketchField> {
  late final Future<void> _loadFuture;

  @override
  void initState() {
    super.initState();
    _loadFuture = sketch_lib.loadLibrary();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loadFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SkeletonBox(width: double.infinity, height: 260);
        }
        return sketch_lib.SketchPad(
          initialData: widget.initialData,
          onChanged: widget.onChanged,
        );
      },
    );
  }
}

class _CounterTextField extends StatefulWidget {
  const _CounterTextField({
    required this.label,
    required this.onChanged,
    this.initialValue,
    this.hint,
    this.maxLines = 1,
    this.maxLength,
    this.readOnly = false,
    this.errorText,
  });

  final String? initialValue;
  final String label;
  final String? hint;
  final int maxLines;
  final int? maxLength;
  final bool readOnly;
  final String? errorText;
  final ValueChanged<String> onChanged;

  @override
  State<_CounterTextField> createState() => _CounterTextFieldState();
}

class _CounterTextFieldState extends State<_CounterTextField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
  }

  @override
  void didUpdateWidget(covariant _CounterTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nextText = widget.initialValue ?? '';
    if (oldWidget.initialValue != widget.initialValue &&
        _controller.text != nextText) {
      _controller.text = nextText;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextField(
          controller: _controller,
          label: widget.label,
          hint: widget.hint,
          maxLines: widget.maxLines,
          readOnly: widget.readOnly,
          errorText: widget.errorText,
          onChanged: (val) {
            setState(() {});
            widget.onChanged(val);
          },
        ),
        if (widget.maxLength != null && widget.maxLines > 1) ...[
          const SizedBox(height: 4),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              '${_controller.text.length} / ${widget.maxLength}',
              style: AppTypography.caption.copyWith(
                color: _controller.text.length > widget.maxLength!
                    ? AppColors.error
                    : AppColors.textTertiary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _NormalizedTextField extends StatefulWidget {
  const _NormalizedTextField({
    required this.label,
    required this.normalize,
    required this.onChanged,
    this.initialValue,
    this.hint,
    this.keyboardType,
    this.readOnly = false,
    this.forceLtr = false,
    this.errorText,
    this.displayTransform,
  });

  final String? initialValue;
  final String label;
  final String? hint;
  final TextInputType? keyboardType;
  final bool readOnly;
  final bool forceLtr;
  final String? errorText;
  final String Function(String raw) normalize;
  final String Function(String normalized)? displayTransform;
  final ValueChanged<String> onChanged;

  @override
  State<_NormalizedTextField> createState() => _NormalizedTextFieldState();
}

class _NormalizedTextFieldState extends State<_NormalizedTextField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue ?? '');
    _focusNode = FocusNode()
      ..addListener(() {
        if (!_focusNode.hasFocus) {
          _commitNormalized();
        }
      });
  }

  @override
  void didUpdateWidget(covariant _NormalizedTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue && !_focusNode.hasFocus) {
      final next = widget.initialValue ?? '';
      if (_controller.text != next) {
        _controller.text = next;
      }
    }
  }

  void _commitNormalized() {
    final raw = _controller.text;
    if (raw.trim().isEmpty) return;
    final normalized = widget.normalize(raw);
    final displayed = widget.displayTransform?.call(normalized) ?? normalized;
    if (_controller.text != displayed) {
      _controller.text = displayed;
    }
    widget.onChanged(normalized);
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          keyboardType: widget.keyboardType,
          readOnly: widget.readOnly,
          textDirection: widget.forceLtr ? TextDirection.ltr : null,
          inputFormatters: widget.keyboardType == TextInputType.phone
              ? [FilteringTextInputFormatter.allow(RegExp(r'[\d\+\s\-]'))]
              : null,
          onChanged: (val) => widget.onChanged(widget.normalize(val)),
          onEditingComplete: _commitNormalized,
          decoration: InputDecoration(
            hintText: widget.hint,
            errorText: widget.errorText,
            errorMaxLines: 4,
            filled: true,
            fillColor:
                widget.readOnly ? AppColors.surfaceVariant : AppColors.surface,
            border: const OutlineInputBorder(
              borderRadius: AppRadius.input,
              borderSide: BorderSide(color: AppColors.border),
            ),
          ),
        ),
      ],
    );
    return field;
  }
}

class _VehicleRefPicker extends ConsumerWidget {
  const _VehicleRefPicker({
    required this.currentValue,
    required this.onSelected,
    this.errorMessage,
  });

  final String? currentValue;
  final ValueChanged<String> onSelected;
  final String? errorMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehiclesRepo = ref.watch(vehiclesRepositoryProvider);

    return FutureBuilder(
      future: vehiclesRepo.getVehicles(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SkeletonBox(width: double.infinity, height: 72),
              SizedBox(height: AppSpacing.xs),
              SkeletonBox(width: double.infinity, height: 72),
            ],
          );
        }
        final vehicles = snapshot.data?.valueOrNull ?? <Vehicle>[];
        if (vehicles.isEmpty) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: errorMessage != null
                        ? AppColors.error
                        : AppColors.border,
                  ),
                ),
                child: const Text('No registered vehicles found.'),
              ),
              if (errorMessage != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  errorMessage!,
                  style: AppTypography.caption.copyWith(color: AppColors.error),
                ),
              ],
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Select vehicle', style: AppTypography.label),
            const SizedBox(height: AppSpacing.xs),
            for (final veh in vehicles) ...[
              _buildVehicleCard(veh),
              const SizedBox(height: AppSpacing.xs),
            ],
            if (errorMessage != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                errorMessage!,
                style: AppTypography.caption.copyWith(color: AppColors.error),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildVehicleCard(Vehicle veh) {
    final isSelected = currentValue == veh.id;
    final displayPlate = VehicleValidators.formatPlateForDisplay(veh.plate);
    return GestureDetector(
      key: ValueKey('vehicle_card_${veh.id}'),
      onTap: () => onSelected(veh.id),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primarySurface : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.primary : AppColors.textTertiary,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${veh.make} ${veh.model} (${veh.year})',
                    style: AppTypography.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '$displayPlate · ${veh.insurerName}',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (veh.isPrimary)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xs,
                  vertical: 2,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.primarySurface,
                  borderRadius: AppRadius.borderFull,
                ),
                child: const Text(
                  'Primary',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WilayaDropdownField extends ConsumerWidget {
  const _WilayaDropdownField({
    required this.fieldKey,
    required this.label,
    required this.hint,
    required this.currentValue,
    required this.errorMessage,
    required this.onChanged,
  });

  final String fieldKey;
  final String label;
  final String? hint;
  final String? currentValue;
  final String? errorMessage;
  final void Function(String? value) onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wilayasAsync = ref.watch(claimWilayasProvider);
    final isAr = Localizations.maybeLocaleOf(context)?.languageCode == 'ar';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: AppTypography.label),
        const SizedBox(height: AppSpacing.xs),
        wilayasAsync.when(
          loading: () => const SizedBox(
            height: 48,
            child: Center(child: LinearProgressIndicator()),
          ),
          error: (err, _) => Text(
            'Unable to load wilayas: $err',
            style: AppTypography.caption.copyWith(color: AppColors.error),
          ),
          data: (wilayas) {
            final selected = wilayas.any((w) => w.code == currentValue)
                ? currentValue
                : null;
            return DropdownButtonFormField<String>(
              key: ValueKey('wilaya_dropdown_$fieldKey'),
              initialValue: selected,
              isExpanded: true,
              hint: Text(
                (hint != null && hint!.isNotEmpty) ? hint! : 'Select wilaya',
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: BorderSide(
                    color: errorMessage != null
                        ? AppColors.error
                        : AppColors.border,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 1.5,
                  ),
                ),
                errorText: errorMessage,
              ),
              items: [
                for (final w in wilayas)
                  DropdownMenuItem<String>(
                    value: w.code,
                    child: Text(
                      '${w.code} - ${isAr ? w.nameAr : w.name}',
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySmall,
                    ),
                  ),
              ],
              onChanged: onChanged,
            );
          },
        ),
      ],
    );
  }
}

class _GroupFieldEditor extends ConsumerWidget {
  const _GroupFieldEditor({
    required this.groupKey,
    required this.label,
    required this.entries,
    required this.subItems,
    required this.maxEntries,
    required this.errorMessage,
    required this.allErrors,
    this.onAddEntry,
    this.onEntryChanged,
    this.onRemoveEntry,
  });

  final String groupKey;
  final String label;
  final List<Map<String, dynamic>> entries;
  final List<Map<String, dynamic>> subItems;
  final int? maxEntries;
  final String? errorMessage;
  final Map<String, String> allErrors;
  final VoidCallback? onAddEntry;
  final void Function(int index, String fieldKey, dynamic value)?
      onEntryChanged;
  final void Function(int index)? onRemoveEntry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canAdd = maxEntries == null || entries.length < maxEntries!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                maxEntries != null
                    ? '$label (${entries.length}/$maxEntries)'
                    : label,
                style: AppTypography.label,
              ),
            ),
            if (canAdd && onAddEntry != null)
              TextButton.icon(
                onPressed: onAddEntry,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add'),
              ),
          ],
        ),
        if (entries.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color:
                    errorMessage != null ? AppColors.error : AppColors.border,
              ),
            ),
            child: Text(
              'No entries added yet',
              style: AppTypography.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          )
        else
          for (var i = 0; i < entries.length; i++) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '#${i + 1}',
                          style: AppTypography.caption.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                      if (onRemoveEntry != null)
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: AppColors.error,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () => onRemoveEntry!(i),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  for (final sub in subItems) ...[
                    FormFieldFactory.buildField(
                      context: context,
                      ref: ref,
                      item: sub,
                      currentValue: entries[i][sub['key']],
                      errorMessage: allErrors['$groupKey.$i.${sub['key']}'],
                      onAnswerChanged: (subKey, val) =>
                          onEntryChanged?.call(i, subKey, val),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            ),
          ],
        if (errorMessage != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorMessage!,
            style: AppTypography.caption.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
