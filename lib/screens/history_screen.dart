import 'package:flutter/material.dart';
import '../models/plant_scan.dart';
import '../theme/app_theme.dart';
import '../widgets/recent_scan_card.dart';
import 'scan_detail_sheet.dart';

enum HistoryFilter { all, healthy, alerts }

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    super.key,
    required this.scans,
  });

  final List<PlantScan> scans;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  HistoryFilter _selectedFilter = HistoryFilter.all;

  List<PlantScan> get _filteredScans {
    switch (_selectedFilter) {
      case HistoryFilter.all:
        return widget.scans;
      case HistoryFilter.healthy:
        return widget.scans
            .where((scan) => scan.status == ScanStatus.healthy)
            .toList();
      case HistoryFilter.alerts:
        return widget.scans
            .where((scan) => scan.status != ScanStatus.healthy)
            .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<PlantScan> visibleScans = _filteredScans;

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ARCHIVE', style: AppTypography.eyebrow),
            const SizedBox(height: 4),
            const Text('Scan History', style: AppTypography.pageTitle),
            const SizedBox(height: 16),
            Row(
              children: [
                _FilterChip(
                  label: 'All (${widget.scans.length})',
                  selected: _selectedFilter == HistoryFilter.all,
                  onTap: () => setState(() => _selectedFilter = HistoryFilter.all),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Healthy',
                  selected: _selectedFilter == HistoryFilter.healthy,
                  onTap: () =>
                      setState(() => _selectedFilter = HistoryFilter.healthy),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Alerts',
                  selected: _selectedFilter == HistoryFilter.alerts,
                  onTap: () =>
                      setState(() => _selectedFilter = HistoryFilter.alerts),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: visibleScans.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final scan = visibleScans[index];
                  return RecentScanCard(
                    scan: scan,
                    onTap: () => showScanDetailSheet(context, scan),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryGreen : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: BorderSide(
          color: selected ? AppColors.primaryGreen : AppColors.border,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
