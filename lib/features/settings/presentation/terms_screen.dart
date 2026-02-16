// lib/features/settings/presentation/terms_screen.dart
import 'package:flutter/material.dart';
import 'legal_document_screen.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LegalDocumentScreen(
      title: 'Terms of Service',
      sections: _getTermsSections(),
    );
  }

  List<LegalSection> _getTermsSections() {
    return [
      const LegalSection(
        title: 'Acceptance of Terms',
        content:
            'By accessing and using Syndrok, you accept and agree to be bound by the terms and provisions of this agreement. If you do not agree to abide by these terms, please do not use this service.',
      ),
      const LegalSection(
        title: 'Eligibility',
        content:
            'You must be at least 18 years old to use Syndrok. By using this app, you confirm that you meet this age requirement and have the legal capacity to enter into this agreement.',
      ),
      const LegalSection(
        title: 'Service Description',
        content:
            'Syndrok is a mental wellness platform designed for students. Our services include:',
        subsections: [
          LegalSubsection(
            title: 'Emotional Support Tools',
            content:
                'AI-powered chat support, mood tracking, and guided wellness exercises.',
          ),
          LegalSubsection(
            title: 'Community Features',
            content:
                'Safe spaces for students to connect and share experiences.',
          ),
          LegalSubsection(
            title: 'Personalized Insights',
            content:
                'Data-driven recommendations based on your wellness journey.',
          ),
        ],
      ),
      const LegalSection(
        title: 'Professional Disclaimer',
        content:
            'Syndrok provides emotional support and wellness tools but is NOT a substitute for professional medical or mental health care. Our services do not constitute medical advice, diagnosis, or treatment. If you are experiencing a mental health emergency, please contact local emergency services immediately (911 in the US) or visit your nearest emergency room.',
      ),
      const LegalSection(
        title: 'AI Content Disclaimer',
        content:
            'Syndrok uses artificial intelligence to generate responses and recommendations. While we strive for accuracy, AI-generated content may be incomplete, inaccurate, or inappropriate for your specific situation. Always verify important information with qualified professionals. We do not guarantee the correctness, completeness, or reliability of AI-generated content.',
      ),
      const LegalSection(
        title: 'User Responsibilities',
        content: 'As a user of Syndrok, you agree to:',
        subsections: [
          LegalSubsection(
            title: 'Provide Accurate Information',
            content:
                'Supply truthful and accurate information during registration and use.',
          ),
          LegalSubsection(
            title: 'Maintain Account Security',
            content:
                'Keep your login credentials confidential and notify us immediately of any unauthorized access.',
          ),
          LegalSubsection(
            title: 'Use Service Appropriately',
            content:
                'Not use the service for any illegal, harmful, or abusive purposes.',
          ),
          LegalSubsection(
            title: 'Respect Others',
            content:
                'Treat other users with respect and refrain from harassment, hate speech, or bullying.',
          ),
        ],
      ),
      const LegalSection(
        title: 'Community Guidelines',
        content:
            'Syndrok is committed to providing a safe, supportive environment. Users who violate our community guidelines through harassment, hate speech, discrimination, bullying, or sharing harmful content will face immediate suspension or permanent ban. We have zero tolerance for behavior that threatens the emotional safety of our community.',
      ),
      const LegalSection(
        title: 'Intellectual Property',
        content:
            'All content, features, and functionality of Syndrok, including but not limited to text, graphics, logos, and software, are owned by Syndrok and protected by intellectual property laws. You may not reproduce, distribute, or create derivative works without our express written permission.',
      ),
      const LegalSection(
        title: 'Limitation of Liability',
        content:
            'To the fullest extent permitted by law, Syndrok and its affiliates shall not be liable for any indirect, incidental, special, consequential, or punitive damages arising from your use of the service. Our total liability shall not exceed the amount you paid for the service in the past 12 months.',
      ),
      const LegalSection(
        title: 'Termination',
        content:
            'We reserve the right to suspend or terminate your account at any time for violations of these terms, suspicious activity, or at our sole discretion. You may also delete your account at any time through the app settings.',
      ),
      const LegalSection(
        title: 'Changes to Terms',
        content:
            'We may modify these terms at any time. Material changes will be notified to users via email or in-app notification. Your continued use of the service after changes constitutes acceptance of the new terms.',
      ),
      const LegalSection(
        title: 'Governing Law',
        content:
            'These terms shall be governed by and construed in accordance with the laws of the jurisdiction in which Syndrok operates, without regard to its conflict of law provisions.',
      ),
      const LegalSection(
        title: 'Contact Information',
        content:
            'For questions about these Terms of Service, please contact us at legal@syndrok.com or visit our support center at support.syndrok.com',
      ),
    ];
  }
}