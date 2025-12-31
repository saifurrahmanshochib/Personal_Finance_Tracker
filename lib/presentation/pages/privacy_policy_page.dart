import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Privacy Policy')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privacy Policy',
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
              title: '1. Introduction',
              content:
                  'Finance Tracker ("we", "our", or "us") is committed to protecting your privacy. This Privacy Policy explains how we handle your information when you use our mobile application.',
            ),

            _buildSection(
              context,
              title: '2. Information We Collect',
              content:
                  '''We do NOT collect any personal information. Finance Tracker is designed with privacy in mind:
              
• All financial data is stored locally on your device
• We do not have access to your transactions, budgets, or financial information
• No data is transmitted to external servers
• No account registration is required''',
            ),

            _buildSection(
              context,
              title: '3. Data Storage',
              content:
                  'Your financial data is stored exclusively on your device using secure local storage. This means:\n\n• Only you have access to your data\n• Uninstalling the app will delete all data\n• We recommend regular backups',
            ),

            _buildSection(
              context,
              title: '4. Third-Party Services',
              content:
                  'The app does not integrate with any third-party analytics, advertising, or tracking services. Your usage of the app remains completely private.',
            ),

            _buildSection(
              context,
              title: '5. Data Security',
              content:
                  'We implement industry-standard security measures to protect your locally stored data. However, no method of electronic storage is 100% secure, and we cannot guarantee absolute security.',
            ),

            _buildSection(
              context,
              title: '6. Children\'s Privacy',
              content:
                  'Finance Tracker is not intended for children under 13 years of age. We do not knowingly collect information from children.',
            ),

            _buildSection(
              context,
              title: '7. Changes to This Policy',
              content:
                  'We may update this Privacy Policy from time to time. We will notify you of any changes by updating the "Last updated" date at the top of this policy.',
            ),

            _buildSection(
              context,
              title: '8. Your Rights',
              content: '''You have complete control over your data:
              
• View all your data within the app
• Export your data at any time
• Delete all data through the Settings
• Uninstall the app to remove all data''',
            ),

            _buildSection(
              context,
              title: '9. Contact Us',
              content:
                  'If you have any questions about this Privacy Policy or our data practices, please contact us:',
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
