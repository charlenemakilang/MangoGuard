import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'package:uuid/uuid.dart';
import '../providers/scan_provider.dart';
import '../constants/app_constants.dart';
import '../models/scan_history.dart';
import '../services/localization_service.dart';
import 'dashboard_page.dart';
import 'diagnosis_report_page.dart';

class ScanResultsPage extends StatefulWidget {
  final String imagePath;
  final String scanType;

  const ScanResultsPage({
    super.key,
    required this.imagePath,
    required this.scanType,
  });

  @override
  State<ScanResultsPage> createState() => _ScanResultsPageState();
}

class _ScanResultsPageState extends State<ScanResultsPage> {
  bool _isScanning = true;
  String _detectedDisease = '';
  Map<String, String> _diseaseDetails = {};

  @override
  void initState() {
    super.initState();
    _simulateScanning();
  }

  Future<void> _simulateScanning() async {
    // Simulate ML model processing
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) {
      return;
    }

    // In a real app, this would come from the TFLite model
    // For demo purposes, randomly select a disease
    final diseases = widget.scanType == 'leaf'
        ? Diseases.leafDiseases
        : Diseases.fruitDiseases;

    // For demo, sometimes return healthy, sometimes a random disease
    final randomIndex = DateTime.now().millisecondsSinceEpoch % diseases.length;
    final detectedDisease = diseases[randomIndex];
    final diseaseDetails = Diseases.getDiseaseDetails(detectedDisease);

    final scanProvider = Provider.of<ScanProvider>(context, listen: false);
    await scanProvider.addScan(
      ScanHistory(
        id: const Uuid().v4(),
        imagePath: widget.imagePath,
        scanType: widget.scanType,
        result: detectedDisease,
        severity: diseaseDetails['severity'] ?? 'Unknown',
        scanDate: DateTime.now(),
      ),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _detectedDisease = detectedDisease;
      _diseaseDetails = diseaseDetails;
      _isScanning = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scanProvider = Provider.of<ScanProvider>(context);
    final currentLang = scanProvider.currentLanguage;

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        title: Text(
          LocalizationService.translate('scanResult', currentLang),
          style: const TextStyle(color: AppColors.white),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image Display
            Container(
              height: 250,
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: DecorationImage(
                  image: FileImage(File(widget.imagePath)),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            if (_isScanning)
              _buildScanningView(context, currentLang)
            else
              _buildResultsView(context, currentLang),
          ],
        ),
      ),
    );
  }

  Widget _buildScanningView(BuildContext context, String currentLang) {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        children: [
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGreen),
            strokeWidth: 4,
          ),
          const SizedBox(height: 24),
          Text(
            LocalizationService.translate('processing', currentLang),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResultsView(BuildContext context, String currentLang) {
    final isHealthy = _detectedDisease == 'Healthy';
    final severityColor = _getSeverityColor(
      _diseaseDetails['severity'] ?? 'Unknown',
    );

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Result Status Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isHealthy
                  ? AppColors.lightGreen.withValues(alpha: 0.2)
                  : severityColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(
                  isHealthy ? Icons.check_circle : Icons.warning_amber_rounded,
                  color: isHealthy ? AppColors.primaryGreen : severityColor,
                  size: 48,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHealthy
                            ? LocalizationService.translate(
                                'plantHealthy',
                                currentLang,
                              )
                            : LocalizationService.translate(
                                'diseaseDetected',
                                currentLang,
                              ),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isHealthy
                              ? AppColors.primaryGreen
                              : severityColor,
                        ),
                      ),
                      Text(
                        _detectedDisease,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Severity
          Text(
            LocalizationService.translate('severity', currentLang),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: severityColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _getLocalizedSeverity(
                _diseaseDetails['severity'] ?? 'Unknown',
                currentLang,
              ),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: severityColor,
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Description
          Text(
            LocalizationService.translate('description', currentLang),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _diseaseDetails['description'] ?? '',
            style: const TextStyle(
              fontSize: 16,
              height: 1.5,
              color: AppColors.textLight,
            ),
          ),
          const SizedBox(height: 24),
          // Treatment
          Text(
            LocalizationService.translate('treatment', currentLang),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Text(
              _diseaseDetails['treatment'] ?? '',
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: AppColors.textDark,
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DiagnosisReportPage(
                      imagePath: widget.imagePath,
                      disease: _detectedDisease,
                      severity: _diseaseDetails['severity'] ?? 'Unknown',
                      details: _diseaseDetails,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                foregroundColor: AppColors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(Icons.description_outlined),
              label: const Text(
                'View Diagnosis Report',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    LocalizationService.translate('scanAgain', currentLang),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const DashboardPage(),
                      ),
                      (route) => false,
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: AppColors.primaryGreen),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    LocalizationService.translate('backToHome', currentLang),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'high':
        return AppColors.errorRed;
      case 'medium':
        return AppColors.warningOrange;
      case 'low':
        return AppColors.yellow;
      default:
        return AppColors.primaryGreen;
    }
  }

  String _getLocalizedSeverity(String severity, String languageCode) {
    switch (severity.toLowerCase()) {
      case 'high':
        return LocalizationService.translate('high', languageCode);
      case 'medium':
        return LocalizationService.translate('medium', languageCode);
      case 'low':
        return LocalizationService.translate('low', languageCode);
      case 'none':
        return LocalizationService.translate('none', languageCode);
      default:
        return severity;
    }
  }
}
