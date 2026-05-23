import 'package:flutter/material.dart';
import 'package:smart_expense_tracker/core/theme/app_colors.dart';

/// A horizontal progress bar showing budget utilization.
/// Color shifts to red when usage exceeds [warnThreshold].
class BudgetProgressBar extends StatelessWidget {
  /// Amount spent so far this month.
  final double spent;

  /// The total monthly budget limit.
  final double budget;

  /// Fraction at which to switch to warning color (default 0.8 = 80%).
  final double warnThreshold;

  const BudgetProgressBar({
    super.key,
    required this.spent,
    required this.budget,
    this.warnThreshold = 0.8,
  });

  @override
  Widget build(BuildContext context) {
    if (budget <= 0) return const SizedBox.shrink();

    final ratio = (spent / budget).clamp(0.0, 1.0);
    final isWarning = ratio >= warnThreshold && ratio < 1.0;
    final isExceeded = ratio >= 1.0;

    Color barColor;
    if (isExceeded) {
      barColor = AppColors.error;
    } else if (isWarning) {
      barColor = AppColors.warning;
    } else {
      barColor = AppColors.success;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Percentage label
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${(ratio * 100).toStringAsFixed(0)}% used',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: barColor,
              ),
            ),
            if (isExceeded)
              Text(
                '🚨 Over budget!',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.error,
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        // Progress track
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(milliseconds: 800),
            tween: Tween<double>(begin: 0, end: ratio),
            curve: Curves.easeOut,
            builder: (context, value, _) {
              return LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Colors.grey.withOpacity(0.15),
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              );
            },
          ),
        ),
      ],
    );
  }
}
