import 'package:flutter/material.dart';
import 'models/plant_scan.dart';
import 'screens/auth_screen.dart';
import 'screens/history_screen.dart';
import 'services/auth_service.dart';
import 'screens/home_screen.dart';
import 'screens/scan_detail_sheet.dart';
import 'screens/scan_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({
    super.key,
    this.greetingOverride,
    this.skipAuth = false,
    this.authService,
  });

  final String? greetingOverride;
  final bool skipAuth;
  final AuthService? authService;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthService _auth = widget.authService ?? AuthService();
  late bool _checking = !widget.skipAuth;
  late bool _loggedIn = widget.skipAuth;

  @override
  void initState() {
    super.initState();
    if (_checking) {
      _auth.currentUser().then((user) {
        if (mounted) {
          setState(() {
            _loggedIn = user != null;
            _checking = false;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget home;
    if (_checking) {
      home = const Scaffold(body: Center(child: CircularProgressIndicator()));
    } else if (_loggedIn) {
      home = GardenShell(
        greetingOverride: widget.greetingOverride,
        onLogOut: () async {
          await _auth.logOut();
          if (mounted) setState(() => _loggedIn = false);
        },
      );
    } else {
      home = AuthScreen(
        authService: _auth,
        onAuthenticated: () => setState(() => _loggedIn = true),
      );
    }

    return MaterialApp(
      title: 'Your Garden',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: home,
    );
  }
}

class GardenShell extends StatefulWidget {
  const GardenShell({super.key, this.greetingOverride, this.onLogOut});

  final String? greetingOverride;
  final VoidCallback? onLogOut;

  @override
  State<GardenShell> createState() => _GardenShellState();
}

class _GardenShellState extends State<GardenShell> {
  int _currentIndex = 0;
  late List<PlantScan> _scans = List<PlantScan>.from(samplePlantScans);
  GardenSummary _summary = initialGardenSummary;

  void _selectTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _handleScanCompleted(PlantScan newScan) {
    setState(() {
      _scans = [newScan, ..._scans];
      _summary = GardenSummary(
        plantsCount: _summary.plantsCount + 1,
        alertsCount: _summary.alertsCount +
            (newScan.status == ScanStatus.healthy ? 0 : 1),
        scansCount: _summary.scansCount + 1,
      );
      _currentIndex = 0;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        showScanDetailSheet(context, newScan);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            summary: _summary,
            recentScans: _scans,
            onScanPressed: () => _selectTab(1),
            onSeeAllPressed: () => _selectTab(2),
            greetingOverride: widget.greetingOverride,
          ),
          ScanScreen(onScanCompleted: _handleScanCompleted),
          HistoryScreen(scans: _scans),
        ],
      ),
      bottomNavigationBar: _GardenBottomBar(
        currentIndex: _currentIndex,
        onTap: _selectTab,
        onLogOut: widget.onLogOut,
      ),
    );
  }
}

class _GardenBottomBar extends StatelessWidget {
  const _GardenBottomBar({
    required this.currentIndex,
    required this.onTap,
    this.onLogOut,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback? onLogOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                selected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                icon: Icons.photo_camera_outlined,
                label: 'Scan',
                selected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavItem(
                icon: Icons.access_time,
                label: 'History',
                selected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              if (onLogOut != null)
                _NavItem(
                  icon: Icons.logout,
                  label: 'Log out',
                  selected: false,
                  onTap: onLogOut!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.accentGreen : AppColors.textPrimary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
