import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'models.dart';
import 'screens/home_screen.dart';
import 'screens/patients_screen.dart';
import 'screens/result_screen.dart';
import 'screens/screening_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/welcome_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: AppColors.surface,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const OptsamApp());
}

class OptsamApp extends StatelessWidget {
  const OptsamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Optsam Fundus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const WelcomeScreen(),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;

  // Short fade + lift each time a tab opens.
  late final AnimationController _tabAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );

  @override
  void dispose() {
    _tabAnim.dispose();
    super.dispose();
  }

  static const _tabs = [
    _TabInfo('Home', Icons.home_outlined, Icons.home_rounded),
    _TabInfo(
      'Screen',
      Icons.center_focus_weak_outlined,
      Icons.center_focus_strong_rounded,
    ),
    _TabInfo('Patients', Icons.people_outline_rounded, Icons.people_rounded),
    _TabInfo('Settings', Icons.tune_rounded, Icons.tune_rounded),
  ];

  void _goTo(int index) {
    if (_index == index) return;
    setState(() => _index = index);
    _tabAnim.forward(from: 0);
  }

  void _openResult(Patient patient, {EyeSide? eye}) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 280),
        reverseTransitionDuration: const Duration(milliseconds: 220),
        pageBuilder: (_, _, _) =>
            ResultScreen(patient: patient, eye: eye ?? patient.eye),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.06, 0.02),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onNavigate: _goTo, onOpenResult: (p) => _openResult(p)),
      ScreeningScreen(onAnalyzed: (p, eye) => _openResult(p, eye: eye)),
      PatientsScreen(
        onNewScreening: () => _goTo(1),
        onOpenResult: (p) => _openResult(p),
      ),
      const SettingsScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: _buildAppBar(context),
      body: AnimatedBuilder(
        animation: _tabAnim,
        builder: (context, child) {
          final t = Curves.easeOutCubic.transform(_tabAnim.value);
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(0, 12 * (1 - t)),
              child: child,
            ),
          );
        },
        child: IndexedStack(index: _index, children: screens),
      ),
      bottomNavigationBar: _BottomNav(index: _index, tabs: _tabs, onTap: _goTo),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    String title;
    String meta;
    switch (_index) {
      case 1:
        title = 'New screening';
        meta = 'Patient, image, review';
        break;
      case 2:
        title = 'Patients';
        meta = 'Clinic records';
        break;
      case 3:
        title = 'Settings';
        meta = 'Clinic, language, model';
        break;
      default:
        title = '';
        meta = '';
    }

    return AppBar(
      backgroundColor: AppColors.page,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 68,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: _index == 0
          ? Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/images/optsam_logo.png',
                height: 30,
                semanticLabel: 'Optsam Fundus',
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: AppTheme.display,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  meta,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
      actions: [
        _TopIconButton(
          icon: Icons.search_rounded,
          label: 'Search',
          onTap: () =>
              showAppToast(context, 'Search is coming with the records sync'),
        ),
        if (_index == 0) ...[
          const SizedBox(width: 8),
          _TopIconButton(
            icon: Icons.calendar_today_rounded,
            label: 'Notifications',
            onTap: () => showAppToast(context, 'No new notifications'),
          ),
        ],
        const SizedBox(width: 10),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.navy,
              shape: BoxShape.circle,
            ),
            child: const Text(
              'AS',
              style: TextStyle(
                fontFamily: AppTheme.display,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }
}

class _TabInfo {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  const _TabInfo(this.label, this.icon, this.activeIcon);
}

class _TopIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _TopIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: PressScale(
        scale: 0.92,
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, size: 19, color: AppColors.muted),
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int index;
  final List<_TabInfo> tabs;
  final ValueChanged<int> onTap;

  const _BottomNav({
    required this.index,
    required this.tabs,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          child: Row(
            children: [
              for (var i = 0; i < tabs.length; i++)
                Expanded(
                  child: _NavItem(
                    tab: tabs[i],
                    active: i == index,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final _TabInfo tab;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.tab,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.hint;
    return Semantics(
      button: true,
      selected: active,
      label: tab.label,
      child: PressScale(
        scale: 0.93,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
              decoration: BoxDecoration(
                color: active ? AppColors.primarySoft : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    active ? tab.activeIcon : tab.icon,
                    size: 22,
                    color: color,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
