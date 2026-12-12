import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_radius.dart';
import 'package:mobile/core/theme/app_spacing.dart';

class ImpactPicker extends StatefulWidget {
  const ImpactPicker({
    super.key,
    this.initialZone,
    this.initialKind = 'car',
    this.onChanged,
  });

  final String? initialZone;
  final String initialKind;
  final ValueChanged<Map<String, String>>? onChanged;

  @override
  State<ImpactPicker> createState() => _ImpactPickerState();
}

class _ImpactPickerState extends State<ImpactPicker> {
  late String? _selectedZone;
  late String _selectedKind;

  @override
  void initState() {
    super.initState();
    _selectedZone = widget.initialZone ?? 'rear';
    _selectedKind = widget.initialKind;
  }

  void _selectZone(String zone) {
    setState(() => _selectedZone = zone);
    widget.onChanged?.call({'zone': zone, 'kind': _selectedKind});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Point of first impact',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.ink,
                ),
              ),
              Text(
                'Tap your vehicle',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          Row(
            children: [

              GestureDetector(
                onTapDown: (details) {
                  final dy = details.localPosition.dy;
                  final dx = details.localPosition.dx;
                  if (dy < 40) {
                    _selectZone('front');
                  } else if (dy > 120) {
                    _selectZone('rear');
                  } else if (dx < 30) {
                    _selectZone('left');
                  } else if (dx > 50) {
                    _selectZone('right');
                  } else {
                    _selectZone('roof');
                  }
                },
                child: SizedBox(
                  width: 80,
                  height: 160,
                  child: CustomPaint(
                    painter: _CarSilhouettePainter(
                      selectedZone: _selectedZone,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.lg),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F5F9),
                        borderRadius: AppRadius.button,
                      ),
                      child: Row(
                        children: [
                          _buildKindButton('moto', 'Moto'),
                          _buildKindButton('car', 'Car'),
                          _buildKindButton('truck', 'Truck'),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    if (_selectedZone != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFE4E6),
                          borderRadius: AppRadius.badge,
                        ),
                        child: Text(
                          'Impact: $_selectedZone',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF991B1B),
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.xs),
                    const Text(
                      'Visible damage is described on the next screens.',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKindButton(String kind, String label) {
    final isSelected = _selectedKind == kind;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedKind = kind);
          widget.onChanged?.call({
            'zone': _selectedZone ?? 'rear',
            'kind': kind,
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: AppRadius.badge,
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x0F000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? AppColors.ink : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CarSilhouettePainter extends CustomPainter {
  const _CarSilhouettePainter({this.selectedZone});
  final String? selectedZone;

  @override
  void paint(Canvas canvas, Size size) {
    final paintBody = Paint()
      ..color = const Color(0xFF0F2A4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(8, 8, size.width - 16, size.height - 16),
      const Radius.circular(24),
    );
    canvas.drawRRect(rrect, paintBody);

    final glassPaint = Paint()
      ..color = const Color(0xFF0F2A4A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(18, 30, size.width - 36, 26),
        const Radius.circular(6),
      ),
      glassPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(18, 100, size.width - 36, 26),
        const Radius.circular(6),
      ),
      glassPaint,
    );

    if (selectedZone != null) {
      final markerPaint = Paint()
        ..color = const Color(0xFFDC2626)
        ..style = PaintingStyle.fill;

      final (cx, cy) = switch (selectedZone) {
        'front' => (size.width / 2, 8.0),
        'rear' => (size.width / 2, size.height - 8.0),
        'left' => (8.0, size.height / 2),
        'right' => (size.width - 8.0, size.height / 2),
        _ => (size.width / 2, size.height / 2),
      };
      canvas.drawCircle(Offset(cx, cy), 7, markerPaint);
    }
  }

  @override
  bool shouldRepaint(_CarSilhouettePainter oldDelegate) =>
      oldDelegate.selectedZone != selectedZone;
}
