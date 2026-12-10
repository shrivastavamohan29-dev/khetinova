import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../theme/app_theme.dart';
import '../widgets/agrinova_button.dart';
import '../widgets/app_card.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import 'ai_assistant_screen.dart';
import 'disease_guide_screen.dart';
import 'marketplace_screen.dart';

class AnalysisResultScreen extends StatelessWidget {
  final Uint8List? imageBytes;

  const AnalysisResultScreen({super.key, this.imageBytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Analysis Result'),
        backgroundColor: AppColors.darkGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Share result',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Share feature coming soon.')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded),
            tooltip: 'Save result',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Result saved to history.')),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Status header ────────────────────────────────────────────
              AppFeatureCard(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      height: 58,
                      width: 58,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.check_circle_rounded,
                          color: Colors.white, size: 32),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Analysis Complete',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Demo result · Backend AI will provide live diagnosis',
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ── Scanned image ────────────────────────────────────────────
              if (imageBytes != null) ...[
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    child: SizedBox(
                      width: double.infinity,
                      height: 220,
                      child: Image.memory(imageBytes!, fit: BoxFit.cover),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              // ── Key metrics ──────────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Crop Health Summary'),
                    const SizedBox(height: 16),
                    const _MetricGrid(),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── AI Confidence ────────────────────────────────────────────
              AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            color: AppColors.primaryGreen, size: 20),
                        const SizedBox(width: 8),
                        Text('AI Confidence', style: AppTextStyles.headingSm),
                        const Spacer(),
                        const Text(
                          '92%',
                          style: TextStyle(
                            color: AppColors.primaryGreen,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: 0.92,
                        minHeight: 8,
                        backgroundColor: AppColors.lightGreen,
                        valueColor: const AlwaysStoppedAnimation(
                            AppColors.primaryGreen),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'High confidence result based on visual pattern analysis.',
                      style: AppTextStyles.bodySm,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Detected issue ───────────────────────────────────────────
              const _DetectedIssueCard(),

              const SizedBox(height: 16),

              // ── Recommended actions ──────────────────────────────────────
              const _RecommendedActionsCard(),

              const SizedBox(height: 16),

              // ── Prevention ───────────────────────────────────────────────
              const _PreventionCard(),

              const SizedBox(height: 22),

              // ── Actions ──────────────────────────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: PrimaryButton(
                      label: 'Ask AI',
                      icon: Icons.auto_awesome_rounded,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AiAssistantScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: SecondaryButton(
                      label: 'Buy Remedy',
                      icon: Icons.storefront_rounded,
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const MarketplaceScreen()),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              SecondaryButton(
                label: 'Learn About Leaf Rust',
                icon: Icons.menu_book_rounded,
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const DiseaseGuideScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Metric Grid ─────────────────────────────────────────────────────────────

class _MetricGrid extends StatelessWidget {
  const _MetricGrid();

  @override
  Widget build(BuildContext context) {
    final metrics = [
      _Metric('Crop', 'Wheat', AppColors.primaryGreen),
      _Metric('Health', 'Healthy', AppColors.trendUp),
      _Metric('Confidence', '92%', AppColors.primaryGreen),
      _Metric('Disease Risk', 'Low', AppColors.trendUp),
      _Metric('Pest Risk', 'Low', AppColors.trendUp),
      _Metric('Severity', 'Mild', AppColors.warningIcon),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.4,
      ),
      itemCount: metrics.length,
      itemBuilder: (_, i) {
        final m = metrics[i];
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(m.label, style: AppTextStyles.bodySm),
              Text(
                m.value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: m.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Metric {
  final String label;
  final String value;
  final Color color;
  const _Metric(this.label, this.value, this.color);
}

// ─── Detected Issue ───────────────────────────────────────────────────────────

class _DetectedIssueCard extends StatelessWidget {
  const _DetectedIssueCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: AppColors.warningBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: AppColors.warningIcon, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Detected Issue', style: AppTextStyles.headingSm),
              ),
              const StatusBadge(label: 'Mild', style: BadgeStyle.warning),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Wheat Leaf Rust',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Fungal disease · Puccinia triticina',
            style: AppTextStyles.bodyMd,
          ),
          const SizedBox(height: 14),
          _InfoRow(
            title: 'Symptoms',
            text:
                'Orange-brown pustules on leaf surface, premature yellowing, and reduced photosynthesis.',
          ),
          const SizedBox(height: 10),
          _InfoRow(
            title: 'Possible causes',
            text: 'Humid weather conditions, susceptible wheat variety, and high plant density.',
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String title;
  final String text;
  const _InfoRow({required this.title, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.primaryGreen,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(text, style: AppTextStyles.bodyMd),
      ],
    );
  }
}

// ─── Recommended Actions ─────────────────────────────────────────────────────

class _RecommendedActionsCard extends StatelessWidget {
  const _RecommendedActionsCard();

  @override
  Widget build(BuildContext context) {
    final steps = [
      'Remove severely infected leaves immediately.',
      'Apply approved fungicide (Propiconazole 25% EC @ 1ml/L).',
      'Spray in the early morning when temperature is below 30°C.',
      'Ensure proper field drainage and air circulation.',
      'Monitor field every 3 days for the next 2 weeks.',
    ];

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.task_alt_rounded,
                  color: AppColors.primaryGreen, size: 20),
              const SizedBox(width: 8),
              Text('Recommended Actions', style: AppTextStyles.headingSm),
            ],
          ),
          const SizedBox(height: 14),
          ...steps.asMap().entries.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 22,
                      width: 22,
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Center(
                        child: Text(
                          '${e.key + 1}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryGreen,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(e.value, style: AppTextStyles.bodyMd),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}

// ─── Prevention ───────────────────────────────────────────────────────────────

class _PreventionCard extends StatelessWidget {
  const _PreventionCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(18),
      backgroundColor: AppColors.successBg,
      borderColor: AppColors.successBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.shield_outlined,
                  color: AppColors.trendUp, size: 20),
              SizedBox(width: 8),
              Text(
                'Prevention for Next Season',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.successText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _PreventionItem('Use rust-resistant wheat varieties (HD-2967, PBW-343).'),
          _PreventionItem('Maintain recommended plant spacing for airflow.'),
          _PreventionItem('Apply seed treatment with Carboxin 37.5% + Thiram 37.5%.'),
          _PreventionItem('Monitor crops weekly during humid weather.'),
        ],
      ),
    );
  }
}

class _PreventionItem extends StatelessWidget {
  final String text;
  const _PreventionItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('✓ ',
              style: TextStyle(
                  color: AppColors.trendUp, fontWeight: FontWeight.w800)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.successText,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}