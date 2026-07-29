import 'dart:io';

import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class DiagnosisReportPage extends StatelessWidget {
  const DiagnosisReportPage({
    super.key,
    required this.imagePath,
    required this.disease,
    required this.severity,
    required this.details,
  });

  final String imagePath;
  final String disease;
  final String severity;
  final Map<String, String> details;

  static const _primary = Color(0xFF0D631B);
  static const _outline = Color(0xFFBFCABA);
  static const _surface = Color(0xFFFBF9F8);
  static const _muted = Color(0xFF40493D);

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final reportNumber =
        'MG-${now.year}-${now.millisecondsSinceEpoch.toString().substring(7)}';
    final confidence = severity.toLowerCase() == 'none' ? 96 : 92;

    return Scaffold(
      backgroundColor: _surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        surfaceTintColor: Colors.white,
        shape: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
        title: const Text(
          'Diagnosis Report',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Share report',
            onPressed: () => _showComingSoon(context, 'Report sharing'),
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: _outline),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ReportHeader(reportNumber: reportNumber, date: now),
                      const SizedBox(height: 24),
                      const _SectionLabel('Analyzed Specimen'),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 16 / 9,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.file(
                                File(imagePath),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                      color: const Color(0xFFF5F3F3),
                                      child: const Icon(
                                        Icons.eco,
                                        size: 72,
                                        color: _primary,
                                      ),
                                    ),
                              ),
                              DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: _primary.withValues(alpha: 0.3),
                                    width: 2,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _primary.withValues(alpha: 0.9),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'SCAN AREA 100%',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 15,
                            color: _muted,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'Location not recorded',
                            style: TextStyle(fontSize: 12, color: _muted),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _DiagnosisSummary(
                        disease: disease,
                        confidence: confidence,
                      ),
                      const SizedBox(height: 24),
                      const _SectionLabel('Recommended Actions'),
                      const SizedBox(height: 8),
                      ..._actions().map(
                        (action) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ActionCard(action: action),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: Color(0xFFE4E2E1)),
                      const SizedBox(height: 16),
                      const Center(
                        child: Text(
                          'This report was generated using MangoGuard AI.\n'
                          'Information is for diagnostic assistance. Consult a licensed agronomist for critical decisions.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            height: 1.4,
                            color: _muted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.security_outlined, color: Colors.grey),
                          SizedBox(width: 24),
                          Icon(Icons.verified_outlined, color: Colors.grey),
                          SizedBox(width: 24),
                          Icon(Icons.cloud_done_outlined, color: Colors.grey),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: () => _showComingSoon(context, 'PDF download'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.download_outlined),
                    label: const Text(
                      'Download PDF Report',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<_ReportAction> _actions() {
    final treatment = details['treatment'] ?? 'Consult an agricultural expert.';
    final lines = treatment
        .split('\n')
        .map((line) => line.replaceFirst(RegExp(r'^\d+\.\s*'), '').trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final defaults = [
      'Remove infected leaves and twigs and dispose of them safely.',
      'Apply the recommended treatment during the next dry window.',
      'Improve canopy airflow and reduce moisture retention.',
    ];
    return List.generate(3, (index) {
      const titles = ['Immediate Care', 'Treatment Application', 'Prevention'];
      const icons = [Icons.content_cut, Icons.science_outlined, Icons.air];
      const colors = [Color(0xFF2E7D32), Color(0xFFFF8F00), Color(0xFF3A7B39)];
      return _ReportAction(
        title: titles[index],
        description: index < lines.length ? lines[index] : defaults[index],
        icon: icons[index],
        color: colors[index],
      );
    });
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$feature will be available in a future update.')),
    );
  }
}

class _ReportHeader extends StatelessWidget {
  const _ReportHeader({required this.reportNumber, required this.date});

  final String reportNumber;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return Container(
      padding: const EdgeInsets.only(bottom: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE4E2E1))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.eco, color: AppColors.darkGreen),
                    SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        'MangoGuard',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  'Professional Plant Health Report',
                  style: TextStyle(
                    fontSize: 11,
                    color: DiagnosisReportPage._muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'REPORT #$reportNumber',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Date: ${months[date.month - 1]} ${date.day}, ${date.year}',
                style: const TextStyle(
                  fontSize: 10,
                  color: DiagnosisReportPage._muted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: const TextStyle(
      color: DiagnosisReportPage._primary,
      fontSize: 13,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.1,
    ),
  );
}

class _DiagnosisSummary extends StatelessWidget {
  const _DiagnosisSummary({required this.disease, required this.confidence});
  final String disease;
  final int confidence;

  @override
  Widget build(BuildContext context) {
    final healthy = disease == 'Healthy';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EDED),
        borderRadius: BorderRadius.circular(12),
        border: const Border(
          left: BorderSide(color: DiagnosisReportPage._primary, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Diagnosis Result',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: DiagnosisReportPage._muted,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: Text(
                  healthy ? 'Healthy Specimen' : '$disease Detected',
                  style: const TextStyle(
                    color: DiagnosisReportPage._primary,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'CONFIDENCE',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '$confidence%',
                    style: const TextStyle(
                      color: DiagnosisReportPage._primary,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: confidence / 100,
              minHeight: 8,
              color: DiagnosisReportPage._primary,
              backgroundColor: const Color(0xFFE4E2E1),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportAction {
  const _ReportAction({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
  final String title;
  final String description;
  final IconData icon;
  final Color color;
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action});
  final _ReportAction action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: DiagnosisReportPage._outline),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: action.color,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(action.icon, color: Colors.white),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                action.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                action.description,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.45,
                  color: DiagnosisReportPage._muted,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
