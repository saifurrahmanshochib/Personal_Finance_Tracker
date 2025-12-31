import 'package:flutter/material.dart';

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Terms of Service')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Terms of Service',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last updated: December 25, 2025',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 24),

            _buildSection(
              context,
              title: '1. Acceptance of Terms',
              content:
                  'By downloading, installing, or using the Finance Tracker app, you agree to be bound by these Terms of Service. If you do not agree to these terms, please do not use the app.',
            ),

            _buildSection(
              context,
              title: '2. Description of Service',
              content:
                  'Finance Tracker is a personal finance management application that allows users to track their income, expenses, budgets, and financial goals. All data is stored locally on your device.',
            ),

            _buildSection(
              context,
              title: '3. User Responsibilities',
              content: '''You are responsible for:
• Maintaining the accuracy of your financial data
• Keeping your device secure
• Backing up your data regularly
• Using the app in compliance with applicable laws''',
            ),

            _buildSection(
              context,
              title: '4. Data Storage',
              content:
                  'All your financial data is stored locally on your device. We do not collect, store, or have access to your personal financial information. You are responsible for backing up your data.',
            ),

            _buildSection(
              context,
              title: '5. Disclaimer of Warranties',
              content:
                  'The app is provided "as is" without warranties of any kind. We do not guarantee the accuracy of calculations or the suitability of the app for any particular purpose.',
            ),

            _buildSection(
              context,
              title: '6. Limitation of Liability',
              content:
                  'We shall not be liable for any indirect, incidental, special, consequential, or punitive damages resulting from your use of the app.',
            ),

            _buildSection(
              context,
              title: '7. Changes to Terms',
              content:
                  'We reserve the right to modify these terms at any time. Continued use of the app after changes constitutes acceptance of the new terms.',
            ),

            _buildSection(
              context,
              title: '8. Contact',
              content:
                  'If you have any questions about these Terms of Service, please contact us:',
            ),
            _buildContactCard(context),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required String content,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.person_outline, size: 20),
              const SizedBox(width: 12),
              Text(
                'Saifur Rahman Shochib',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.chat_bubble_outline, size: 20),
              const SizedBox(width: 12),
              Text(
                '+880 1521 244240 (WhatsApp only)',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
