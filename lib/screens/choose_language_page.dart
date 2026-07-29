import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/scan_provider.dart';
import '../constants/app_constants.dart';
import '../services/localization_service.dart';
import '../screens/dashboard_page.dart';

class ChooseLanguagePage extends StatefulWidget {
  final bool isFirstLaunch;

  const ChooseLanguagePage({super.key, this.isFirstLaunch = false});

  @override
  State<ChooseLanguagePage> createState() => _ChooseLanguagePageState();
}

class _ChooseLanguagePageState extends State<ChooseLanguagePage> {
  String? _selectedLanguage;

  @override
  Widget build(BuildContext context) {
    final scanProvider = Provider.of<ScanProvider>(context);
    final currentLang = scanProvider.currentLanguage;

    // If we're not in first launch mode, show the currently selected language
    if (!widget.isFirstLaunch && _selectedLanguage == null) {
      _selectedLanguage = currentLang;
    }

    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: widget.isFirstLaunch
          ? null
          : AppBar(
              backgroundColor: AppColors.primaryGreen,
              title: Text(
                LocalizationService.translate('chooseLanguage', currentLang),
                style: const TextStyle(color: AppColors.white),
              ),
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppColors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxHeight < 700;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: isCompact ? 24 : 60),
                    Icon(
                      Icons.eco,
                      size: isCompact ? 76 : 100,
                      color: AppColors.primaryGreen,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      AppStrings.appName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: isCompact ? 30 : 36,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      LocalizationService.translate(
                        widget.isFirstLaunch
                            ? 'selectLanguage'
                            : 'chooseLanguage',
                        _selectedLanguage ?? currentLang,
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.textLight,
                      ),
                    ),
                    SizedBox(height: isCompact ? 32 : 60),
                    LanguageCard(
                      languageName: 'English',
                      languageCode: 'en',
                      isSelected: _selectedLanguage == 'en',
                      onTap: () {
                        setState(() {
                          _selectedLanguage = 'en';
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    LanguageCard(
                      languageName: 'Filipino',
                      languageCode: 'fil',
                      isSelected: _selectedLanguage == 'fil',
                      onTap: () {
                        setState(() {
                          _selectedLanguage = 'fil';
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    LanguageCard(
                      languageName: 'Cebuano',
                      languageCode: 'ceb',
                      isSelected: _selectedLanguage == 'ceb',
                      onTap: () {
                        setState(() {
                          _selectedLanguage = 'ceb';
                        });
                      },
                    ),
                    SizedBox(height: isCompact ? 32 : 48),
                    if (widget.isFirstLaunch)
                      ElevatedButton(
                        onPressed: _selectedLanguage == null
                            ? null
                            : () {
                                scanProvider.setLanguage(_selectedLanguage!);
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const DashboardPage(),
                                  ),
                                );
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                        child: Text(
                          LocalizationService.translate(
                            'continue',
                            _selectedLanguage ?? 'en',
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (!widget.isFirstLaunch)
                      ElevatedButton(
                        onPressed: _selectedLanguage == null
                            ? null
                            : () {
                                scanProvider.setLanguage(_selectedLanguage!);
                                Navigator.pop(context);
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          disabledBackgroundColor: Colors.grey[300],
                        ),
                        child: const Text(
                          'Save',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class LanguageCard extends StatelessWidget {
  final String languageName;
  final String languageCode;
  final bool isSelected;
  final VoidCallback onTap;

  const LanguageCard({
    super.key,
    required this.languageName,
    required this.languageCode,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryGreen : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              languageName,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: isSelected ? AppColors.white : AppColors.textDark,
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: AppColors.white, size: 28),
          ],
        ),
      ),
    );
  }
}
