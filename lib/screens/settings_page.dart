import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../constants/app_constants.dart';
import '../providers/scan_provider.dart';
import '../services/localization_service.dart';
import 'choose_language_page.dart';
import 'history_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _darkModeEnabled = false;

  @override
  Widget build(BuildContext context) {
    final scanProvider = context.watch<ScanProvider>();
    final currentLanguage = scanProvider.currentLanguage;
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width >= 720 ? 32.0 : 16.0;

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: GoogleFonts.publicSansTextTheme(Theme.of(context).textTheme),
      ),
      child: Scaffold(
        backgroundColor: _SettingsColors.background,
        body: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              24,
              horizontalPadding,
              128,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SettingsHeader(
                      onHelpPressed: () => _showHelpDialog(context),
                    ),
                    const SizedBox(height: 32),
                    _SettingsSection(
                      title: 'Application Settings',
                      children: [
                        _SettingsTile(
                          leading: const _SettingsIcon(
                            icon: Icons.translate,
                            color: _SettingsColors.secondary,
                          ),
                          title: 'Change Language',
                          subtitle: _languageLabel(currentLanguage),
                          trailing: const Icon(
                            Icons.expand_more,
                            color: _SettingsColors.outline,
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const ChooseLanguagePage(),
                              ),
                            );
                          },
                        ),
                        _SettingsTile(
                          leading: const _SettingsIcon(
                            icon: Icons.dark_mode,
                            color: _SettingsColors.secondary,
                          ),
                          title: 'Dark Mode',
                          trailing: Switch(
                            value: _darkModeEnabled,
                            activeThumbColor: _SettingsColors.white,
                            activeTrackColor: _SettingsColors.primaryFixedDim,
                            inactiveThumbColor: _SettingsColors.white,
                            inactiveTrackColor:
                                _SettingsColors.surfaceContainerHigh,
                            trackOutlineColor: WidgetStateProperty.all(
                              Colors.transparent,
                            ),
                            onChanged: (value) {
                              setState(() {
                                _darkModeEnabled = value;
                              });
                            },
                          ),
                          onTap: () {
                            setState(() {
                              _darkModeEnabled = !_darkModeEnabled;
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _SettingsSection(
                      title: 'About',
                      children: [
                        const _InfoRow(title: 'App Version', value: '1.0.0'),
                        const _InfoRow(
                          title: 'Dataset Version',
                          value: '2.4.1',
                        ),
                        _LinkRow(
                          title: 'Privacy Policy',
                          onTap: () => _showPendingMessage(
                            context,
                            'Privacy Policy is not available yet.',
                          ),
                        ),
                        _LinkRow(
                          title: 'Terms of Service',
                          onTap: () => _showPendingMessage(
                            context,
                            'Terms of Service is not available yet.',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _LogoutButton(
                      onPressed: () => _showPendingMessage(
                        context,
                        'Logout is not connected yet.',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: const _SettingsBottomNavigation(),
      ),
    );
  }

  String _languageLabel(String languageCode) {
    if (languageCode == 'en') {
      return 'English (United States)';
    }

    return LocalizationService.getLanguageName(languageCode);
  }

  void _showHelpDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppStrings.appName,
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.eco,
        color: _SettingsColors.primary,
        size: 36,
      ),
    );
  }

  void _showPendingMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }
}

class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.onHelpPressed});

  final VoidCallback onHelpPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const SizedBox(width: 32, height: 32),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.eco,
                    color: _SettingsColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'MangoGuard',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.publicSans(
                        color: _SettingsColors.primary,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 32 / 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Tooltip(
              message: 'Help',
              child: SizedBox.square(
                dimension: 32,
                child: OutlinedButton(
                  onPressed: onHelpPressed,
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                    side: const BorderSide(color: _SettingsColors.outline),
                    foregroundColor: _SettingsColors.outline,
                  ),
                  child: const Icon(Icons.help_outline, size: 20),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Settings',
          style: GoogleFonts.publicSans(
            color: _SettingsColors.onSurface,
            fontSize: 30,
            fontWeight: FontWeight.w700,
            height: 38 / 30,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Manage your account and app preferences',
          style: GoogleFonts.publicSans(
            color: _SettingsColors.onSurfaceVariant,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 24 / 16,
          ),
        ),
      ],
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: GoogleFonts.publicSans(
            color: _SettingsColors.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
            height: 20 / 12,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: _SettingsColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _SettingsColors.surfaceContainerHigh),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: _SettingsColors.surfaceContainerHigh,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 80),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 16)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.publicSans(
                      color: _SettingsColors.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      height: 24 / 16,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.publicSans(
                        color: _SettingsColors.onSurfaceVariant,
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        height: 20 / 14,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
          ],
        ),
      ),
    );

    if (onTap == null) {
      return content;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: _SettingsColors.surfaceContainerLow,
        highlightColor: _SettingsColors.surfaceContainerLow,
        child: content,
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: _SettingsColors.errorContainer.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.publicSans(
                  color: _SettingsColors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 24 / 16,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: GoogleFonts.publicSans(
                color: _SettingsColors.onSurfaceVariant,
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 24 / 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: _SettingsColors.surfaceContainerLow,
        highlightColor: _SettingsColors.surfaceContainerLow,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: GoogleFonts.publicSans(
                  color: _SettingsColors.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 24 / 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.logout, size: 24),
        label: const Text('Logout'),
        style: FilledButton.styleFrom(
          backgroundColor: _SettingsColors.errorContainer.withValues(
            alpha: 0.40,
          ),
          foregroundColor: _SettingsColors.error,
          elevation: 0,
          textStyle: GoogleFonts.publicSans(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            height: 24 / 16,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _SettingsBottomNavigation extends StatelessWidget {
  const _SettingsBottomNavigation();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _SettingsColors.white,
        border: const Border(top: BorderSide(color: _SettingsColors.zinc200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 80,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.home_outlined,
                    label: 'Home',
                    onTap: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.history,
                    label: 'History',
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const HistoryPage(),
                        ),
                      );
                    },
                  ),
                ),
                const Expanded(
                  child: _BottomNavItem(
                    icon: Icons.settings,
                    label: 'Settings',
                    isSelected: true,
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
    final contentColor = isSelected
        ? _SettingsColors.primary
        : _SettingsColors.zinc500;

    return Center(
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: isSelected ? null : onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minWidth: 88, minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected
                  ? _SettingsColors.primaryFixed.withValues(alpha: 0.30)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: contentColor, size: 24),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.publicSans(
                    color: contentColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    height: 16 / 12,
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

class _SettingsColors {
  static const Color background = Color(0xFFFBF9F8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color primary = Color(0xFF0D631B);
  static const Color primaryFixed = Color(0xFFA3F69C);
  static const Color primaryFixedDim = Color(0xFF88D982);
  static const Color secondary = Color(0xFF8F4E00);
  static const Color surfaceContainerLow = Color(0xFFF5F3F3);
  static const Color surfaceContainerHigh = Color(0xFFEAE8E7);
  static const Color onSurface = Color(0xFF1B1C1C);
  static const Color onSurfaceVariant = Color(0xFF40493D);
  static const Color outline = Color(0xFF707A6C);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color zinc200 = Color(0xFFE4E4E7);
  static const Color zinc500 = Color(0xFF71717A);
}
