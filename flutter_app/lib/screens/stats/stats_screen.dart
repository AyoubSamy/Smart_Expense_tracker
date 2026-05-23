import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_expense_tracker/core/theme/app_colors.dart';
import 'package:smart_expense_tracker/core/utils/currency_formatter.dart';
import 'package:smart_expense_tracker/core/utils/date_helpers.dart';
import 'package:smart_expense_tracker/models/category.dart';
import 'package:smart_expense_tracker/models/expense.dart';
import 'package:smart_expense_tracker/providers/expense_provider.dart';
import 'package:smart_expense_tracker/providers/theme_provider.dart';

/// Stats screen showing four animated charts:
/// 1. Bar chart — daily spending for the selected month
/// 2. Pie chart — spending by category this month
/// 3. Line chart — monthly totals for the last 6 months
/// 4. Top 5 biggest expenses table
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(selectedMonthProvider);
    final expensesAsync = ref.watch(expensesStreamProvider);
    final currency = ref.watch(currencyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: _MonthSelector(
            selectedMonth: selectedMonth,
            onChanged: (m) =>
                ref.read(selectedMonthProvider.notifier).state = m,
          ),
        ),
      ),
      body: expensesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (expenses) {
          // Filter expenses for selected month
          final monthExpenses = expenses
              .where((e) => DateHelpers.isSameMonth(e.date, selectedMonth))
              .toList();

          if (monthExpenses.isEmpty) {
            return _buildEmptyState(context, selectedMonth);
          }

          return ListView(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              // 1. Daily bar chart
              _SectionCard(
                title: 'Daily Spending',
                subtitle: DateHelpers.formatMonthYear(selectedMonth),
                child: _DailyBarChart(
                    expenses: monthExpenses,
                    month: selectedMonth,
                    currency: currency),
              ),
              const SizedBox(height: 16),

              // 2. Category pie chart
              _SectionCard(
                title: 'By Category',
                subtitle: DateHelpers.formatMonthYear(selectedMonth),
                child: _CategoryPieChart(
                    expenses: monthExpenses, currency: currency),
              ),
              const SizedBox(height: 16),

              // 3. Monthly trend line chart (last 6 months)
              _SectionCard(
                title: 'Monthly Trend',
                subtitle: 'Last 6 months',
                child: _MonthlyLineChart(
                    allExpenses: expenses, currency: currency),
              ),
              const SizedBox(height: 16),

              // 4. Top 5 expenses table
              _SectionCard(
                title: 'Top Expenses',
                subtitle: 'Biggest single transactions ever',
                child: _TopExpensesTable(
                    allExpenses: expenses, currency: currency),
              ),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, DateTime month) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('📊', style: TextStyle(fontSize: 56)),
          const SizedBox(height: 16),
          Text(
            'No data for ${DateHelpers.formatMonthYear(month)}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Start adding expenses to see your stats',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// ── Month Selector ─────────────────────────────────────────────────────────

class _MonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final ValueChanged<DateTime> onChanged;

  const _MonthSelector(
      {required this.selectedMonth, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () => onChanged(DateTime(
                selectedMonth.year, selectedMonth.month - 1)),
          ),
          Text(
            DateHelpers.formatMonthYear(selectedMonth),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: selectedMonth.month == DateTime.now().month &&
                    selectedMonth.year == DateTime.now().year
                ? null
                : () => onChanged(DateTime(
                    selectedMonth.year, selectedMonth.month + 1)),
          ),
        ],
      ),
    );
  }
}

// ── Section Card ───────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;

  const _SectionCard(
      {required this.title, required this.subtitle, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.06)
              : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700)),
          Text(subtitle,
              style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 20),
          child,
        ],
      ),
    );
  }
}

// ── 1. Daily Bar Chart ─────────────────────────────────────────────────────

class _DailyBarChart extends StatelessWidget {
  final List<Expense> expenses;
  final DateTime month;
  final String currency;

  const _DailyBarChart(
      {required this.expenses, required this.month, required this.currency});

  @override
  Widget build(BuildContext context) {
    // Build daily totals map
    final dailyTotals = <int, double>{};
    for (final e in expenses) {
      dailyTotals[e.date.day] =
          (dailyTotals[e.date.day] ?? 0) + e.amount;
    }
    final maxDays = DateHelpers.lastDayOfMonth(month).day;
    final maxY = dailyTotals.values.isEmpty
        ? 100.0
        : dailyTotals.values.reduce((a, b) => a > b ? a : b) * 1.2;

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceBetween,
          maxY: maxY,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => AppColors.primary.withOpacity(0.85),
              getTooltipItem: (group, _, rod, __) => BarTooltipItem(
                '${CurrencyFormatter.formatCompact(rod.toY, currency)}',
                const TextStyle(color: Colors.white, fontSize: 11),
              ),
            ),
          ),
          titlesData: FlTitlesData(
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  // Show every 5th day
                  final day = value.toInt();
                  if (day % 5 == 0 || day == 1 || day == maxDays) {
                    return Text('$day',
                        style: const TextStyle(fontSize: 10));
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
          ),
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (v) => FlLine(
              color: Colors.grey.withOpacity(0.1),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(maxDays, (i) {
            final day = i + 1;
            final amount = dailyTotals[day] ?? 0;
            return BarChartGroupData(
              x: day,
              barRods: [
                BarChartRodData(
                  toY: amount,
                  color: amount > 0
                      ? AppColors.primary
                      : AppColors.primary.withOpacity(0.12),
                  width: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            );
          }),
        ),
        swapAnimationDuration: const Duration(milliseconds: 600),
        swapAnimationCurve: Curves.easeInOut,
      ),
    );
  }
}

// ── 2. Category Pie Chart ──────────────────────────────────────────────────

class _CategoryPieChart extends StatefulWidget {
  final List<Expense> expenses;
  final String currency;

  const _CategoryPieChart(
      {required this.expenses, required this.currency});

  @override
  State<_CategoryPieChart> createState() => _CategoryPieChartState();
}

class _CategoryPieChartState extends State<_CategoryPieChart> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    // Aggregate by category
    final totals = <String, double>{};
    for (final e in widget.expenses) {
      totals[e.categoryId] = (totals[e.categoryId] ?? 0) + e.amount;
    }
    final grandTotal = totals.values.fold(0.0, (a, b) => a + b);

    final sections = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Row(
      children: [
        // Pie chart
        SizedBox(
          height: 180,
          width: 180,
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (event, response) {
                  setState(() {
                    _touchedIndex =
                        response?.touchedSection?.touchedSectionIndex;
                  });
                },
              ),
              sections: sections.asMap().entries.map((entry) {
                final i = entry.key;
                final cat = entry.value.key;
                final amount = entry.value.value;
                final color = Category.colorForId(cat);
                final isTouched = i == _touchedIndex;
                return PieChartSectionData(
                  value: amount,
                  color: color,
                  radius: isTouched ? 72 : 60,
                  showTitle: isTouched,
                  title:
                      '${(amount / grandTotal * 100).toStringAsFixed(0)}%',
                  titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700),
                );
              }).toList(),
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
            swapAnimationDuration: const Duration(milliseconds: 500),
          ),
        ),
        const SizedBox(width: 16),

        // Legend
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: sections.take(6).map((entry) {
              final cat = entry.key;
              final amount = entry.value;
              final emoji = _emoji(cat);
              final color = Category.colorForId(cat);
              final pct = (amount / grandTotal * 100).toStringAsFixed(0);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$emoji $pct%',
                      style: const TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _emoji(String id) {
    const map = {
      'food': '🍔', 'transport': '🚗', 'housing': '🏠', 'health': '💊',
      'entertainment': '🎬', 'shopping': '🛍️', 'education': '📚',
      'savings': '💰', 'other': '📦',
    };
    return map[id] ?? '📦';
  }
}

// ── 3. Monthly Line Chart ──────────────────────────────────────────────────

class _MonthlyLineChart extends StatelessWidget {
  final List<Expense> allExpenses;
  final String currency;

  const _MonthlyLineChart(
      {required this.allExpenses, required this.currency});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    // Build last 6 months totals
    final monthlyTotals = <int, double>{};
    for (var i = 5; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i);
      final key = i; // 0 = 5 months ago, 5 = current
      monthlyTotals[key] = allExpenses
          .where((e) => DateHelpers.isSameMonth(e.date, m))
          .fold(0.0, (s, e) => s + e.amount);
    }

    final maxY = monthlyTotals.values.isEmpty
        ? 100.0
        : monthlyTotals.values.reduce((a, b) => a > b ? a : b) * 1.2;

    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          maxY: maxY,
          minY: 0,
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (touchedSpot) => AppColors.primary.withOpacity(0.85),
              getTooltipItems: (touchedSpots) => touchedSpots
                  .map(
                    (spot) => LineTooltipItem(
                      CurrencyFormatter.formatCompact(spot.y, currency),
                      const TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  )
                  .toList(),
            ),
          ),
          gridData: FlGridData(
            drawVerticalLine: false,
            getDrawingHorizontalLine: (v) => FlLine(
              color: Colors.grey.withOpacity(0.1),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) {
                  final monthOffset = value.toInt();
                  final m = DateTime(now.year, now.month - (5 - monthOffset));
                  return Text(
                    m.month < 10 ? '0${m.month}' : '${m.month}',
                    style: const TextStyle(fontSize: 10),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                6,
                (i) => FlSpot(i.toDouble(), monthlyTotals[i] ?? 0),
              ),
              isCurved: true,
              curveSmoothness: 0.3,
              color: AppColors.primary,
              barWidth: 2.5,
              dotData: FlDotData(
                getDotPainter: (spot, _, __, ___) => FlDotCirclePainter(
                  radius: 4,
                  color: AppColors.primary,
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withOpacity(0.25),
                    AppColors.primary.withOpacity(0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      ),
    );
  }
}

// ── 4. Top Expenses Table ──────────────────────────────────────────────────

class _TopExpensesTable extends StatelessWidget {
  final List<Expense> allExpenses;
  final String currency;

  const _TopExpensesTable(
      {required this.allExpenses, required this.currency});

  @override
  Widget build(BuildContext context) {
    final top5 = List.from(allExpenses)
      ..sort((a, b) => b.amount.compareTo(a.amount));
    final topItems = top5.take(5).toList();

    return Column(
      children: topItems.asMap().entries.map((entry) {
        final i = entry.key;
        final e = entry.value;
        final color = Category.colorForId(e.categoryId);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              // Rank badge
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: i == 0
                      ? const Color(0xFFFFD700)
                      : i == 1
                          ? const Color(0xFFC0C0C0)
                          : i == 2
                              ? const Color(0xFFCD7F32)
                              : Colors.grey.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${i + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: i < 3 ? Colors.white : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Title
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      e.title,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      DateHelpers.formatShort(e.date),
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).textTheme.bodySmall?.color,
                      ),
                    ),
                  ],
                ),
              ),
              // Amount
              Text(
                CurrencyFormatter.formatAmount(e.amount, currency),
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.error,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
