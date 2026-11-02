import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:subsyra/infrastructure/theme/theme.dart';
import 'package:subsyra/presentation/analytics/controllers/analytics.controller.dart';

/// A dual-series responsive bar chart widget visualizing Net vs Gross revenue trends.
///
/// Features:
/// - Dynamic Y-axis scale benchmarks with formatted compact INR ticks (₹0, ₹250K, ₹500K, etc.)
/// - Subsyra theme-aligned horizontal grid guide lines
/// - Dual rounded bars per period: Net revenue (#2A78D6) and Gross revenue (#EB6834)
/// - Interactive hover and tap tooltip inspection overlay
/// - Responsive column widths adapting automatically from 7-day to 30-day horizons
class AnalyticsRevenueChartWidget extends StatefulWidget {
  const AnalyticsRevenueChartWidget({
    super.key,
    required this.points,
    required this.maxGross,
    this.chartHeight = 240.0,
  });

  final List<AnalyticsRevenuePoint> points;
  final double maxGross;
  final double chartHeight;

  @override
  State<AnalyticsRevenueChartWidget> createState() =>
      _AnalyticsRevenueChartWidgetState();
}

class _AnalyticsRevenueChartWidgetState
    extends State<AnalyticsRevenueChartWidget> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) {
      return SizedBox(
        height: widget.chartHeight,
        child: const Center(
          child: Text(
            'No revenue data available for selected duration',
            style: TextStyle(color: AppColors.textSecondaryLight, fontSize: 13),
          ),
        ),
      );
    }

    final maxVal = math.max(widget.maxGross, 10000.0);
    final step = math.pow(10, (math.log(maxVal) / math.ln10).floor()) / 2.0;
    final niceMax = (maxVal / step).ceil() * step;

    final ticks = [0, 1, 2, 3, 4].map((i) {
      final ratio = i * 0.25;
      final val = niceMax * ratio;
      final label = i == 0 ? '₹0' : _formatCompact(val);
      return (label: label, ratio: ratio);
    }).toList();

    final count = widget.points.length;
    final barWidth = count > 20 ? 6.0 : (count > 6 ? 14.0 : 34.0);

    return LayoutBuilder(
      builder: (context, constraints) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: widget.chartHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Y-Axis Ticks
                  SizedBox(
                    width: 52,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: ticks.map((t) {
                        return Positioned(
                          right: 8,
                          bottom: widget.chartHeight * t.ratio - 8,
                          child: Text(
                            t.label,
                            textAlign: TextAlign.right,
                            style: AppTypography.r12.copyWith(
                              fontSize: 11,
                              color: AppColors.textSecondaryLight,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Chart Plot Area
                  Expanded(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        // Horizontal Grid Lines
                        ...ticks.map((t) {
                          return Positioned(
                            left: 0,
                            right: 0,
                            bottom: widget.chartHeight * t.ratio,
                            child: Container(
                              height: 1,
                              color: AppColors.lightBorderSubtle,
                            ),
                          );
                        }),

                        // Bar Columns Row
                        Positioned.fill(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: List.generate(widget.points.length, (
                              idx,
                            ) {
                              final pt = widget.points[idx];
                              final netRatio = (pt.net / niceMax).clamp(
                                0.0,
                                1.0,
                              );
                              final grossRatio = (pt.gross / niceMax).clamp(
                                0.0,
                                1.0,
                              );

                              final netHeight = widget.chartHeight * netRatio;
                              final grossHeight =
                                  widget.chartHeight * grossRatio;
                              final isHovered = _hoveredIndex == idx;

                              return Expanded(
                                child: MouseRegion(
                                  onEnter: (_) =>
                                      setState(() => _hoveredIndex = idx),
                                  onExit: (_) =>
                                      setState(() => _hoveredIndex = null),
                                  child: GestureDetector(
                                    onTap: () => setState(
                                      () => _hoveredIndex = isHovered
                                          ? null
                                          : idx,
                                    ),
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      alignment: Alignment.bottomCenter,
                                      children: [
                                        // Background hover hover-card
                                        Container(
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 1,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isHovered
                                                ? AppColors.lightInputBackground
                                                      .withValues(alpha: 0.8)
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.end,
                                            children: [
                                              // Net revenue bar (Blue)
                                              Container(
                                                width: barWidth,
                                                height: netHeight,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.accentBlue,
                                                  borderRadius:
                                                      BorderRadius.vertical(
                                                        top: Radius.circular(4),
                                                      ),
                                                ),
                                              ),
                                              const SizedBox(width: 2),
                                              // Gross revenue bar (Orange)
                                              Container(
                                                width: barWidth,
                                                height: grossHeight,
                                                decoration: const BoxDecoration(
                                                  color: AppColors.accentOrange,
                                                  borderRadius:
                                                      BorderRadius.vertical(
                                                        top: Radius.circular(4),
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Interactive Tooltip Callout
                                        if (isHovered)
                                          Positioned(
                                            bottom: widget.chartHeight + 8,
                                            left: idx < 3
                                                ? 0
                                                : (idx >= count - 3
                                                      ? null
                                                      : -80),
                                            right: idx >= count - 3 ? 0 : null,
                                            child: _buildTooltip(pt),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // X-Axis Date Labels Row
            Row(
              children: [
                const SizedBox(width: 52),
                Expanded(
                  child: Row(
                    children: widget.points.map((pt) {
                      return Expanded(
                        child: Text(
                          pt.label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          style: AppTypography.r12.copyWith(
                            fontSize: 11,
                            color: AppColors.textSecondaryLight,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTooltip(AnalyticsRevenuePoint pt) {
    return Material(
      color: Colors.transparent,
      elevation: 6,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 190,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.lightSurface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.lightBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              pt.date,
              style: AppTypography.r13.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Net revenue',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                Text(
                  '₹${pt.net.round().toString()}',
                  style: AppTypography.r12.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Gross revenue',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                Text(
                  '₹${pt.gross.round().toString()}',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Invoices',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                Text(
                  '${pt.invoicesCount}',
                  style: AppTypography.r12.copyWith(
                    color: AppColors.textPrimaryLight,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatCompact(double val) {
    if (val >= 10000000) {
      final cr = (val / 10000000);
      return '₹${cr.toStringAsFixed(cr >= 10 ? 0 : 1).replaceAll('.0', '')}Cr';
    }
    if (val >= 100000) {
      final l = (val / 100000);
      return '₹${l.toStringAsFixed(1).replaceAll('.0', '')}L';
    }
    if (val >= 1000) {
      return '₹${(val / 1000).round()}K';
    }
    return '₹${val.round()}';
  }
}
