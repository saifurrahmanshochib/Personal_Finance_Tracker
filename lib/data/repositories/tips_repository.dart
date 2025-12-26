class Tip {
  final String title;
  final String body;

  const Tip({required this.title, required this.body});
}

class TipsRepository {
  static const List<Tip> tips = [
    Tip(
      title: 'Financial Tip: 50/30/20 Rule',
      body:
          'Try allocating 50% of income to needs, 30% to wants, and 20% to savings.',
    ),
    Tip(
      title: 'Financial Tip: Emergency Fund',
      body: 'Aim to save 3-6 months of living expenses for unexpected events.',
    ),
    Tip(
      title: 'Financial Tip: Track Small Expenses',
      body:
          'Small daily purchases like coffee add up. Track them to see where your money goes!',
    ),
    Tip(
      title: 'Financial Tip: Pay Yourself First',
      body: 'Set aside savings automatically as soon as you get paid.',
    ),
    Tip(
      title: 'Financial Tip: Review Subscriptions',
      body: 'Cancel unused subscriptions to save monthly.',
    ),
    Tip(
      title: 'Financial Tip: 24-Hour Rule',
      body: 'Wait 24 hours before making a significant impulse purchase.',
    ),
    Tip(
      title: 'Financial Tip: High-Interest Debt',
      body:
          'Focus on paying off high-interest debt first to save on interest payments.',
    ),
  ];

  static Tip getRandomTip() {
    return tips[DateTime.now().millisecond % tips.length];
  }
}
