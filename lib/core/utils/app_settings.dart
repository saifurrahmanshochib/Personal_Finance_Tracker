import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class AppSettings extends ChangeNotifier {
  static const String _boxName = 'app_settings';
  static const String _themeKey = 'theme_mode';
  static const String _currencyKey = 'currency';
  static const String _notificationsKey = 'notifications_enabled';
  static const String _budgetAlertsKey = 'budget_alerts_enabled';
  static const String _dailyRemindersKey = 'daily_reminders_enabled';
  static const String _weeklyTipsKey = 'weekly_tips_enabled';
  static const String _onboardingKey = 'onboarding_completed';
  static const String _userNameKey = 'user_name';
  static const String _monthlyBudgetKey = 'monthly_budget';
  static const String _savingsGoalKey = 'savings_goal';

  Box? _box;
  ThemeMode _themeMode = ThemeMode.system;
  String _currency = 'USD';
  bool _notificationsEnabled = true;
  bool _budgetAlertsEnabled = true;
  bool _dailyRemindersEnabled = true;
  bool _weeklyTipsEnabled = true;
  bool _onboardingCompleted = false;
  String _userName = '';
  double _monthlyBudget = 0;
  double _savingsGoal = 0;

  // Getters
  ThemeMode get themeMode => _themeMode;
  String get currency => _currency;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get budgetAlertsEnabled => _budgetAlertsEnabled;
  bool get dailyRemindersEnabled => _dailyRemindersEnabled;
  bool get weeklyTipsEnabled => _weeklyTipsEnabled;
  bool get onboardingCompleted => _onboardingCompleted;
  String get userName => _userName;
  double get monthlyBudget => _monthlyBudget;
  double get savingsGoal => _savingsGoal;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
    _loadSettings();
  }

  void _loadSettings() {
    final themeIndex = _box?.get(_themeKey, defaultValue: 0) as int;
    _themeMode = ThemeMode.values[themeIndex];
    _currency = _box?.get(_currencyKey, defaultValue: 'USD') as String;
    _notificationsEnabled =
        _box?.get(_notificationsKey, defaultValue: true) as bool;
    _budgetAlertsEnabled =
        _box?.get(_budgetAlertsKey, defaultValue: true) as bool;
    _dailyRemindersEnabled =
        _box?.get(_dailyRemindersKey, defaultValue: true) as bool;
    _weeklyTipsEnabled = _box?.get(_weeklyTipsKey, defaultValue: true) as bool;
    _onboardingCompleted =
        _box?.get(_onboardingKey, defaultValue: false) as bool;
    _userName = _box?.get(_userNameKey, defaultValue: '') as String;
    _monthlyBudget = (_box?.get(_monthlyBudgetKey, defaultValue: 0.0) as num)
        .toDouble();
    _savingsGoal = (_box?.get(_savingsGoalKey, defaultValue: 0.0) as num)
        .toDouble();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _box?.put(_themeKey, mode.index);
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool isDark) async {
    await setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setCurrency(String currency) async {
    _currency = currency;
    await _box?.put(_currencyKey, currency);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    await _box?.put(_notificationsKey, enabled);
    notifyListeners();
  }

  Future<void> setBudgetAlertsEnabled(bool enabled) async {
    _budgetAlertsEnabled = enabled;
    await _box?.put(_budgetAlertsKey, enabled);
    notifyListeners();
  }

  Future<void> setDailyRemindersEnabled(bool enabled) async {
    _dailyRemindersEnabled = enabled;
    await _box?.put(_dailyRemindersKey, enabled);
    notifyListeners();
  }

  Future<void> setWeeklyTipsEnabled(bool enabled) async {
    _weeklyTipsEnabled = enabled;
    await _box?.put(_weeklyTipsKey, enabled);
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required String name,
    required double monthlyBudget,
    required double savingsGoal,
    required String currency,
  }) async {
    _userName = name;
    _monthlyBudget = monthlyBudget;
    _savingsGoal = savingsGoal;
    _currency = currency;
    _onboardingCompleted = true;

    await _box?.put(_userNameKey, name);
    await _box?.put(_monthlyBudgetKey, monthlyBudget);
    await _box?.put(_savingsGoalKey, savingsGoal);
    await _box?.put(_currencyKey, currency);
    await _box?.put(_onboardingKey, true);
    notifyListeners();
  }

  Future<void> updateUserProfile({
    String? name,
    double? monthlyBudget,
    double? savingsGoal,
  }) async {
    if (name != null) {
      _userName = name;
      await _box?.put(_userNameKey, name);
    }
    if (monthlyBudget != null) {
      _monthlyBudget = monthlyBudget;
      await _box?.put(_monthlyBudgetKey, monthlyBudget);
    }
    if (savingsGoal != null) {
      _savingsGoal = savingsGoal;
      await _box?.put(_savingsGoalKey, savingsGoal);
    }
    notifyListeners();
  }

  // For testing/development - reset onboarding
  Future<void> resetOnboarding() async {
    _onboardingCompleted = false;
    await _box?.put(_onboardingKey, false);
    notifyListeners();
  }
}

// Comprehensive Currency Configuration with 50+ world currencies
class CurrencyConfig {
  static const List<CurrencyInfo> currencies = [
    // Major currencies
    CurrencyInfo('USD', '\$', 'US Dollar', 'United States'),
    CurrencyInfo('EUR', '€', 'Euro', 'European Union'),
    CurrencyInfo('GBP', '£', 'British Pound', 'United Kingdom'),
    CurrencyInfo('JPY', '¥', 'Japanese Yen', 'Japan'),
    CurrencyInfo('CHF', 'CHF', 'Swiss Franc', 'Switzerland'),
    CurrencyInfo('CAD', 'C\$', 'Canadian Dollar', 'Canada'),
    CurrencyInfo('AUD', 'A\$', 'Australian Dollar', 'Australia'),
    CurrencyInfo('NZD', 'NZ\$', 'New Zealand Dollar', 'New Zealand'),

    // Asian currencies
    CurrencyInfo('CNY', '¥', 'Chinese Yuan', 'China'),
    CurrencyInfo('HKD', 'HK\$', 'Hong Kong Dollar', 'Hong Kong'),
    CurrencyInfo('SGD', 'S\$', 'Singapore Dollar', 'Singapore'),
    CurrencyInfo('KRW', '₩', 'South Korean Won', 'South Korea'),
    CurrencyInfo('TWD', 'NT\$', 'Taiwan Dollar', 'Taiwan'),
    CurrencyInfo('THB', '฿', 'Thai Baht', 'Thailand'),
    CurrencyInfo('MYR', 'RM', 'Malaysian Ringgit', 'Malaysia'),
    CurrencyInfo('IDR', 'Rp', 'Indonesian Rupiah', 'Indonesia'),
    CurrencyInfo('PHP', '₱', 'Philippine Peso', 'Philippines'),
    CurrencyInfo('VND', '₫', 'Vietnamese Dong', 'Vietnam'),
    CurrencyInfo('INR', '₹', 'Indian Rupee', 'India'),
    CurrencyInfo('PKR', '₨', 'Pakistani Rupee', 'Pakistan'),
    CurrencyInfo('BDT', '৳', 'Bangladeshi Taka', 'Bangladesh'),
    CurrencyInfo('LKR', 'Rs', 'Sri Lankan Rupee', 'Sri Lanka'),
    CurrencyInfo('NPR', 'रू', 'Nepalese Rupee', 'Nepal'),

    // Middle Eastern currencies
    CurrencyInfo('AED', 'د.إ', 'UAE Dirham', 'United Arab Emirates'),
    CurrencyInfo('SAR', '﷼', 'Saudi Riyal', 'Saudi Arabia'),
    CurrencyInfo('QAR', 'ر.ق', 'Qatari Riyal', 'Qatar'),
    CurrencyInfo('KWD', 'د.ك', 'Kuwaiti Dinar', 'Kuwait'),
    CurrencyInfo('BHD', '.د.ب', 'Bahraini Dinar', 'Bahrain'),
    CurrencyInfo('OMR', 'ر.ع.', 'Omani Rial', 'Oman'),
    CurrencyInfo('ILS', '₪', 'Israeli Shekel', 'Israel'),
    CurrencyInfo('TRY', '₺', 'Turkish Lira', 'Turkey'),

    // European currencies (non-Euro)
    CurrencyInfo('SEK', 'kr', 'Swedish Krona', 'Sweden'),
    CurrencyInfo('NOK', 'kr', 'Norwegian Krone', 'Norway'),
    CurrencyInfo('DKK', 'kr', 'Danish Krone', 'Denmark'),
    CurrencyInfo('PLN', 'zł', 'Polish Zloty', 'Poland'),
    CurrencyInfo('CZK', 'Kč', 'Czech Koruna', 'Czech Republic'),
    CurrencyInfo('HUF', 'Ft', 'Hungarian Forint', 'Hungary'),
    CurrencyInfo('RON', 'lei', 'Romanian Leu', 'Romania'),
    CurrencyInfo('BGN', 'лв', 'Bulgarian Lev', 'Bulgaria'),
    CurrencyInfo('RUB', '₽', 'Russian Ruble', 'Russia'),
    CurrencyInfo('UAH', '₴', 'Ukrainian Hryvnia', 'Ukraine'),

    // American currencies
    CurrencyInfo('MXN', '\$', 'Mexican Peso', 'Mexico'),
    CurrencyInfo('BRL', 'R\$', 'Brazilian Real', 'Brazil'),
    CurrencyInfo('ARS', '\$', 'Argentine Peso', 'Argentina'),
    CurrencyInfo('CLP', '\$', 'Chilean Peso', 'Chile'),
    CurrencyInfo('COP', '\$', 'Colombian Peso', 'Colombia'),
    CurrencyInfo('PEN', 'S/', 'Peruvian Sol', 'Peru'),

    // African currencies
    CurrencyInfo('ZAR', 'R', 'South African Rand', 'South Africa'),
    CurrencyInfo('NGN', '₦', 'Nigerian Naira', 'Nigeria'),
    CurrencyInfo('EGP', 'E£', 'Egyptian Pound', 'Egypt'),
    CurrencyInfo('KES', 'KSh', 'Kenyan Shilling', 'Kenya'),
    CurrencyInfo('GHS', 'GH₵', 'Ghanaian Cedi', 'Ghana'),
    CurrencyInfo('MAD', 'د.م.', 'Moroccan Dirham', 'Morocco'),

    // Cryptocurrencies (popular)
    CurrencyInfo('BTC', '₿', 'Bitcoin', 'Cryptocurrency'),
    CurrencyInfo('ETH', 'Ξ', 'Ethereum', 'Cryptocurrency'),
  ];

  static String getSymbol(String code) {
    final currency = currencies.firstWhere(
      (c) => c.code == code,
      orElse: () => currencies.first,
    );
    return currency.symbol;
  }

  static CurrencyInfo? getCurrency(String code) {
    try {
      return currencies.firstWhere((c) => c.code == code);
    } catch (_) {
      return null;
    }
  }

  static String format(double amount, String currency) {
    final symbol = getSymbol(currency);
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  static String formatCompact(double amount, String currency) {
    final symbol = getSymbol(currency);
    if (amount >= 1000000) {
      return '$symbol${(amount / 1000000).toStringAsFixed(1)}M';
    } else if (amount >= 1000) {
      return '$symbol${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '$symbol${amount.toStringAsFixed(2)}';
  }

  static String formatWithSign(
    double amount,
    String currency, {
    bool isExpense = false,
  }) {
    final sign = isExpense ? '-' : '+';
    return '$sign${format(amount.abs(), currency)}';
  }
}

class CurrencyInfo {
  final String code;
  final String symbol;
  final String name;
  final String country;

  const CurrencyInfo(this.code, this.symbol, this.name, this.country);
}
