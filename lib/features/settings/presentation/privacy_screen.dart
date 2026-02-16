// lib/features/settings/presentation/privacy_screen.dart
import 'package:flutter/material.dart';
import 'legal_document_screen.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LegalDocumentScreen(
      title: 'Privacy Policy',
      sections: _getPrivacySections(),
    );
  }

  List<LegalSection> _getPrivacySections() {
    return [
      const LegalSection(
        title: 'Our Commitment to Privacy',
        content:
            'At Syndrok, we understand that your mental health data is deeply personal. We are committed to protecting your privacy and handling your information with the highest level of care, transparency, and security. This Privacy Policy explains what data we collect, how we use it, and your rights regarding your personal information.',
      ),
      const LegalSection(
        title: 'Information We Collect',
        content: 'We collect several types of information to provide and improve our services:',
        subsections: [
          LegalSubsection(
            title: 'Account Information',
            content:
                'When you create an account, we collect your name, email address, date of birth, gender, and other profile details you provide during onboarding.',
          ),
          LegalSubsection(
            title: 'Wellness Data',
            content:
                'We collect mood logs, journal entries, wellness goals, chat conversations with AI, meditation session data, and other wellness-related information you input into the app.',
          ),
          LegalSubsection(
            title: 'Usage Information',
            content:
                'We automatically collect information about how you use the app, including features accessed, time spent, interaction patterns, and device information (device type, operating system, app version).',
          ),
          LegalSubsection(
            title: 'Location Data (Optional)',
            content:
                'With your explicit permission, we may collect approximate location data to provide location-specific resources or support services.',
          ),
        ],
      ),
      const LegalSection(
        title: 'How We Use Your Information',
        content: 'We use your information for the following purposes:',
        subsections: [
          LegalSubsection(
            title: 'Service Delivery',
            content:
                'To provide personalized wellness recommendations, AI chat responses, mood insights, and other core features of Syndrok.',
          ),
          LegalSubsection(
            title: 'Service Improvement',
            content:
                'To analyze usage patterns, improve our AI models, develop new features, and enhance overall user experience.',
          ),
          LegalSubsection(
            title: 'Communication',
            content:
                'To send you important updates, wellness reminders, support messages, and respond to your inquiries.',
          ),
          LegalSubsection(
            title: 'Safety & Security',
            content:
                'To detect and prevent fraud, abuse, security threats, and ensure the safety of our community.',
          ),
          LegalSubsection(
            title: 'Legal Compliance',
            content:
                'To comply with applicable laws, regulations, legal processes, or enforceable governmental requests.',
          ),
        ],
      ),
      const LegalSection(
        title: 'Data Sharing and Disclosure',
        content:
            'We do not sell your personal information to third parties. We may share your information only in the following limited circumstances:',
        subsections: [
          LegalSubsection(
            title: 'With Your Consent',
            content:
                'We will share your information when you explicitly give us permission to do so.',
          ),
          LegalSubsection(
            title: 'Service Providers',
            content:
                'We work with trusted third-party service providers (cloud hosting, analytics, customer support) who process data on our behalf under strict confidentiality agreements.',
          ),
          LegalSubsection(
            title: 'Legal Requirements',
            content:
                'We may disclose information if required by law, court order, or to protect the rights, safety, and security of Syndrok, our users, or the public.',
          ),
          LegalSubsection(
            title: 'Emergency Situations',
            content:
                'If we believe in good faith that disclosure is necessary to prevent imminent harm to yourself or others, we may share relevant information with appropriate authorities or healthcare providers.',
          ),
          LegalSubsection(
            title: 'Business Transfers',
            content:
                'In the event of a merger, acquisition, or sale of assets, your information may be transferred to the new owner, subject to this privacy policy.',
          ),
        ],
      ),
      const LegalSection(
        title: 'Data Security',
        content:
            'We implement industry-standard security measures to protect your information:',
        subsections: [
          LegalSubsection(
            title: 'Encryption',
            content:
                'All data is encrypted in transit (TLS/SSL) and at rest using AES-256 encryption.',
          ),
          LegalSubsection(
            title: 'Access Controls',
            content:
                'Strict access controls ensure that only authorized personnel can access your data, and only when necessary.',
          ),
          LegalSubsection(
            title: 'Regular Audits',
            content:
                'We conduct regular security audits and vulnerability assessments to maintain the highest security standards.',
          ),
          LegalSubsection(
            title: 'Secure Infrastructure',
            content:
                'We use secure cloud infrastructure with redundant backups to protect against data loss.',
          ),
        ],
      ),
      const LegalSection(
        title: 'Data Retention',
        content:
            'We retain your personal information for as long as your account is active or as needed to provide services. If you delete your account, we will delete or anonymize your personal data within 30 days, except where we are required to retain it for legal or regulatory purposes. Anonymized, aggregated data may be retained for research and service improvement.',
      ),
      const LegalSection(
        title: 'Your Privacy Rights',
        content: 'You have the following rights regarding your personal data:',
        subsections: [
          LegalSubsection(
            title: 'Access',
            content:
                'You can request a copy of all personal data we hold about you.',
          ),
          LegalSubsection(
            title: 'Correction',
            content:
                'You can update or correct your personal information at any time through the app settings.',
          ),
          LegalSubsection(
            title: 'Deletion',
            content:
                'You can request deletion of your account and all associated data. This action is irreversible.',
          ),
          LegalSubsection(
            title: 'Data Portability',
            content:
                'You can request an export of your data in a machine-readable format.',
          ),
          LegalSubsection(
            title: 'Opt-Out',
            content:
                'You can opt out of marketing communications, push notifications, and certain data collection features.',
          ),
          LegalSubsection(
            title: 'Withdraw Consent',
            content:
                'Where we process data based on consent, you can withdraw that consent at any time.',
          ),
        ],
      ),
      const LegalSection(
        title: 'Children\'s Privacy',
        content:
            'Syndrok is not intended for users under 18 years of age. We do not knowingly collect personal information from minors. If we discover that we have inadvertently collected data from a minor, we will delete it immediately. If you believe we have collected information from a minor, please contact us at privacy@syndrok.com',
      ),
      const LegalSection(
        title: 'International Data Transfers',
        content:
            'Your information may be transferred to and processed in countries other than your country of residence. These countries may have data protection laws that differ from your country. We ensure appropriate safeguards are in place to protect your data in accordance with this privacy policy.',
      ),
      const LegalSection(
        title: 'Cookies and Tracking',
        content:
            'We use cookies and similar tracking technologies to improve your experience, analyze usage, and provide personalized content. You can control cookie preferences through your device settings, though disabling cookies may limit some functionality.',
      ),
      const LegalSection(
        title: 'Third-Party Links',
        content:
            'Our app may contain links to third-party websites or services. We are not responsible for the privacy practices of these external sites. We encourage you to review their privacy policies before providing any personal information.',
      ),
      const LegalSection(
        title: 'Changes to This Policy',
        content:
            'We may update this Privacy Policy from time to time to reflect changes in our practices or legal requirements. We will notify you of any material changes via email or in-app notification. Your continued use of Syndrok after changes constitutes acceptance of the updated policy.',
      ),
      const LegalSection(
        title: 'Contact Us',
        content:
            'If you have questions, concerns, or requests regarding this Privacy Policy or our data practices, please contact us at:\n\nEmail: privacy@syndrok.com\nSupport: support.syndrok.com\nMail: Syndrok Inc., Privacy Team, [Address]',
      ),
    ];
  }
}