// lib/features/settings/presentation/legal_document_screen.dart
import 'package:flutter/material.dart';
import 'package:syndrok/core/theme/context_x.dart';

class LegalDocumentScreen extends StatelessWidget {
  final String title;
  final List<LegalSection> sections;

  const LegalDocumentScreen({
    super.key,
    required this.title,
    required this.sections,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      appBar: AppBar(
        title: Text(
          title,
          style: context.titleLg.copyWith(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: context.text,
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(context.spaceLg),
        itemCount: sections.length + 2, // +2 for header and footer
        itemBuilder: (context, index) {
          if (index == 0) {
            return _buildHeader(context);
          }
          
          if (index == sections.length + 1) {
            return _buildFooter(context);
          }

          final section = sections[index - 1];
          return _buildSection(context, section, index);
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Last Updated: February 2026',
            style: context.caption.copyWith(
              color: context.muted,
              fontStyle: FontStyle.italic,
            ),
          ),
          SizedBox(height: context.spaceSm),
          Container(
            padding: EdgeInsets.all(context.spaceMd),
            decoration: BoxDecoration(
              color: context.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(context.radiusMd),
              border: Border.all(
                color: context.primary.withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: context.primary,
                  size: 20,
                ),
                SizedBox(width: context.spaceSm),
                Expanded(
                  child: Text(
                    'Please read this document carefully',
                    style: context.bodySm.copyWith(
                      color: context.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, LegalSection section, int index) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: context.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: context.bodyLg.copyWith(
                      color: context.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              SizedBox(width: context.spaceSm),
              Expanded(
                child: Text(
                  section.title,
                  style: context.titleMd.copyWith(
                    fontWeight: FontWeight.w700,
                    color: context.text,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.spaceSm),
          Padding(
            padding: EdgeInsets.only(left: 32 + context.spaceSm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  section.content,
                  style: context.body.copyWith(
                    color: context.textSecondary,
                    height: 1.6,
                  ),
                ),
                if (section.subsections.isNotEmpty) ...[
                  SizedBox(height: context.spaceMd),
                  ...section.subsections.map((subsection) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: context.spaceSm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: EdgeInsets.only(top: 8),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: context.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: context.spaceSm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  subsection.title,
                                  style: context.bodyLg.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: context.text,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  subsection.content,
                                  style: context.body.copyWith(
                                    color: context.textSecondary,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.spaceLg),
      child: Container(
        padding: EdgeInsets.all(context.spaceMd),
        decoration: BoxDecoration(
          color: context.surface,
          borderRadius: BorderRadius.circular(context.radiusMd),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Questions?',
              style: context.titleMd.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: context.spaceSm),
            Text(
              'If you have any questions about this document, please contact us at support@syndrok.com',
              style: context.body.copyWith(
                color: context.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ────────────────────────────────────────────────
// Data Models
// ────────────────────────────────────────────────

class LegalSection {
  final String title;
  final String content;
  final List<LegalSubsection> subsections;

  const LegalSection({
    required this.title,
    required this.content,
    this.subsections = const [],
  });
}

class LegalSubsection {
  final String title;
  final String content;

  const LegalSubsection({
    required this.title,
    required this.content,
  });
}