import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryGreen = Color(0xFF4CAF50);
  static const Color darkGreen = Color(0xFF2E7D32);
  static const Color lightGreen = Color(0xFF81C784);
  static const Color yellow = Color(0xFFFFC107);
  static const Color lightYellow = Color(0xFFFFECB3);
  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF5F5F5);
  static const Color textDark = Color(0xFF212121);
  static const Color textLight = Color(0xFF757575);
  static const Color errorRed = Color(0xFFE53935);
  static const Color warningOrange = Color(0xFFFF9800);
}

class AppStrings {
  static const String appName = 'Mango Guard';
  static const String tagline = 'Protect Your Mango Crop';
  static const String scanDisease = 'Scan for Diseases';
  static const String scanLeaf = 'Scan Leaf';
  static const String scanFruit = 'Scan Fruit';
  static const String viewHistory = 'Scan History';
  static const String viewReports = 'View Reports';
  static const String chooseLanguage = 'Choose Language';
  static const String english = 'English';
  static const String spanish = 'Español';
  static const String hindi = 'हिंदी';
  static const String recentScans = 'Recent Scans';
  static const String noScansYet = 'No scans yet. Start by scanning a mango leaf or fruit.';
  static const String scanResult = 'Scan Result';
  static const String healthy = 'Healthy';
  static const String treatment = 'Recommended Treatment';
  static const String generateReport = 'Generate PDF Report';
  static const String takePhoto = 'Take Photo';
  static const String pickFromGallery = 'Pick from Gallery';
}

class Diseases {
  static const List<String> leafDiseases = [
    'Healthy',
    'Anthracnose',
    'Bacterial Canker',
    'Cutting Weevil',
    'Die Back',
    'Gall Midge',
    'Powdery Mildew',
    'Sooty Mould',
  ];

  static const List<String> fruitDiseases = [
    'Healthy',
    'Anthracnose',
    'Black Rot',
    'Stem End Rot',
  ];

  static Map<String, String> getDiseaseDetails(String disease) {
    final Map<String, Map<String, String>> details = {
      'Anthracnose': {
        'description': 'A fungal disease that causes dark, sunken lesions on leaves and fruits.',
        'treatment': '1. Apply copper-based fungicides\n2. Remove and destroy infected plant parts\n3. Improve air circulation\n4. Avoid overhead irrigation',
        'severity': 'High',
      },
      'Bacterial Canker': {
        'description': 'Bacterial infection causing leaf spots, twig dieback, and fruit lesions.',
        'treatment': '1. Use copper sprays\n2. Prune infected branches during dry weather\n3. Disinfect pruning tools\n4. Plant resistant varieties',
        'severity': 'High',
      },
      'Powdery Mildew': {
        'description': 'Fungal disease appearing as white powdery growth on leaves.',
        'treatment': '1. Apply sulfur-based fungicides\n2. Improve air circulation\n3. Remove infected leaves\n4. Maintain proper spacing between plants',
        'severity': 'Medium',
      },
      'Healthy': {
        'description': 'Your plant appears healthy! Continue regular maintenance.',
        'treatment': '1. Regular watering\n2. Periodic fertilization\n3. Monitor for any early signs of disease\n4. Maintain good orchard hygiene',
        'severity': 'None',
      },
    };
    return details[disease] ?? {
      'description': 'Disease detected. Please consult with an agricultural expert.',
      'treatment': '1. Isolate infected plants if possible\n2. Contact local agricultural extension office\n3. Document symptoms for expert diagnosis',
      'severity': 'Unknown',
    };
  }
}