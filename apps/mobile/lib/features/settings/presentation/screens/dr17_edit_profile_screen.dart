import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';
import 'package:mobile/core/utils/dz_phone.dart';
import 'package:mobile/core/widgets/app_button.dart';
import 'package:mobile/core/widgets/app_text_field.dart';
import 'package:mobile/features/auth/application/auth_providers.dart';
import 'package:mobile/features/home/application/home_providers.dart';
import 'package:mobile/features/profile/application/profile_providers.dart';
import 'package:mobile/features/settings/application/settings_providers.dart';

class Dr17EditProfileScreen extends ConsumerStatefulWidget {
  const Dr17EditProfileScreen({super.key});

  @override
  ConsumerState<Dr17EditProfileScreen> createState() =>
      _Dr17EditProfileScreenState();
}

class _Dr17EditProfileScreenState extends ConsumerState<Dr17EditProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _wilayaController;
  late final TextEditingController _licenceController;

  String? _nameError;
  String? _phoneError;
  String? _wilayaError;
  String? _licenceError;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider);
    _nameController = TextEditingController(text: profile.name);
    _phoneController = TextEditingController(text: profile.phone);
    _wilayaController = TextEditingController(text: profile.wilaya);
    _licenceController = TextEditingController(text: profile.licenceNumber);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _wilayaController.dispose();
    _licenceController.dispose();
    super.dispose();
  }

  bool _validate() {
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final wilaya = _wilayaController.text.trim();
    final licence = _licenceController.text.trim();

    var isValid = true;

    if (name.length < 2) {
      _nameError =
          l10n?.ac08InvalidName ?? 'Name must be at least 2 characters';
      isValid = false;
    } else {
      _nameError = null;
    }

    if (phone.isNotEmpty && !DzPhone.isValid(phone)) {
      _phoneError = l10n?.ac04InvalidPhone ??
          'Please enter a valid Algerian phone number';
      isValid = false;
    } else {
      _phoneError = null;
    }

    if (wilaya.length > 50) {
      _wilayaError = 'Wilaya name is too long';
      isValid = false;
    } else {
      _wilayaError = null;
    }

    if (licence.isNotEmpty && (licence.length < 3 || licence.length > 30)) {
      _licenceError = 'Licence number must be between 3 and 30 characters';
      isValid = false;
    } else {
      _licenceError = null;
    }

    setState(() {});
    return isValid;
  }

  void _save() {
    final l10n = AppLocalizations.of(context);
    if (!_validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.dr04ErrorPlate ??
                'Please correct the highlighted errors before saving.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
      return;
    }

    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final wilaya = _wilayaController.text.trim();
    final licence = _licenceController.text.trim();

    unawaited(
      ref.read(userProfileProvider.notifier).updateProfile(
            name: name,
            phone: phone,
            wilaya: wilaya,
            licenceNumber: licence,
          ),
    );

    ref.read(sessionProvider.notifier).updateProfile(
          displayName: name,
        );

    unawaited(
      ref.read(profileRepositoryProvider).updateProfile(
            displayName: name,
          ),
    );

    ref.invalidate(homeSummaryProvider);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n?.dr17SuccessNotice ?? 'Profile updated successfully.',
        ),
        backgroundColor: Colors.green.shade700,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.dr17Title ?? 'Edit profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _nameController,
              label: l10n?.dr17FullName ?? 'Full name',
              errorText: _nameError,
              onChanged: (_) {
                if (_nameError != null) _validate();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _phoneController,
              label: l10n?.dr17Phone ?? 'Phone number',
              keyboardType: TextInputType.phone,
              errorText: _phoneError,
              onChanged: (_) {
                if (_phoneError != null) _validate();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _wilayaController,
              label: l10n?.dr17Wilaya ?? 'Wilaya / City',
              errorText: _wilayaError,
              onChanged: (_) {
                if (_wilayaError != null) _validate();
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _licenceController,
              label: l10n?.dr17LicenceNumber ?? 'Driving licence number',
              errorText: _licenceError,
              onChanged: (_) {
                if (_licenceError != null) _validate();
              },
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: l10n?.dr17SaveButton ?? 'Save changes',
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
