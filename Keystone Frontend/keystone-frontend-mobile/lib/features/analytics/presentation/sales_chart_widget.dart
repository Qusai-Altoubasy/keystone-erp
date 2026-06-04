import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../shared/theme/app_theme.dart';

class SalesChartWidget extends StatefulWidget {
  final List<double> sales;
  final DateTime? periodStart;
  final double? previousPeriodTotal;

  const SalesChartWidget({
    super.key,
    required this.sales,
    this.periodStart,
    this.previousPeriodTotal,
  });

  @override
  State<SalesChartWidget> createState() => _SalesChartWidgetState();
}

class _SalesChartWidgetState extends State<SalesChartWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fadeCtrl;
  late final Animation<double> _fadeAnim;

  late final _ChartStats _stats;
  late final List<String> _xLabels;

  @override
  void initState() {
    super.initState();
    _stats = _ChartStats.from(widget.sales, widget.previousPeriodTotal);
    _xLabels = _buildXLabels();

    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    super.dispose();
  }

  List<String> _buildXLabels() {
    final start = widget.periodStart ?? DateTime.now().subtract(
      Duration(days: widget.sales.isEmpty ? 0 : widget.sales.length - 1),
    );
    return List.generate(widget.sales.length, (i) {
      final d = start.add(Duration(days: i));
      return DateFormat('d MMM', 'ar').format(d);
    });
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnim,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.burgundyMid.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: AppColors.goldAccent.withValues(alpha: 0.22),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.goldAccent.withValues(alpha: 0.06),
              blurRadius: 20,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _GoldTopLine(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                children: [
                  _buildHeader(),
                  const SizedBox(height: 16),
                  _buildKpiRow(),
                  const SizedBox(height: 16),
                  _buildChart(),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مبيعات الشهر الحالي',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontFamily: 'Almarai',
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _ChartUtils.formatFullAmount(_stats.total),
                style: const TextStyle(
                  color: AppColors.goldAccent,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Almarai',
                ),
              ),
              const SizedBox(height: 6),
              if (_stats.growthPct != null) _GrowthBadge(pct: _stats.growthPct!),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            _MiniStat(label: 'الأعلى', value: _stats.max, color: const Color(0xFF7dd898)),
            const SizedBox(height: 10),
            _MiniStat(label: 'الأدنى', value: _stats.min, color: AppColors.textMuted),
          ],
        ),
      ],
    );
  }

  Widget _buildKpiRow() {
    final aboveCnt = widget.sales.where((v) => v > _stats.avg).length;
    return Row(
      children: [
        _KpiCard(label: 'متوسط يومي', value: _ChartUtils.formatCompact(_stats.avg)),
        const SizedBox(width: 8),
        _KpiCard(label: 'أيام فوق المتوسط', value: '$aboveCnt يوم'),
        const SizedBox(width: 8),
        _KpiCard(label: 'الأسبوع الأفضل', value: 'أسبوع ${_stats.bestWeek}'),
      ],
    );
  }

  Widget _buildChart() {
    if (widget.sales.isEmpty) return const SizedBox(height: 200);

    final spots = widget.sales.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value);
    }).toList();

    var maxY = _stats.max * 1.18;
    var minY = math.max(0.0, _stats.min * 0.85);

    if (maxY == minY) {
      maxY = minY + 10.0;
    }

    final yRange = maxY - minY;
    final yInterval = _ChartUtils.niceInterval(yRange, steps: 4);

    final reservedSize = _stats.max >= 100000 ? 52.0
        : _stats.max >= 10000 ? 44.0
        : 36.0;

    final xInterval = (widget.sales.length / 4).ceilToDouble();

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: yInterval,
            getDrawingHorizontalLine: (_) => FlLine(
              color: AppColors.goldAccent.withValues(alpha: 0.08),
              strokeWidth: 1,
              dashArray: [5, 6],
            ),
          ),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: xInterval,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= _xLabels.length) return const SizedBox();
                  if (value == meta.min || value == meta.max) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      _xLabels[i],
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 10,
                        fontFamily: 'Almarai',
                      ),
                    ),
                  );
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: yInterval,
                reservedSize: reservedSize,
                getTitlesWidget: (value, meta) {
                  if (value == meta.min || value == meta.max) return const SizedBox();
                  return Text(
                    _ChartUtils.formatCompact(value),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontFamily: 'Almarai',
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.4,
              gradient: const LinearGradient(
                colors: [AppColors.goldAccent, Color(0xFFE8823A)],
              ),
              barWidth: 2.5,
              isStrokeCapRound: true,
              shadow: Shadow(
                color: AppColors.goldAccent.withValues(alpha: 0.35),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
              dotData: FlDotData(
                show: true,
                checkToShowDot: (spot, _) =>
                spot.x == _stats.maxIndex.toDouble() ||
                    spot.x == _stats.minIndex.toDouble(),
                getDotPainter: (spot, percent, bar, index) {
                  final isPeak = index == _stats.maxIndex;
                  return FlDotCirclePainter(
                    radius: 5,
                    color: isPeak ? const Color(0xFF7dd898) : const Color(0xFFf08080),
                    strokeWidth: 2,
                    strokeColor: AppColors.burgundyDark,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.goldAccent.withValues(alpha: 0.25),
                    AppColors.goldAccent.withValues(alpha: 0.0),
                  ],
                  stops: const [0.0, 0.85],
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            enabled: true,
            handleBuiltInTouches: true,
            touchCallback: (event, response) {
              setState(() {});
            },
            getTouchedSpotIndicator: (_, spots) => spots.map((s) {
              return TouchedSpotIndicatorData(
                FlLine(
                  color: AppColors.goldAccent.withValues(alpha: 0.3),
                  strokeWidth: 1.5,
                  dashArray: [4, 4],
                ),
                FlDotData(
                  getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                    radius: 6,
                    color: AppColors.goldAccent,
                    strokeWidth: 2.5,
                    strokeColor: AppColors.burgundyDark,
                  ),
                ),
              );
            }).toList(),
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.burgundyDark.withValues(alpha: 0.95),
              tooltipBorder: BorderSide(
                color: AppColors.goldAccent.withValues(alpha: 0.4),
                width: 1,
              ),
              tooltipBorderRadius: BorderRadius.circular(12),
              tooltipPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              getTooltipItems: (spots) => spots.map((s) {
                final i = s.spotIndex;
                final dateLabel = i < _xLabels.length ? _xLabels[i] : '';
                return LineTooltipItem(
                  '$dateLabel\n',
                  const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 10,
                    fontFamily: 'Almarai',
                  ),
                  children: [
                    TextSpan(
                      text: _ChartUtils.formatFullAmount(s.y),
                      style: const TextStyle(
                        color: AppColors.goldAccent,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Almarai',
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChartStats {
  final double total;
  final double avg;
  final double max;
  final double min;
  final int maxIndex;
  final int minIndex;
  final int bestWeek;
  final double? growthPct;

  const _ChartStats({
    required this.total,
    required this.avg,
    required this.max,
    required this.min,
    required this.maxIndex,
    required this.minIndex,
    required this.bestWeek,
    required this.growthPct,
  });

  factory _ChartStats.from(List<double> sales, double? prevTotal) {
    if (sales.isEmpty) {
      return const _ChartStats(
          total: 0, avg: 0, max: 0, min: 0, maxIndex: 0, minIndex: 0, bestWeek: 1, growthPct: null);
    }

    final total = sales.fold(0.0, (a, b) => a + b);
    final avg = total / sales.length;
    final max = sales.reduce(math.max);
    final min = sales.reduce(math.min);

    int bestWeek = 1;
    double bestWeekSum = 0;
    final weeks = (sales.length / 7).ceil();
    for (int w = 0; w < weeks; w++) {
      final slice = sales.skip(w * 7).take(7);
      final sum = slice.fold(0.0, (a, b) => a + b);
      if (sum > bestWeekSum) {
        bestWeekSum = sum;
        bestWeek = w + 1;
      }
    }

    double? growthPct;
    if (prevTotal != null && prevTotal > 0) {
      growthPct = (total - prevTotal) / prevTotal * 100;
    } else if (sales.length >= 2) {
      final half = sales.length ~/ 2;
      final prev = sales.take(half).fold(0.0, (a, b) => a + b);
      final curr = sales.skip(half).fold(0.0, (a, b) => a + b);
      if (prev > 0) growthPct = (curr - prev) / prev * 100;
    }

    return _ChartStats(
      total: total,
      avg: avg,
      max: max,
      min: min,
      maxIndex: sales.indexOf(max),
      minIndex: sales.indexOf(min),
      bestWeek: bestWeek,
      growthPct: growthPct,
    );
  }
}

abstract class _ChartUtils {
  static String formatCompact(double v) {
    if (v.isNaN || v.isInfinite) return '0';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }

  static String formatFullAmount(double v) {
    if (v.isNaN || v.isInfinite) return '0 د.أ';
    final fmt = NumberFormat('#,##0', 'ar');
    return '${fmt.format(v)} د.أ';
  }

  static double niceInterval(double range, {int steps = 4}) {
    if (range <= 0 || range.isNaN || range.isInfinite) {
      return 1.0;
    }
    final raw = range / steps;
    final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    final norm = raw / mag;
    double nice;
    if (norm < 1.5) {
      nice = 1;
    } else if (norm < 3) {
      nice = 2;
    } else if (norm < 7) {
      nice = 5;
    } else {
      nice = 10;
    }
    return nice * mag;
  }
}

class _GoldTopLine extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.transparent,
            AppColors.goldAccent.withValues(alpha: 0.5),
            Colors.transparent,
          ],
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
    );
  }
}

class _GrowthBadge extends StatelessWidget {
  final double pct;
  const _GrowthBadge({required this.pct});

  @override
  Widget build(BuildContext context) {
    if (pct.isNaN || pct.isInfinite) return const SizedBox();
    final isUp = pct >= 0;
    final color = isUp ? const Color(0xFF7dd898) : const Color(0xFFf08080);
    final bg = isUp
        ? const Color(0xFF7dd898).withValues(alpha: 0.12)
        : const Color(0xFFf08080).withValues(alpha: 0.12);
    final sign = isUp ? '+' : '';
    final arrow = isUp ? '↑' : '↓';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        '$arrow $sign${pct.toStringAsFixed(1)}% مقارنة بالفترة السابقة',
        style: TextStyle(color: color, fontSize: 11, fontFamily: 'Almarai'),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _MiniStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontFamily: 'Almarai')),
        const SizedBox(height: 2),
        Text(
          _ChartUtils.formatCompact(value),
          style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'Almarai'),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;

  const _KpiCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.goldAccent.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.goldAccent.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 10, fontFamily: 'Almarai'),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.goldAccent,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'Almarai',
              ),
            ),
          ],
        ),
      ),
    );
  }
}