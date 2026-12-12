import 'package:flutter/material.dart';
import 'package:mobile/core/theme/theme.dart';

class SketchPad extends StatefulWidget {
  const SketchPad({
    required this.initialData,
    required this.onChanged,
    super.key,
  });

  final dynamic initialData;
  final ValueChanged<Map<String, dynamic>> onChanged;

  @override
  State<SketchPad> createState() => _SketchPadState();
}

class _SketchPadState extends State<SketchPad> {
  String _selectedTemplate = 'crossroad';
  final List<List<Offset>> _strokes = [];
  List<Offset>? _currentStroke;

  Offset _vehAPos = const Offset(120, 160);
  Offset _vehBPos = const Offset(200, 120);

  @override
  void initState() {
    super.initState();
    if (widget.initialData is Map) {
      final map = widget.initialData as Map;
      if (map['template'] is String) {
        _selectedTemplate = map['template'] as String;
      }
      final rawVehicles = map['vehicles'];
      if (rawVehicles is List) {
        for (final v in rawVehicles.whereType<Map<Object?, Object?>>()) {
          final id = v['id']?.toString();
          final x = (v['x'] as num?)?.toDouble();
          final y = (v['y'] as num?)?.toDouble();
          if (id == 'A' && x != null && y != null) _vehAPos = Offset(x, y);
          if (id == 'B' && x != null && y != null) _vehBPos = Offset(x, y);
        }
      }
      final rawStrokes = map['strokes'];
      if (rawStrokes is List) {
        for (final s in rawStrokes.whereType<Map<Object?, Object?>>()) {
          final pts = s['points'];
          if (pts is List) {
            final parsed = <Offset>[];
            for (final pt in pts) {
              if (pt is List && pt.length >= 2) {
                final x = (pt[0] as num?)?.toDouble();
                final y = (pt[1] as num?)?.toDouble();
                if (x != null && y != null) parsed.add(Offset(x, y));
              }
            }
            if (parsed.isNotEmpty) _strokes.add(parsed);
          }
        }
      }
    }
  }

  void _notifyChanged() {
    widget.onChanged({
      'v': 1,
      'w': 320,
      'h': 260,
      'template': _selectedTemplate,
      'strokes': [
        for (final stroke in _strokes)
          {
            'tool': 'freehand',
            'points': [
              for (final pt in stroke)
                [
                  double.parse(pt.dx.toStringAsFixed(1)),
                  double.parse(pt.dy.toStringAsFixed(1)),
                ],
            ],
          },
      ],
      'vehicles': [
        {
          'id': 'A',
          'x': double.parse(_vehAPos.dx.toStringAsFixed(1)),
          'y': double.parse(_vehAPos.dy.toStringAsFixed(1)),
          'angle': 0,
        },
        {
          'id': 'B',
          'x': double.parse(_vehBPos.dx.toStringAsFixed(1)),
          'y': double.parse(_vehBPos.dy.toStringAsFixed(1)),
          'angle': 0,
        },
      ],
    });
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _currentStroke = null;
      _vehAPos = const Offset(120, 160);
      _vehBPos = const Offset(200, 120);
    });
    _notifyChanged();
  }

  void _undo() {
    if (_strokes.isNotEmpty) {
      setState(_strokes.removeLast);
      _notifyChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildTemplateChip('crossroad', 'Crossroad'),
              const SizedBox(width: AppSpacing.xs),
              _buildTemplateChip('t_junction', 'T-Junction'),
              const SizedBox(width: AppSpacing.xs),
              _buildTemplateChip('straight', 'Straight Road'),
              const SizedBox(width: AppSpacing.xs),
              _buildTemplateChip('roundabout', 'Roundabout'),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),

        RepaintBoundary(
          child: Container(
            height: 260,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: Stack(
              children: [

                CustomPaint(
                  size: Size.infinite,
                  painter: _RoadTemplatePainter(template: _selectedTemplate),
                ),

                CustomPaint(
                  size: Size.infinite,
                  painter: _StrokesPainter(
                    strokes: _strokes,
                    currentStroke: _currentStroke,
                  ),
                ),

                GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      _currentStroke = [details.localPosition];
                    });
                  },
                  onPanUpdate: (details) {
                    setState(() {
                      _currentStroke?.add(details.localPosition);
                    });
                  },
                  onPanEnd: (details) {
                    if (_currentStroke != null && _currentStroke!.isNotEmpty) {
                      setState(() {
                        _strokes.add(List.from(_currentStroke!));
                        _currentStroke = null;
                      });
                      _notifyChanged();
                    }
                  },
                ),

                Positioned(
                  left: _vehAPos.dx - 20,
                  top: _vehAPos.dy - 12,
                  child: GestureDetector(
                    onPanUpdate: (details) {
                      setState(() {
                        _vehAPos += details.delta;
                      });
                      _notifyChanged();
                    },
                    child: const _VehicleToken(
                      label: 'A',
                      color: AppColors.primary,
                      textColor: AppColors.textOnPrimary,
                    ),
                  ),
                ),

                Positioned(
                  left: _vehBPos.dx - 20,
                  top: _vehBPos.dy - 12,
                  child: GestureDetector(
                    onPanUpdate: (details) {
                      setState(() {
                        _vehBPos += details.delta;
                      });
                      _notifyChanged();
                    },
                    child: const _VehicleToken(
                      label: 'B',
                      color: AppColors.surfaceHover,
                      textColor: AppColors.textPrimary,
                    ),
                  ),
                ),

                Positioned(
                  bottom: 8,
                  left: 12,
                  child: Text(
                    'Drag A & B · Draw arrows / impact',
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
        const SizedBox(height: AppSpacing.xs),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: _strokes.isNotEmpty ? _undo : null,
              icon: const Icon(Icons.undo, size: 16),
              label: const Text('Undo'),
            ),
            const SizedBox(width: AppSpacing.xs),
            TextButton.icon(
              onPressed: _clear,
              icon: const Icon(Icons.clear, size: 16),
              label: const Text('Clear'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTemplateChip(String id, String label) {
    final isSelected = _selectedTemplate == id;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _selectedTemplate = id;
          });
          _notifyChanged();
        }
      },
    );
  }
}

class _VehicleToken extends StatelessWidget {
  const _VehicleToken({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 26,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppRadius.xs),
        border: Border.all(color: AppColors.borderStrong, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        'Veh $label',
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _RoadTemplatePainter extends CustomPainter {
  const _RoadTemplatePainter({required this.template});

  final String template;

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = AppColors.surfaceHover.withValues(alpha: 0.5)
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = AppColors.borderStrong.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final dashPaint = Paint()
      ..color = AppColors.border.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final cx = size.width / 2;
    final cy = size.height / 2;

    switch (template) {
      case 'crossroad':
        canvas.drawRect(Rect.fromLTWH(cx - 30, 0, 60, size.height), roadPaint);
        canvas.drawRect(Rect.fromLTWH(0, cy - 30, size.width, 60), roadPaint);
        canvas.drawLine(Offset(cx, 0), Offset(cx, cy - 30), dashPaint);
        canvas.drawLine(
          Offset(cx, cy + 30),
          Offset(cx, size.height),
          dashPaint,
        );
        canvas.drawLine(Offset(0, cy), Offset(cx - 30, cy), dashPaint);
        canvas.drawLine(
          Offset(cx + 30, cy),
          Offset(size.width, cy),
          dashPaint,
        );

      case 't_junction':
        canvas.drawRect(Rect.fromLTWH(0, cy - 30, size.width, 60), roadPaint);
        canvas.drawRect(
          Rect.fromLTWH(cx - 30, cy, 60, size.height - cy),
          roadPaint,
        );
        canvas.drawLine(Offset(0, cy), Offset(size.width, cy), dashPaint);
        canvas.drawLine(
          Offset(cx, cy),
          Offset(cx, size.height),
          dashPaint,
        );

      case 'roundabout':
        canvas.drawRect(Rect.fromLTWH(cx - 30, 0, 60, size.height), roadPaint);
        canvas.drawRect(Rect.fromLTWH(0, cy - 30, size.width, 60), roadPaint);
        canvas.drawCircle(Offset(cx, cy), 35, roadPaint);
        canvas.drawCircle(
          Offset(cx, cy),
          16,
          Paint()..color = AppColors.surface,
        );
        canvas.drawCircle(Offset(cx, cy), 16, linePaint);

      case 'straight':
      default:
        canvas.drawRect(Rect.fromLTWH(0, cy - 35, size.width, 70), roadPaint);
        canvas.drawLine(Offset(0, cy), Offset(size.width, cy), dashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _RoadTemplatePainter oldDelegate) =>
      oldDelegate.template != template;
}

class _StrokesPainter extends CustomPainter {
  const _StrokesPainter({
    required this.strokes,
    required this.currentStroke,
  });

  final List<List<Offset>> strokes;
  final List<Offset>? currentStroke;

  @override
  void paint(Canvas canvas, Size size) {
    final strokePaint = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.5;

    for (final stroke in strokes) {
      if (stroke.length < 2) continue;
      for (var i = 0; i < stroke.length - 1; i++) {
        canvas.drawLine(stroke[i], stroke[i + 1], strokePaint);
      }
    }

    if (currentStroke != null && currentStroke!.length > 1) {
      for (var i = 0; i < currentStroke!.length - 1; i++) {
        canvas.drawLine(currentStroke![i], currentStroke![i + 1], strokePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _StrokesPainter oldDelegate) => true;
}
