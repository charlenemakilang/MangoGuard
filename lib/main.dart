import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/scan_provider.dart';
import 'screens/dashboard_page.dart';
import 'screens/choose_language_page.dart';
import 'constants/app_constants.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ScanProvider(),
      child: MaterialApp(
        title: AppStrings.appName,
        theme: ThemeData(
          primaryColor: AppColors.primaryGreen,
          scaffoldBackgroundColor: AppColors.offWhite,
          fontFamily: 'GoogleSans',
        ),
        debugShowCheckedModeBanner: false,
        home: const AppStartUpChecker(),
      ),
    );
  }
}

class AppStartUpChecker extends StatefulWidget {
  const AppStartUpChecker({super.key});

  @override
  State<AppStartUpChecker> createState() => _AppStartUpCheckerState();
}

class _AppStartUpCheckerState extends State<AppStartUpChecker> {
  bool? _isFirstLaunch;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final scanProvider = Provider.of<ScanProvider>(context, listen: false);
    await scanProvider.initialization;

    if (!mounted) {
      return;
    }

    setState(() {
      _isFirstLaunch = !scanProvider.hasSelectedLanguage;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isFirstLaunch == null) {
      // Show loading splash screen
      return const Scaffold(
        backgroundColor: AppColors.primaryGreen,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.eco,
                size: 100,
                color: AppColors.white,
              ),
              SizedBox(height: 24),
              Text(
                AppStrings.appName,
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: AppColors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // If first launch, go to language selection
    if (_isFirstLaunch!) {
      return const ChooseLanguagePage(isFirstLaunch: true);
    } else {
      // Otherwise go directly to dashboard
      return const DashboardPage();
    }
  }
}
