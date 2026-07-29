import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/scan_history.dart';
import '../providers/scan_provider.dart';
import 'dashboard_page.dart';
import 'settings_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final TextEditingController _searchController = TextEditingController();
  _HistoryFilter _activeFilter = _HistoryFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanProvider = context.watch<ScanProvider>();
    final records = _filteredRecords(
      _recordsFromHistory(scanProvider.scanHistory),
    );

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: GoogleFonts.publicSansTextTheme(Theme.of(context).textTheme),
      ),
      child: Scaffold(
        backgroundColor: _HistoryColors.background,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const _HistoryTopBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 24, 16, 112),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Scan History',
                            style: GoogleFonts.publicSans(
                              color: _HistoryColors.onSurface,
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              height: 38 / 30,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Review past diagnoses and track orchard health over time.',
                            style: GoogleFonts.publicSans(
                              color: _HistoryColors.onSurfaceVariant,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              height: 24 / 16,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _SearchAndFilterBar(
                            controller: _searchController,
                            activeFilter: _activeFilter,
                            onChanged: (value) {
                              setState(() {
                                _query = value;
                              });
                            },
                            onFilterPressed: () => _showFilterSheet(context),
                          ),
                          const SizedBox(height: 24),
                          if (records.isEmpty)
                            _NoHistoryResults(query: _query)
                          else
                            for (var i = 0; i < records.length; i++) ...[
                              _HistoryCard(
                                record: records[i],
                                onView: () => _showRecordDetails(
                                  context,
                                  records[i],
                                  scanProvider,
                                ),
                              ),
                              if (i < records.length - 1)
                                const SizedBox(height: 16),
                            ],
                          const _EndOfHistory(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const _HistoryBottomNavigation(),
      ),
    );
  }

  List<_HistoryRecord> _recordsFromHistory(List<ScanHistory> scans) {
    if (scans.isEmpty) {
      return _sampleRecords;
    }

    return scans.map(_recordFromScan).toList();
  }

  _HistoryRecord _recordFromScan(ScanHistory scan) {
    final severity = scan.severity.toLowerCase();
    final isHealthy =
        scan.result.toLowerCase() == 'healthy' || severity == 'none';
    final isHigh = severity == 'high';

    return _HistoryRecord(
      title: isHealthy ? 'No Disease Found' : scan.result,
      badge: isHealthy
          ? 'Healthy'
          : isHigh
          ? 'Pest Alert'
          : 'Treatment Needed',
      date: _formatDate(scan.scanDate),
      image: _imageForScan(scan),
      badgeBackground: isHealthy
          ? _HistoryColors.tertiaryContainer
          : isHigh
          ? _HistoryColors.errorContainer
          : _HistoryColors.secondaryContainer,
      badgeForeground: isHealthy
          ? _HistoryColors.onTertiaryContainer
          : isHigh
          ? _HistoryColors.onErrorContainer
          : _HistoryColors.onSecondaryContainer,
      filter: isHealthy
          ? _HistoryFilter.healthy
          : isHigh
          ? _HistoryFilter.alerts
          : _HistoryFilter.treatment,
      scan: scan,
    );
  }

  ImageProvider _imageForScan(ScanHistory scan) {
    final file = File(scan.imagePath);
    if (file.existsSync()) {
      return FileImage(file);
    }

    return const AssetImage('assets/images/anthracnose_mango_leaf.png');
  }

  List<_HistoryRecord> _filteredRecords(List<_HistoryRecord> records) {
    final normalizedQuery = _query.trim().toLowerCase();

    return records.where((record) {
      final matchesFilter =
          _activeFilter == _HistoryFilter.all || record.filter == _activeFilter;
      final matchesQuery =
          normalizedQuery.isEmpty ||
          record.title.toLowerCase().contains(normalizedQuery) ||
          record.badge.toLowerCase().contains(normalizedQuery) ||
          record.date.toLowerCase().contains(normalizedQuery);

      return matchesFilter && matchesQuery;
    }).toList();
  }

  String _formatDate(DateTime date) {
    const monthNames = [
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

    return '${monthNames[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _HistoryColors.surfaceLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter History',
                  style: GoogleFonts.publicSans(
                    color: _HistoryColors.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                for (final filter in _HistoryFilter.values)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _filterLabel(filter),
                      style: GoogleFonts.publicSans(
                        color: _HistoryColors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: _activeFilter == filter
                        ? const Icon(
                            Icons.check_circle,
                            color: _HistoryColors.primary,
                          )
                        : const Icon(
                            Icons.circle_outlined,
                            color: _HistoryColors.outline,
                          ),
                    onTap: () {
                      setState(() {
                        _activeFilter = filter;
                      });
                      Navigator.pop(context);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _filterLabel(_HistoryFilter filter) {
    switch (filter) {
      case _HistoryFilter.all:
        return 'All scans';
      case _HistoryFilter.alerts:
        return 'Pest alerts';
      case _HistoryFilter.healthy:
        return 'Healthy scans';
      case _HistoryFilter.treatment:
        return 'Treatment needed';
    }
  }

  void _showRecordDetails(
    BuildContext context,
    _HistoryRecord record,
    ScanProvider scanProvider,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _HistoryColors.surfaceLowest,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: 1.8,
                    child: Image(image: record.image, fit: BoxFit.cover),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    _StatusBadge(record: record),
                    const Spacer(),
                    Text(
                      record.date,
                      style: GoogleFonts.publicSans(
                        color: _HistoryColors.outline,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  record.title,
                  style: GoogleFonts.publicSans(
                    color: _HistoryColors.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (record.scan != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Scan type: ${record.scan!.scanType}',
                    style: GoogleFonts.publicSans(
                      color: _HistoryColors.onSurfaceVariant,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton.icon(
                    onPressed: () {
                      scanProvider.deleteScan(record.scan!.id);
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete scan'),
                    style: TextButton.styleFrom(
                      foregroundColor: _HistoryColors.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HistoryTopBar extends StatelessWidget {
  const _HistoryTopBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: _HistoryColors.surfaceLowest,
        border: Border(bottom: BorderSide(color: _HistoryColors.zinc200)),
      ),
      child: Row(
        children: [
          const Icon(Icons.park, color: _HistoryColors.green800, size: 25),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'MangoGuard',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.publicSans(
                color: _HistoryColors.green800,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                height: 1,
              ),
            ),
          ),
          Tooltip(
            message: 'Account',
            child: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.account_circle),
              color: _HistoryColors.zinc600,
              iconSize: 28,
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchAndFilterBar extends StatelessWidget {
  const _SearchAndFilterBar({
    required this.controller,
    required this.activeFilter,
    required this.onChanged,
    required this.onFilterPressed,
  });

  final TextEditingController controller;
  final _HistoryFilter activeFilter;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 48,
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              style: GoogleFonts.publicSans(
                color: _HistoryColors.onSurface,
                fontSize: 16,
                height: 24 / 16,
              ),
              decoration: InputDecoration(
                hintText: 'Search by date or disease...',
                hintStyle: GoogleFonts.publicSans(
                  color: _HistoryColors.outline,
                  fontSize: 16,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: _HistoryColors.outline,
                ),
                filled: true,
                fillColor: _HistoryColors.surfaceLowest,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: _HistoryColors.outlineVariant,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: _HistoryColors.primary,
                    width: 2,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: activeFilter == _HistoryFilter.all
              ? 'Filter'
              : 'Filter: ${_filterLabel(activeFilter)}',
          child: SizedBox.square(
            dimension: 48,
            child: FilledButton(
              onPressed: onFilterPressed,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: activeFilter == _HistoryFilter.all
                    ? _HistoryColors.surfaceContainerHigh
                    : _HistoryColors.primaryFixed,
                foregroundColor: _HistoryColors.onSurfaceVariant,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(color: _HistoryColors.outlineVariant),
                ),
              ),
              child: const Icon(Icons.filter_list),
            ),
          ),
        ),
      ],
    );
  }

  String _filterLabel(_HistoryFilter filter) {
    switch (filter) {
      case _HistoryFilter.all:
        return 'All scans';
      case _HistoryFilter.alerts:
        return 'Pest alerts';
      case _HistoryFilter.healthy:
        return 'Healthy scans';
      case _HistoryFilter.treatment:
        return 'Treatment needed';
    }
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.record, required this.onView});

  final _HistoryRecord record;
  final VoidCallback onView;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _HistoryColors.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _HistoryColors.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                border: Border.all(color: _HistoryColors.outlineVariant),
              ),
              child: Image(image: record.image, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    _StatusBadge(record: record),
                    Text(
                      record.date,
                      style: GoogleFonts.publicSans(
                        color: _HistoryColors.outline,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 20 / 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  record.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.publicSans(
                    color: _HistoryColors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 24 / 18,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            height: 40,
            child: FilledButton(
              onPressed: onView,
              style: FilledButton.styleFrom(
                backgroundColor: _HistoryColors.primary,
                foregroundColor: _HistoryColors.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                textStyle: GoogleFonts.publicSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  height: 24 / 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('View'),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.record});

  final _HistoryRecord record;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: record.badgeBackground,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        record.badge.toUpperCase(),
        style: GoogleFonts.publicSans(
          color: record.badgeForeground,
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1,
        ),
      ),
    );
  }
}

class _NoHistoryResults extends StatelessWidget {
  const _NoHistoryResults({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      decoration: BoxDecoration(
        color: _HistoryColors.surfaceLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _HistoryColors.outlineVariant),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off, color: _HistoryColors.outline, size: 44),
          const SizedBox(height: 10),
          Text(
            query.trim().isEmpty
                ? 'No scans match this filter'
                : 'No results found',
            textAlign: TextAlign.center,
            style: GoogleFonts.publicSans(
              color: _HistoryColors.onSurfaceVariant,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _EndOfHistory extends StatelessWidget {
  const _EndOfHistory();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 32),
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: _HistoryColors.outlineVariant.withValues(alpha: 0.30),
          ),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.inventory_2_outlined,
            color: _HistoryColors.outlineVariant,
            size: 48,
          ),
          const SizedBox(height: 8),
          Text(
            'End of scan history',
            style: GoogleFonts.publicSans(
              color: _HistoryColors.onSurfaceVariant,
              fontSize: 16,
              height: 24 / 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryBottomNavigation extends StatelessWidget {
  const _HistoryBottomNavigation();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _HistoryColors.surfaceLowest,
        border: const Border(top: BorderSide(color: _HistoryColors.zinc200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 14,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 80,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.photo_camera,
                    label: 'Scan',
                    onTap: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DashboardPage(),
                        ),
                        (route) => false,
                      );
                    },
                  ),
                ),
                const Expanded(
                  child: _BottomNavItem(
                    icon: Icons.history,
                    label: 'History',
                    isSelected: true,
                  ),
                ),
                Expanded(
                  child: _BottomNavItem(
                    icon: Icons.settings,
                    label: 'Settings',
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsPage(),
                        ),
                      );
                    },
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
    final color = isSelected ? _HistoryColors.green700 : _HistoryColors.zinc500;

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
              color: isSelected ? _HistoryColors.green50 : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.publicSans(
                    color: color,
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

enum _HistoryFilter { all, alerts, healthy, treatment }

class _HistoryRecord {
  const _HistoryRecord({
    required this.title,
    required this.badge,
    required this.date,
    required this.image,
    required this.badgeBackground,
    required this.badgeForeground,
    required this.filter,
    this.scan,
  });

  final String title;
  final String badge;
  final String date;
  final ImageProvider image;
  final Color badgeBackground;
  final Color badgeForeground;
  final _HistoryFilter filter;
  final ScanHistory? scan;
}

const List<_HistoryRecord> _sampleRecords = [
  _HistoryRecord(
    title: 'Anthracnose',
    badge: 'Pest Alert',
    date: 'Oct 24, 2023',
    image: AssetImage('assets/images/anthracnose_mango_leaf.png'),
    badgeBackground: _HistoryColors.errorContainer,
    badgeForeground: _HistoryColors.onErrorContainer,
    filter: _HistoryFilter.alerts,
  ),
  _HistoryRecord(
    title: 'No Disease Found',
    badge: 'Healthy',
    date: 'Oct 22, 2023',
    image: AssetImage('assets/images/healthy_mango_leaf.png'),
    badgeBackground: _HistoryColors.tertiaryContainer,
    badgeForeground: _HistoryColors.onTertiaryContainer,
    filter: _HistoryFilter.healthy,
  ),
  _HistoryRecord(
    title: 'Powdery Mildew',
    badge: 'Treatment Needed',
    date: 'Oct 18, 2023',
    image: AssetImage('assets/images/healthy_mango_leaf.png'),
    badgeBackground: _HistoryColors.secondaryContainer,
    badgeForeground: _HistoryColors.onSecondaryContainer,
    filter: _HistoryFilter.treatment,
  ),
  _HistoryRecord(
    title: 'Stem End Rot',
    badge: 'Urgent Alert',
    date: 'Oct 15, 2023',
    image: AssetImage('assets/images/anthracnose_mango_leaf.png'),
    badgeBackground: _HistoryColors.errorContainer,
    badgeForeground: _HistoryColors.onErrorContainer,
    filter: _HistoryFilter.alerts,
  ),
];

class _HistoryColors {
  static const Color background = Color(0xFFFBF9F8);
  static const Color surfaceLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerHigh = Color(0xFFEAE8E7);
  static const Color onSurface = Color(0xFF1B1C1C);
  static const Color onSurfaceVariant = Color(0xFF40493D);
  static const Color outline = Color(0xFF707A6C);
  static const Color outlineVariant = Color(0xFFBFCABA);
  static const Color primary = Color(0xFF0D631B);
  static const Color primaryFixed = Color(0xFFA3F69C);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);
  static const Color secondaryContainer = Color(0xFFFF8F00);
  static const Color onSecondaryContainer = Color(0xFF623400);
  static const Color tertiaryContainer = Color(0xFF3A7B39);
  static const Color onTertiaryContainer = Color(0xFFC8FFBF);
  static const Color green50 = Color(0xFFF0FDF4);
  static const Color green700 = Color(0xFF15803D);
  static const Color green800 = Color(0xFF166534);
  static const Color zinc200 = Color(0xFFE4E4E7);
  static const Color zinc500 = Color(0xFF71717A);
  static const Color zinc600 = Color(0xFF52525B);
}
