import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_settings.dart';
import '../../core/utils/toast_utils.dart';
import '../../core/services/notification_service.dart';
import '../../data/repositories/tips_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../injection.dart';
import '../../core/services/data_management_service.dart';
import '../../presentation/blocs/transaction/transaction_bloc.dart';
import '../../presentation/blocs/transaction/transaction_event.dart';
import '../../presentation/blocs/category/category_bloc.dart';
import '../../presentation/blocs/category/category_event.dart';
import '../../presentation/blocs/account/account_bloc.dart';
import '../../presentation/blocs/account/account_event.dart';
import '../../presentation/blocs/budget/budget_bloc.dart';
import '../../presentation/blocs/budget/budget_event.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Settings',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Profile Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.primaryDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(51),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          settings.userName.isEmpty
                              ? 'User'
                              : settings.userName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Monthly Budget: ${CurrencyConfig.format(settings.monthlyBudget, settings.currency)}',
                          style: TextStyle(
                            color: Colors.white.withAlpha(179),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showEditProfileDialog(context, settings),
                    icon: Icon(
                      Icons.edit_outlined,
                      color: Colors.white.withAlpha(179),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Preferences Section
            Text(
              'Preferences',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildSettingsTile(
              context,
              icon: Icons.dark_mode_outlined,
              title: 'Dark Mode',
              subtitle: settings.isDarkMode
                  ? 'Dark theme enabled'
                  : 'Light theme enabled',
              trailing: Switch(
                value: settings.isDarkMode,
                onChanged: (value) => settings.toggleDarkMode(value),
                activeTrackColor: AppTheme.primaryColor.withAlpha(128),
              ),
            ),
            _buildSettingsTile(
              context,
              icon: Icons.notifications_outlined,
              title: 'Notifications',
              subtitle: 'Manage alerts and reminders',
              trailing: Switch(
                value: settings.notificationsEnabled,
                onChanged: (value) async {
                  await settings.setNotificationsEnabled(value);
                  if (!value) {
                    NotificationService().cancelAll();
                  } else {
                    // Reschedule enabled ones
                    if (settings.dailyRemindersEnabled) {
                      NotificationService().scheduleDailyReminder(
                        hour: 20,
                        minute: 0,
                      );
                    }
                    if (settings.weeklyTipsEnabled) {
                      final tip = TipsRepository.getRandomTip();
                      NotificationService().scheduleWeeklyTip(
                        tipTitle: tip.title,
                        tipBody: tip.body,
                        dayOfWeek: 1, // Monday
                        hour: 9,
                        minute: 0,
                      );
                    }
                  }
                },
                activeTrackColor: AppTheme.primaryColor.withAlpha(128),
              ),
            ),
            if (settings.notificationsEnabled) ...[
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: _buildSettingsTile(
                  context,
                  icon: Icons.warning_amber_rounded,
                  title: 'Budget Alerts',
                  subtitle: 'Get notified when over budget',
                  trailing: Switch(
                    value: settings.budgetAlertsEnabled,
                    onChanged: (value) =>
                        settings.setBudgetAlertsEnabled(value),
                    activeTrackColor: AppTheme.primaryColor.withAlpha(128),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: _buildSettingsTile(
                  context,
                  icon: Icons.schedule_outlined,
                  title: 'Daily Reminders',
                  subtitle: 'Remind me at 8:00 PM',
                  trailing: Switch(
                    value: settings.dailyRemindersEnabled,
                    onChanged: (value) {
                      settings.setDailyRemindersEnabled(value);
                      if (value) {
                        NotificationService().scheduleDailyReminder(
                          hour: 20,
                          minute: 0,
                        );
                      } else {
                        NotificationService().cancelDailyReminder();
                      }
                    },
                    activeTrackColor: AppTheme.primaryColor.withAlpha(128),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: _buildSettingsTile(
                  context,
                  icon: Icons.lightbulb_outline,
                  title: 'Weekly Tips',
                  subtitle: 'Financial advice on Mondays',
                  trailing: Switch(
                    value: settings.weeklyTipsEnabled,
                    onChanged: (value) {
                      settings.setWeeklyTipsEnabled(value);
                      if (value) {
                        final tip = TipsRepository.getRandomTip();
                        NotificationService().scheduleWeeklyTip(
                          tipTitle: tip.title,
                          tipBody: tip.body,
                          dayOfWeek: 1, // Monday
                          hour: 9,
                          minute: 0,
                        );
                      } else {
                        NotificationService().cancelWeeklyTip();
                      }
                    },
                    activeTrackColor: AppTheme.primaryColor.withAlpha(128),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 16, bottom: 8),
                child: _buildSettingsTile(
                  context,
                  icon: Icons.notifications_active_outlined,
                  title: 'Test Notification',
                  subtitle: 'Send a test notification now',
                  onTap: () async {
                    await NotificationService().showTestNotification();
                    if (context.mounted) {
                      _showSnackBar(context, 'Test notification sent!');
                    }
                  },
                ),
              ),
            ],
            _buildSettingsTile(
              context,
              icon: Icons.attach_money_rounded,
              title: 'Currency',
              subtitle:
                  '${CurrencyConfig.getSymbol(settings.currency)} ${settings.currency}',
              onTap: () => _showCurrencyPicker(context, settings),
            ),
            const SizedBox(height: 24),

            // Data Section
            Text(
              'Data Management',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildSettingsTile(
              context,
              icon: Icons.category_outlined,
              title: 'Manage Categories',
              subtitle: 'Add, edit, or delete categories',
              onTap: () => context.push('/categories'),
            ),
            _buildSettingsTile(
              context,
              icon: Icons.file_download_outlined,
              title: 'Export Data',
              subtitle: 'Export transactions as CSV',
              onTap: () async {
                try {
                  await getIt<DataManagementService>().exportTransactions();
                  if (context.mounted) {
                    _showSnackBar(context, 'Export ready! Choose where to save.');
                  }
                } catch (e) {
                  if (context.mounted) {
                    _showSnackBar(context, 'Export failed: $e', isError: true);
                  }
                }
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.file_upload_outlined,
              title: 'Import Data',
              subtitle: 'Import transactions from file',
              onTap: () async {
                try {
                  final count = await getIt<DataManagementService>()
                      .importTransactions();
                  if (context.mounted) {
                    if (count > 0) {
                      _showSnackBar(
                        context,
                        'Successfully imported $count transactions',
                      );
                      // Refresh transactions list
                      context.read<TransactionBloc>().add(LoadTransactions());
                    } else {
                      _showSnackBar(context, 'Import canceled or failed');
                    }
                  }
                } catch (e) {
                  if (context.mounted) {
                    _showSnackBar(context, 'Import failed: $e', isError: true);
                  }
                }
              },
            ),
            _buildSettingsTile(
              context,
              icon: Icons.delete_outline,
              title: 'Clear All Data',
              subtitle: 'Delete all transactions',
              iconColor: AppTheme.expenseColor,
              onTap: () => _showClearDataDialog(context),
            ),
            const SizedBox(height: 24),

            // About Section
            Text(
              'About',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildSettingsTile(
              context,
              icon: Icons.info_outline,
              title: 'App Version',
              subtitle: '1.0.0',
              onTap: () => context.push('/developer'),
            ),
            _buildSettingsTile(
              context,
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy',
              subtitle: 'Read our privacy policy',
              onTap: () => context.push('/privacy-policy'),
            ),
            _buildSettingsTile(
              context,
              icon: Icons.description_outlined,
              title: 'Terms of Service',
              subtitle: 'Read terms and conditions',
              onTap: () => context.push('/terms-of-service'),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
  }) {
    final theme = Theme.of(context);
    final color = iconColor ?? theme.colorScheme.primary;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall),
        trailing:
            trailing ??
            (onTap != null
                ? Icon(
                    Icons.chevron_right_rounded,
                    color: theme.textTheme.bodySmall?.color,
                  )
                : null),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, AppSettings settings) {
    final nameController = TextEditingController(text: settings.userName);
    final budgetController = TextEditingController(
      text: settings.monthlyBudget.toString(),
    );
    final savingsController = TextEditingController(
      text: settings.savingsGoal.toString(),
    );

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                maxLength: 32,
                decoration: const InputDecoration(
                  labelText: 'Your Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: budgetController,
                keyboardType: TextInputType.number,
                maxLength: 16,
                decoration: InputDecoration(
                  labelText: 'Monthly Budget',
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                  prefixText: '${CurrencyConfig.getSymbol(settings.currency)} ',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: savingsController,
                keyboardType: TextInputType.number,
                maxLength: 16,
                decoration: InputDecoration(
                  labelText: 'Savings Goal',
                  prefixIcon: const Icon(Icons.savings_outlined),
                  prefixText: '${CurrencyConfig.getSymbol(settings.currency)} ',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              settings.updateUserProfile(
                name: nameController.text.trim(),
                monthlyBudget: double.tryParse(budgetController.text),
                savingsGoal: double.tryParse(savingsController.text),
              );
              Navigator.pop(dialogContext);
              _showSnackBar(context, 'Profile updated');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showCurrencyPicker(BuildContext context, AppSettings settings) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Select Currency',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: CurrencyConfig.currencies.length,
                itemBuilder: (context, index) {
                  final currency = CurrencyConfig.currencies[index];
                  final isSelected = settings.currency == currency.code;

                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withAlpha(26),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        currency.symbol,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(currency.code),
                    subtitle: Text('${currency.name} • ${currency.country}'),
                    trailing: isSelected
                        ? const Icon(
                            Icons.check_circle,
                            color: AppTheme.primaryColor,
                          )
                        : null,
                    onTap: () {
                      settings.setCurrency(currency.code);
                      Navigator.pop(sheetContext);
                      _showSnackBar(
                        context,
                        'Currency updated to ${currency.code}',
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This action will permanently delete all your transactions. This cannot be undone.',
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await getIt<DataManagementService>().clearAllData();
                if (context.mounted) {
                  Navigator.of(dialogContext).pop(); // Close dialog
                  // Refresh blocs
                  context.read<TransactionBloc>().add(LoadTransactions());
                  context.read<CategoryBloc>().add(LoadCategories());
                  context.read<AccountBloc>().add(LoadAccounts()); // If used
                  context.read<BudgetBloc>().add(LoadBudgets());

                  _showSnackBar(context, 'Data cleared successfully');
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.of(dialogContext).pop();
                  _showSnackBar(
                    context,
                    'Failed to clear data: $e',
                    isError: true,
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.expenseColor,
            ),
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ToastUtils.show(context, message, isError: isError);
  }
}
