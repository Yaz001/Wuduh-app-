import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/transaction_entry.dart';

class DonutChart extends StatelessWidget {
  const DonutChart({
    required this.values,
    super.key,
    this.size = 154,
    this.centerLabel,
    this.centerValue,
  });

  final Map<TransactionCategory, double> values;
  final double size;
  final String? centerLabel;
  final String? centerValue;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _DonutPainter(
              values: values,
              emptyColor: Theme.of(
                context,
              ).colorScheme.outlineVariant.withValues(alpha: .5),
            ),
          ),
          if (centerLabel != null || centerValue != null)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (centerLabel != null)
                  Text(
                    centerLabel!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                if (centerValue != null)
                  Text(
                    centerValue!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.values, required this.emptyColor});

  final Map<TransactionCategory, double> values;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = (size.shortestSide - 22) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final total = values.values.fold<double>(0, (sum, value) => sum + value);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    if (total <= 0) {
      canvas.drawCircle(center, radius, paint..color = emptyColor);
      return;
    }
    var start = -math.pi / 2;
    for (final entry in values.entries) {
      final sweep = entry.value / total * math.pi * 2;
      paint.color = categoryColor(entry.key.index);
      canvas.drawArc(
        rect,
        start + .035,
        math.max(0, sweep - .07),
        false,
        paint,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.emptyColor != emptyColor;
}

class MiniBars extends StatelessWidget {
  const MiniBars({
    required this.values,
    super.key,
    this.labels = const [],
    this.height = 92,
  });

  final List<double> values;
  final List<String> labels;
  final double height;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.isEmpty
        ? 1.0
        : math.max(1.0, values.reduce(math.max).toDouble());
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var index = 0; index < values.length; index++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: values[index] / maxValue),
                          duration: Duration(milliseconds: 450 + index * 45),
                          curve: Curves.easeOutCubic,
                          builder: (context, fraction, child) {
                            return FractionallySizedBox(
                              heightFactor: math.max(.06, fraction),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: index == values.length - 1
                                      ? AppColors.mint
                                      : AppColors.mint.withValues(alpha: .28),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    if (labels.length == values.length) ...[
                      const SizedBox(height: 6),
                      Text(
                        labels[index],
                        style: TextStyle(
                          fontSize: 10,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
