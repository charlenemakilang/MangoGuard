import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/scan_history.dart';
import '../providers/scan_provider.dart';
import 'history_page.dart';
import 'scan_results_page.dart';
import 'settings_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  Future<void> _pickImage(
    BuildContext context,
    ImageSource source,
    String scanType,
  ) async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: source);

    if (image != null && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ScanResultsPage(imagePath: image.path, scanType: scanType),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanProvider = context.watch<ScanProvider>();
    final screenWidth = MediaQuery.sizeOf(context).width;
    final horizontalPadding = screenWidth < 360 ? 20.0 : 24.0;

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: GoogleFonts.publicSansTextTheme(Theme.of(context).textTheme),
      ),
      child: Scaffold(
        backgroundColor: _DashboardColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _DashboardTopBar(onHelpPressed: () => _showHelpDialog(context)),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    42,
                    horizontalPadding,
                    32,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pest & Disease\nDetection',
                            style: GoogleFonts.publicSans(
                              color: _DashboardColors.ink,
                              fontSize: _responsiveTitleSize(screenWidth),
                              fontWeight: FontWeight.w900,
                              height: 1.22,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Protect your harvest by scanning mango leaves\nfor immediate health assessment.',
                            style: GoogleFonts.publicSans(
                              color: _DashboardColors.textSecondary,
                              fontSize: 24,
                              fontWeight: FontWeight.w400,
                              height: 1.48,
                            ),
                          ),
                          const SizedBox(height: 38),
                          _CapturePhotoCard(
                            onTap: () =>
                                _pickImage(context, ImageSource.camera, 'leaf'),
                          ),
                          const SizedBox(height: 24),
                          _GalleryCard(
                            onTap: () => _pickImage(
                              context,
                              ImageSource.gallery,
                              'leaf',
                            ),
                          ),
                          const SizedBox(height: 38),
                          const _TipCard(),
                          const SizedBox(height: 62),
                          _RecentScansHeader(
                            onViewHistory: () => _openHistory(context),
                          ),
                          const SizedBox(height: 16),
                          _RecentScansGrid(
                            scans: scanProvider.scanHistory.take(2).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: _DashboardBottomNavigation(
          onHistoryPressed: () => _openHistory(context),
          onSettingsPressed: () => _openSettings(context),
        ),
      ),
    );
  }

  double _responsiveTitleSize(double width) {
    if (width < 360) {
      return 37;
    }
    if (width > 520) {
      return 48;
    }
    return 43;
  }

  void _openHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const HistoryPage()),
    );
  }

  void _openSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsPage()),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'MangoGuard',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.park,
        color: _DashboardColors.primary,
        size: 36,
      ),
    );
  }
}

class _DashboardTopBar extends StatelessWidget {
  const _DashboardTopBar({required this.onHelpPressed});

  final VoidCallback onHelpPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 96,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: const BoxDecoration(
        color: _DashboardColors.background,
        border: Border(bottom: BorderSide(color: _DashboardColors.divider)),
      ),
      child: Row(
        children: [
          const Icon(Icons.park, color: _DashboardColors.primary, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'MangoGuard',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.publicSans(
                color: _DashboardColors.primary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
          Tooltip(
            message: 'Help',
            child: IconButton.filled(
              onPressed: onHelpPressed,
              icon: const Icon(Icons.question_mark, size: 22),
              style: IconButton.styleFrom(
                backgroundColor: _DashboardColors.help,
                foregroundColor: _DashboardColors.white,
                fixedSize: const Size.square(30),
                minimumSize: const Size.square(30),
                padding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CapturePhotoCard extends StatelessWidget {
  const _CapturePhotoCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _DashboardColors.primary,
      borderRadius: BorderRadius.circular(16),
      elevation: 9,
      shadowColor: Colors.black.withValues(alpha: 0.18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          height: 192,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 114,
                height: 114,
                decoration: BoxDecoration(
                  color: _DashboardColors.lightOverlay,
                  borderRadius: BorderRadius.circular(58),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: _DashboardColors.white,
                  size: 46,
                ),
              ),
              const SizedBox(height: 26),
              Text(
                'Capture Photo',
                style: GoogleFonts.publicSans(
                  color: _DashboardColors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                'Use camera for live detection',
                style: GoogleFonts.publicSans(
                  color: _DashboardColors.white.withValues(alpha: 0.82),
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GalleryCard extends StatelessWidget {
  const _GalleryCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _DashboardColors.background,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 128),
          padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 28),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _DashboardColors.softBorder, width: 1.4),
          ),
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: _DashboardColors.galleryIconBackground,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.collections,
                  color: _DashboardColors.galleryIcon,
                  size: 38,
                ),
              ),
              const SizedBox(width: 36),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Select from Gallery',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.publicSans(
                        color: _DashboardColors.ink,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                        height: 1.12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Upload existing leaf images',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.publicSans(
                        color: _DashboardColors.textSecondary,
                        fontSize: 18,
                        fontWeight: FontWeight.w400,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(26, 24, 24, 24),
      decoration: BoxDecoration(
        color: _DashboardColors.tipBackground,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60,
            height: 70,
            decoration: BoxDecoration(
              color: _DashboardColors.tipIconBackground,
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.tips_and_updates,
              color: _DashboardColors.tipIcon,
              size: 36,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Tip for Better Results',
                  style: GoogleFonts.publicSans(
                    color: _DashboardColors.tipText,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Ensure the leaf is well-lit and centered.\n'
                  'Avoid blurry shots or shadows to get 99%\n'
                  'accuracy on pest detection.',
                  style: GoogleFonts.publicSans(
                    color: _DashboardColors.tipText.withValues(alpha: 0.9),
                    fontSize: 21,
                    fontWeight: FontWeight.w400,
                    height: 1.48,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentScansHeader extends StatelessWidget {
  const _RecentScansHeader({required this.onViewHistory});

  final VoidCallback onViewHistory;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            'Recent Scans',
            style: GoogleFonts.publicSans(
              color: _DashboardColors.ink,
              fontSize: 35,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ),
        TextButton(
          onPressed: onViewHistory,
          style: TextButton.styleFrom(
            foregroundColor: _DashboardColors.primary,
            padding: const EdgeInsets.fromLTRB(12, 8, 0, 4),
            textStyle: GoogleFonts.publicSans(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          child: const Text('View History'),
        ),
      ],
    );
  }
}

class _RecentScansGrid extends StatelessWidget {
  const _RecentScansGrid({required this.scans});

  final List<ScanHistory> scans;

  @override
  Widget build(BuildContext context) {
    final cards = scans.isEmpty
        ? _sampleCards
        : scans
              .map(
                (scan) => _RecentCardData(
                  title: scan.result.toUpperCase(),
                  subtitle: _scanSubtitle(scan),
                  image: _imageForScan(scan),
                  statusColor: _statusColor(scan),
                  showAlert: scan.severity.toLowerCase() == 'high',
                ),
              )
              .toList();

    return Row(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          Expanded(child: _RecentScanCard(data: cards[i])),
          if (i < cards.length - 1) const SizedBox(width: 24),
        ],
      ],
    );
  }

  String _scanSubtitle(ScanHistory scan) {
    final type = scan.scanType.trim().isEmpty ? 'Mango Leaf' : scan.scanType;
    if (type.toLowerCase() == 'leaf') {
      return 'Mango Leaf';
    }
    if (type.toLowerCase() == 'fruit') {
      return 'Mango Fruit';
    }
    return type;
  }

  ImageProvider _imageForScan(ScanHistory scan) {
    final file = File(scan.imagePath);
    if (file.existsSync()) {
      return FileImage(file);
    }

    return const AssetImage('assets/images/healthy_mango_leaf.png');
  }

  Color _statusColor(ScanHistory scan) {
    switch (scan.severity.toLowerCase()) {
      case 'high':
        return _DashboardColors.alert;
      case 'medium':
        return _DashboardColors.galleryIcon;
      case 'low':
        return _DashboardColors.warning;
      default:
        return _DashboardColors.primary;
    }
  }

  static const List<_RecentCardData> _sampleCards = [
    _RecentCardData(
      title: 'HEALTHY',
      subtitle: 'Carabao Mango',
      image: AssetImage('assets/images/healthy_mango_leaf.png'),
      statusColor: _DashboardColors.primary,
    ),
    _RecentCardData(
      title: 'ANTHRACNOSE',
      subtitle: 'Apple Mango',
      image: AssetImage('assets/images/anthracnose_mango_leaf.png'),
      statusColor: _DashboardColors.alert,
      showAlert: true,
    ),
  ];
}

class _RecentScanCard extends StatelessWidget {
  const _RecentScanCard({required this.data});

  final _RecentCardData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _DashboardColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _DashboardColors.softBorder, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.53,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image(image: data.image, fit: BoxFit.cover),
                if (data.showAlert)
                  Positioned(
                    top: 14,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _DashboardColors.alert,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        'Alert',
                        style: GoogleFonts.publicSans(
                          color: _DashboardColors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(13, 16, 13, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.publicSans(
                    color: data.statusColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  data.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.publicSans(
                    color: _DashboardColors.textSecondary,
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardBottomNavigation extends StatelessWidget {
  const _DashboardBottomNavigation({
    required this.onHistoryPressed,
    required this.onSettingsPressed,
  });

  final VoidCallback onHistoryPressed;
  final VoidCallback onSettingsPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _DashboardColors.white,
        border: Border(top: BorderSide(color: _DashboardColors.divider)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 88,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: _BottomNavItem(
                    icon: Icons.camera_alt,
                    label: 'Scan',
                    isSelected: true,
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.history,
                    label: 'History',
                    onTap: onHistoryPressed,
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.settings,
                    label: 'Settings',
                    onTap: onSettingsPressed,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.label,
    this.isSelected = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected
        ? _DashboardColors.primary
        : _DashboardColors.navInactive;

    return Center(
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: isSelected ? null : onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            constraints: const BoxConstraints(minWidth: 116, minHeight: 72),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: isSelected
                  ? _DashboardColors.selectedNavBackground
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 31),
                const SizedBox(height: 5),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.publicSans(
                    color: color,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentCardData {
  const _RecentCardData({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.statusColor,
    this.showAlert = false,
  });

  final String title;
  final String subtitle;
  final ImageProvider image;
  final Color statusColor;
  final bool showAlert;
}

class _DashboardColors {
  static const Color background = Color(0xFFFFFDFC);
  static const Color white = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF343D32);
  static const Color primary = Color(0xFF08751D);
  static const Color help = Color(0xFF64636C);
  static const Color divider = Color(0xFFE4E1DF);
  static const Color softBorder = Color(0xFFB8CBB4);
  static const Color lightOverlay = Color(0xFF408647);
  static const Color galleryIconBackground = Color(0xFFFFE4C2);
  static const Color galleryIcon = Color(0xFFA55300);
  static const Color tipBackground = Color(0xFF3B843A);
  static const Color tipIconBackground = Color(0xFF64A060);
  static const Color tipIcon = Color(0xFFD0FFC7);
  static const Color tipText = Color(0xFFD2F5CC);
  static const Color alert = Color(0xFFD6242F);
  static const Color warning = Color(0xFFB28E00);
  static const Color navInactive = Color(0xFF6B6B76);
  static const Color selectedNavBackground = Color(0xFFEAFBF0);
}
