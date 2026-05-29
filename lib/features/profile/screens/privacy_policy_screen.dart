import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:visaguide/core/theme/app_theme.dart';
import 'package:visaguide/shared/providers/language_provider.dart';

class PrivacyPolicyScreen extends ConsumerWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(tr.t('privacy_policy')),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(AppSpacing.md),
        child: _PrivacyPolicyContent(),
      ),
    );
  }
}

class _PrivacyPolicyContent extends StatelessWidget {
  const _PrivacyPolicyContent();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _PolicyTitle('Privacy Policy'),
        _PolicyParagraph(
          'Last updated: May 29, 2026\n\n'
          'VisaGuide ("we", "us", or "our") is committed to protecting your privacy. '
          'This Privacy Policy explains how we collect, use, disclose, and safeguard '
          'your information when you use our mobile application.',
        ),
        _PolicySection('1. Information We Collect'),
        _PolicyParagraph(
          'We collect the following categories of information:\n\n'
          '• Account Information: Your name and email address when you create an account.\n\n'
          '• Document Images: Photos and scans of visa-related documents (passports, financial statements, etc.) that you voluntarily upload for AI-assisted verification.\n\n'
          '• Usage Data: Information about how you interact with the app, including features accessed and actions taken, collected automatically to improve the service.\n\n'
          '• Device Information: Device type, operating system version, and app version for technical support and compatibility purposes.',
        ),
        _PolicySection('2. How We Use Your Information'),
        _PolicyParagraph(
          'We use the information we collect to:\n\n'
          '• Create and manage your account.\n'
          '• Provide AI-assisted document verification services.\n'
          '• Display your visa application checklists and track progress.\n'
          '• Improve and personalise the application experience.\n'
          '• Respond to your requests and provide customer support.\n'
          '• Comply with applicable legal obligations.',
        ),
        _PolicySection('3. AI Document Verification'),
        _PolicyParagraph(
          'When you request AI verification of a document, the image you upload is '
          'transmitted to Anthropic\'s Claude API for analysis. Anthropic processes '
          'the image solely to return a verification result; it does not store your '
          'images for its own purposes beyond what its own privacy policy specifies. '
          'Please review Anthropic\'s Privacy Policy at https://www.anthropic.com/privacy '
          'for details on how they handle data sent to their API.',
        ),
        _PolicySection('4. Local Notifications'),
        _PolicyParagraph(
          'If you enable reminders, VisaGuide uses local notifications on your '
          'device to alert you about:\n\n'
          '• Upcoming passport expiry dates that you enter in the app '
          '(at 6 months, 3 months, and 1 month before expiry).\n'
          '• Missing documents for your active visa applications.\n\n'
          'All notification scheduling is performed locally on your device. Your '
          'passport expiry date is stored only on your device and is never transmitted '
          'to our servers. You can disable reminders at any time in Profile > '
          'Notifications, or through your device\'s Settings > Notifications.',
        ),
        _PolicySection('5. Third-Party Services'),
        _PolicyParagraph(
          'We use the following third-party services, each governed by their own privacy policies:\n\n'
          '• Firebase (Google LLC) — Authentication, database storage (Firestore), and file storage (Cloud Storage). See: https://firebase.google.com/support/privacy\n\n'
          '• Anthropic PBC — AI document analysis via the Claude API. See: https://www.anthropic.com/privacy\n\n'
          'We do not sell, trade, or rent your personal information to third parties.',
        ),
        _PolicySection('6. Data Retention'),
        _PolicyParagraph(
          'We retain your personal data for as long as your account is active or as '
          'needed to provide our services. You may delete your account and all '
          'associated data at any time through the Profile > Danger Zone section of '
          'the app. Upon account deletion, your data is permanently removed from our '
          'systems within 30 days, except where retention is required by law.',
        ),
        _PolicySection('7. Data Security'),
        _PolicyParagraph(
          'We implement industry-standard security measures to protect your information, '
          'including encrypted data transmission (HTTPS/TLS), Firebase Security Rules '
          'that restrict data access to the account owner only, and secure cloud '
          'infrastructure. However, no method of transmission over the internet or '
          'electronic storage is 100% secure.',
        ),
        _PolicySection('8. Your Rights and Choices'),
        _PolicyParagraph(
          'Depending on your location, you may have the following rights regarding your personal data:\n\n'
          '• Access: Request a copy of the personal data we hold about you.\n'
          '• Correction: Request that we correct inaccurate or incomplete data.\n'
          '• Deletion: Delete all your data or your entire account directly within the app, or by contacting us.\n'
          '• Portability: Request your data in a portable format.\n'
          '• Objection: Object to certain types of processing.\n\n'
          'To exercise these rights, use the in-app account management features or contact us at the address below.',
        ),
        _PolicySection('9. Children\'s Privacy'),
        _PolicyParagraph(
          'VisaGuide is not directed to children under the age of 13 (or 16 in the '
          'European Economic Area). We do not knowingly collect personal information '
          'from children. If you believe we have inadvertently collected such '
          'information, please contact us immediately so we can delete it.',
        ),
        _PolicySection('10. International Data Transfers'),
        _PolicyParagraph(
          'Your information may be transferred to and processed in countries other '
          'than your country of residence, including the United States, where our '
          'service providers operate. We ensure that such transfers comply with '
          'applicable data protection laws through appropriate safeguards.',
        ),
        _PolicySection('11. Changes to This Policy'),
        _PolicyParagraph(
          'We may update this Privacy Policy from time to time. We will notify you '
          'of any material changes by updating the "Last updated" date at the top of '
          'this page and, where required by law, by providing additional notice '
          '(such as an in-app notification). Your continued use of the app after '
          'any changes constitutes your acceptance of the updated policy.',
        ),
        _PolicySection('12. Contact Us'),
        _PolicyParagraph(
          'If you have any questions, concerns, or requests regarding this Privacy Policy '
          'or your personal data, please contact us at:\n\n'
          'Email: privacy@visaguide.app\n\n'
          'We will respond to your request within 30 days.',
        ),
        SizedBox(height: AppSpacing.xxl),
      ],
    );
  }
}

class _PolicyTitle extends StatelessWidget {
  const _PolicyTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  const _PolicySection(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.sm),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _PolicyParagraph extends StatelessWidget {
  const _PolicyParagraph(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 14,
          height: 1.65,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
