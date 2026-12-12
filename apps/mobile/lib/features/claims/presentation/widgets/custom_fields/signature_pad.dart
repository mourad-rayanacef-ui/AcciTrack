import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/theme.dart';

class SignaturePad extends StatefulWidget {
  const SignaturePad({
    required this.onChanged,
    this.initialData,
    this.maxBytes = defaultMaxBytes,
    super.key,
  });

  static const int defaultMaxBytes = 20 * 1024;

  final Object? initialData;
  final ValueChanged<Map<String, dynamic>?> onChanged;
  final int maxBytes;

  @override
  State<SignaturePad> createState() => _SignaturePadState();
}

class _SignaturePadState extends State<SignaturePad> {
  final List<List<Offset>> _strokes = [];
  List<Offset>? _activeStroke;
  double _width = 320;
  double _height = 180;
  bool _limitReached = false;

  @override
  void initState() {
    super.initState();
    _restoreInitial(widget.initialData);
  }

  @override
  void didUpdateWidget(covariant SignaturePad oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialData != widget.initialData &&
        widget.initialData == null &&
        _strokes.isNotEmpty) {
      setState(() {
        _strokes.clear();
        _activeStroke = null;
        _limitReached = false;
      });
    }
  }

  void _restoreInitial(Object? raw) {
    if (raw is Map) {
      final w = (raw['w'] as num?)?.toDouble();
      final h = (raw['h'] as num?)?.toDouble();
      if (w != null && w > 0) _width = w;
      if (h != null && h > 0) _height = h;
      final rawStrokes = raw['strokes'];
      if (rawStrokes is List) {
        for (final s in rawStrokes) {
          if (s is List) {
            final parsed = <Offset>[];
            for (final pt in s) {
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
      return;
    }

    if (raw is List && raw.isNotEmpty) {
      final restored = <Offset>[];
      for (final pt in raw) {
        if (pt is List && pt.length >= 2) {
          final x = (pt[0] as num?)?.toDouble();
          final y = (pt[1] as num?)?.toDouble();
          if (x != null && y != null) restored.add(Offset(x, y));
        }
      }
      if (restored.isNotEmpty) _strokes.add(restored);
    }
  }

  Map<String, dynamic> _buildPayload([List<List<Offset>>? strokesOverride]) {
    final source = strokesOverride ?? _strokes;
    return {
      'v': 1,
      'w': _width.round(),
      'h': _height.round(),
      'strokes': [
        for (final stroke in source)
          [
            for (final pt in stroke)
              [
                double.parse(pt.dx.toStringAsFixed(1)),
                double.parse(pt.dy.toStringAsFixed(1)),
              ],
          ],
      ],
    };
  }

  int _payloadByteLength(Map<String, dynamic> payload) =>
      utf8.encode(jsonEncode(payload)).length;

  void _notify() {
    if (_strokes.isEmpty) {
      widget.onChanged(null);
      return;
    }
    final payload = _buildPayload();
    if (_payloadByteLength(payload) <= widget.maxBytes) {
      widget.onChanged(payload);
    }
  }

  void _clear() {
    setState(() {
      _strokes.clear();
      _activeStroke = null;
      _limitReached = false;
    });
    widget.onChanged(null);
  }

  bool _canAppendPoint(Offset pt) {
    final candidateStrokes = [
      ..._strokes,
      if (_activeStroke != null) [..._activeStroke!, pt] else [pt],
    ];
    return _payloadByteLength(_buildPayload(candidateStrokes)) <=
        widget.maxBytes;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RepaintBoundary(
          child: Container(
            height: 180,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: _strokes.isEmpty ? AppColors.border : AppColors.primary,
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth > 0) {
                    _width = constraints.maxWidth;
                  }
                  if (constraints.maxHeight > 0) {
                    _height = constraints.maxHeight;
                  }
                  return Stack(
                    children: [
                      Positioned(
                        left: 24,
                        right: 24,
                        bottom: 36,
                        child: Container(
                          height: 1,
                          color: AppColors.borderStrong.withValues(alpha: 0.5),
                        ),
                      ),
                      if (_strokes.isEmpty && _activeStroke == null)
                        Center(
                          child: Text(
                            l10n?.pp01Step11SignHint ?? 'Sign here',
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textTertiary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      CustomPaint(
                        size: Size.infinite,
                        painter: _SignaturePainter(
                          strokes: _strokes,
                          activeStroke: _activeStroke,
                        ),
                      ),
                      GestureDetector(
                        key: const ValueKey('signature_canvas'),
                        behavior: HitTestBehavior.opaque,
                        onPanStart: (details) {
                          if (!_canAppendPoint(details.localPosition)) {
                            setState(() => _limitReached = true);
                            return;
                          }
                          setState(() {
                            _limitReached = false;
                            _activeStroke = [details.localPosition];
                          });
                        },
                        onPanUpdate: (details) {
                          if (_activeStroke == null) return;
                          if (!_canAppendPoint(details.localPosition)) {
                            setState(() => _limitReached = true);
                            return;
                          }
                          setState(() {
                            _activeStroke!.add(details.localPosition);
                          });
                        },
                        onPanEnd: (_) {
                          if (_activeStroke != null &&
                              _activeStroke!.isNotEmpty) {
                            setState(() {
                              _strokes.add(List.from(_activeStroke!));
                              _activeStroke = null;
                            });
                            _notify();
                          }
                        },
                      ),
                      const PositionedDirectional(
                        start: 24,
                        bottom: 40,
                        child: Text(
                          '✕',
                          style: TextStyle(
                            color: AppColors.textTertiary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            if (_limitReached)
              Expanded(
                child: Text(
                  l10n?.pp01Step11SignatureLimit ??
                      'Signature size limit (20 KB) reached.',
                  style: AppTypography.caption.copyWith(
                    color: AppColors.warningDark,
                  ),
                ),
              )
            else
              const Spacer(),
            TextButton.icon(
              key: const ValueKey('signature_clear_button'),
              onPressed: _strokes.isNotEmpty ? _clear : null,
              icon: const Icon(Icons.clear, size: 16),
              label: Text(l10n?.pp01Step11Clear ?? 'Clear'),
            ),
          ],
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  const _SignaturePainter({
    required this.strokes,
    required this.activeStroke,
  });

  final List<List<Offset>> strokes;
  final List<Offset>? activeStroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 3.0;

    for (final stroke in strokes) {
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 1.5, paint);
      } else {
        for (var i = 0; i < stroke.length - 1; i++) {
          canvas.drawLine(stroke[i], stroke[i + 1], paint);
        }
      }
    }

    if (activeStroke != null && activeStroke!.isNotEmpty) {
      if (activeStroke!.length == 1) {
        canvas.drawCircle(activeStroke!.first, 1.5, paint);
      } else {
        for (var i = 0; i < activeStroke!.length - 1; i++) {
          canvas.drawLine(activeStroke![i], activeStroke![i + 1], paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
