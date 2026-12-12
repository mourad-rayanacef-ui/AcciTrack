import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';
import 'package:mobile/core/widgets/plate_badge.dart';
import 'package:mobile/features/storage/domain/entities/evidence_item.dart';

class Pp04PhotoPreviewSheet extends StatelessWidget {
  const Pp04PhotoPreviewSheet({
    required this.item,
    required this.onRetake,
    required this.onUsePhoto,
    super.key,
    this.expectedPlate = '12345 116 16',
    this.photoIndex = 1,
    this.photoTotal = 1,
  });

  final EvidenceItem item;
  final VoidCallback onRetake;
  final VoidCallback onUsePhoto;
  final String expectedPlate;
  final int photoIndex;
  final int photoTotal;

  static Future<bool?> show(
    BuildContext context, {
    required EvidenceItem item,
    required VoidCallback onRetake,
    required VoidCallback onUsePhoto,
    String expectedPlate = '12345 116 16',
    int photoIndex = 1,
    int photoTotal = 1,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0xFF0B1524),
      builder: (ctx) => Pp04PhotoPreviewSheet(
        item: item,
        onRetake: onRetake,
        onUsePhoto: onUsePhoto,
        expectedPlate: expectedPlate,
        photoIndex: photoIndex,
        photoTotal: photoTotal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPlate = item.type == EvidenceType.plate;
    final formattedDate =
        DateFormat('dd MMM yyyy · HH:mm', 'en').format(item.capturedAt);
    final gpsSuffix = item.accuracyM != null
        ? ' · ±${item.accuracyM!.toInt()} m'
        : '';

    return Scaffold(
      backgroundColor: const Color(0xFF0B1524),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    children: [
                      Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: const Color(0xFF1E293B),
                        child: _buildPreviewImage(),
                      ),
                      if (isPlate)
                        Center(
                          child: PlateBadge(
                            plateNumber: expectedPlate,
                          ),
                        ),
                      Positioned(
                        left: AppSpacing.md,
                        bottom: AppSpacing.md,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.7),
                            borderRadius: AppRadius.card,
                          ),
                          child: Text(
                            '$formattedDate$gpsSuffix',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                isPlate
                    ? (l10n?.pp04PlateReadable ?? 'Is the plate readable?')
                    : (l10n?.pp04PhotoClear ?? 'Is the photo clear?'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n?.pp04Subtitle(
                      isPlate ? 'Plate close-up' : item.type.name,
                      photoIndex,
                      photoTotal,
                    ) ??
                    'Plate close-up · photo $photoIndex of $photoTotal',
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Color(0xFF334155)),
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.button,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(false);
                        onRetake();
                      },
                      icon: const Icon(Icons.refresh_rounded, size: 20),
                      label: Text(
                        l10n?.pp04Retake ?? 'Retake',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue,
                        foregroundColor: Colors.white,
                        shape: const RoundedRectangleBorder(
                          borderRadius: AppRadius.button,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(true);
                        onUsePhoto();
                      },
                      icon: const Icon(Icons.check_rounded, size: 20),
                      label: Text(
                        l10n?.pp04UsePhoto ?? 'Use photo',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreviewImage() {
    if (item.imageBytes != null) {
      return Image.memory(
        item.imageBytes!,
        fit: BoxFit.cover,
      );
    }
    final file = File(item.webpPath);
    if (item.webpPath.isNotEmpty && file.existsSync()) {
      return Image.file(
        file,
        fit: BoxFit.cover,
      );
    }
    return const Center(
      child: Icon(
        Icons.image,
        size: 64,
        color: Colors.white38,
      ),
    );
  }
}
