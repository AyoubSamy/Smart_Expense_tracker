import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_expense_tracker/core/constants/app_constants.dart';
import 'package:smart_expense_tracker/core/theme/app_colors.dart';
import 'package:smart_expense_tracker/providers/auth_provider.dart';
import 'package:smart_expense_tracker/providers/expense_provider.dart';
import 'package:smart_expense_tracker/providers/theme_provider.dart';
import 'package:smart_expense_tracker/services/auth_service.dart';

/// Settings screen — account, preferences, data, and about sections.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;

  /// Shows a dialog to edit the monthly budget.
  Future<void> _showBudgetDialog() async {
    final currentBudget = ref.read(monthlyBudgetProvider);
    final controller = TextEditingController(
      text: currentBudget > 0 ? currentBudget.toStringAsFixed(0) : '',
    );
    final newBudget = await showDialog<double>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Monthly Budget'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            hintText: 'Enter budget amount',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final v = double.tryParse(controller.text);
              Navigator.pop(context, v);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newBudget != null) {
      ref.read(monthlyBudgetProvider.notifier).setBudget(newBudget);
      // Sync to Firestore
      final uid = ref.read(authStateProvider).value?.uid;
      if (uid != null) {
        ref
            .read(authServiceProvider)
            .updateUserProfile(uid, {'monthlyBudget': newBudget});
      }
    }
  }

  /// Confirms and clears all expenses for the current user.
  Future<void> _clearAllExpenses() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear All Expenses'),
        content: const Text(
          'This will permanently delete all your expense records. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final expenses = ref.read(expensesStreamProvider).value ?? [];
      for (final e in expenses) {
        await ref.read(expenseNotifierProvider.notifier).deleteExpense(e.id);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All expenses deleted')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeState = ref.watch(themeNotifierProvider);
    final currency = ref.watch(currencyProvider);
    final budget = ref.watch(monthlyBudgetProvider);
    final userAsync = ref.watch(userProfileProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Account Section ─────────────────────────────────────────────
          _SectionHeader(title: 'Account'),
          userAsync.when(
            data: (profile) => _buildAccountTile(
                context, profile?.displayName ?? 'User',
                profile?.email ?? '', profile?.photoUrl, isDark),
            loading: () => const ListTile(title: Text('Loading...')),
            error: (_, __) => const ListTile(title: Text('Error loading profile')),
          ),
          const SizedBox(height: 8),
          _SettingsTile(
            icon: Icons.logout_outlined,
            iconColor: AppColors.error,
            title: 'Sign Out',
            onTap: () async {
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) context.go('/login');
            },
          ),
          const SizedBox(height: 20),

          // ── Preferences Section ──────────────────────────────────────────
          _SectionHeader(title: 'Preferences'),
          _SettingsTile(
            icon: isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            title: 'Dark Mode',
            trailing: Switch(
              value: themeState.isDark,
              onChanged: (_) =>
                  ref.read(themeNotifierProvider.notifier).toggleDarkMode(),
              activeColor: AppColors.primary,
            ),
          ),
          _SettingsTile(
            icon: Icons.currency_exchange_outlined,
            title: 'Currency',
            subtitle: currency,
            onTap: () => _showCurrencyPicker(context, ref, currency),
          ),
          _SettingsTile(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Monthly Budget',
            subtitle: budget > 0
                ? '$budget $currency / month'
                : 'Not set — tap to add',
            onTap: _showBudgetDialog,
          ),
          _SettingsTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            trailing: Switch(
              value: _notificationsEnabled,
              onChanged: (v) => setState(() => _notificationsEnabled = v),
              activeColor: AppColors.primary,
            ),
          ),
          const SizedBox(height: 20),

          // ── Data Section ─────────────────────────────────────────────────
          _SectionHeader(title: 'Data'),
          _SettingsTile(
            icon: Icons.picture_as_pdf_outlined,
            title: 'Export PDF Report',
            onTap: () => context.push('/pdf-preview'),
          ),
          _SettingsTile(
            icon: Icons.delete_outline,
            iconColor: AppColors.error,
            title: 'Clear All Expenses',
            subtitle: 'This cannot be undone',
            onTap: _clearAllExpenses,
          ),
          const SizedBox(height: 20),

          // ── About Section ─────────────────────────────────────────────────
          _SectionHeader(title: 'About'),
          _SettingsTile(
            icon: Icons.info_outline,
            title: AppConstants.appName,
            subtitle: 'Version ${AppConstants.appVersion}',
          ),
          _SettingsTile(
            icon: Icons.smart_toy_outlined,
            title: AppConstants.poweredBy,
            subtitle: 'AI-powered finance insights',
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAccountTile(BuildContext context, String name, String email,
      String? photoUrl, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.06)
              : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: AppColors.primary.withOpacity(0.15),
            backgroundImage:
                photoUrl != null ? NetworkImage(photoUrl) : null,
            child: photoUrl == null
                ? Text(
                    name.isEmpty ? '?' : name[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleMedium),
                Text(email, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showCurrencyPicker(
      BuildContext context, WidgetRef ref, String current) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Currency',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            ...AppConstants.availableCurrencies.map(
              (c) => ListTile(
                title: Text(c),
                trailing: c == current
                    ? const Icon(Icons.check, color: AppColors.primary)
                    : null,
                onTap: () {
                  ref.read(currencyProvider.notifier).setCurrency(c);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section header for the settings page.
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// A single settings list tile.
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.06)
              : Colors.grey.withOpacity(0.1),
        ),
      ),
      child: ListTile(
        leading: Icon(icon,
            color: iconColor ?? AppColors.primary, size: 22),
        title: Text(title),
        subtitle: subtitle != null ? Text(subtitle!) : null,
        trailing: trailing ??
            (onTap != null
                ? const Icon(Icons.chevron_right, size: 18)
                : null),
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
