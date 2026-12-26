import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';
import 'auth.dart';
import 'clinic_access.dart';
import 'l10n.dart';
import 'models.dart';
import 'screens/admin_screen.dart';
import 'screens/clinic_access_screens.dart';
import 'screens/home_screen.dart';
import 'screens/patients_screen.dart';
import 'screens/result_screen.dart';
import 'screens/screening_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/sign_in_screen.dart';
import 'screens/welcome_screen.dart';
import 'store.dart';
import 'theme.dart';
import 'widgets/common.dart';
import 'widgets/motion.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthService.instance.init();
  await ClinicStore.instance.load();
  try {
    final prefs = await SharedPreferences.getInstance();
    appLanguage.value = prefs.getInt('app_language') ?? 0;
  } catch (_) {}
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

/// Shows the sign-in screen until a Firebase user is signed in,
/// then opens the app shell. Without Firebase it opens the app directly.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService.instance;
    if (!auth.ready) return const AppShell();
    return StreamBuilder<User?>(
      stream: auth.authStateChanges,
      initialData: auth.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) return const SignInScreen();
        return AccessGate(key: ValueKey(user.uid), uid: user.uid);
      },
    );
  }
}

/// Sends Optsam admins to the admin console. Other signed-in users go through
/// the clinic membership gate.
class AccessGate extends StatelessWidget {
  final String uid;

  const AccessGate({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ClinicAccess.instance.adminDoc(uid),
      builder: (context, adminSnap) {
        if (adminSnap.hasError) return const ClinicErrorScreen();
        if (!adminSnap.hasData) return const ClinicLoadingScreen();
        if (adminSnap.data?.exists == true) {
          return AdminScreen(uid: uid);
        }
        return ClinicGate(key: ValueKey('clinic-gate-$uid'), uid: uid);
      },
    );
  }
}

/// Checks the clinic membership. A user without a clinic sends a request,
/// a pending clinic waits, a rejected clinic sees the rejection, and an
/// approved clinic opens its own records.
class ClinicGate extends StatelessWidget {
  final String uid;

  const ClinicGate({super.key, required this.uid});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: ClinicAccess.instance.userDoc(uid),
      builder: (context, userSnap) {
        if (userSnap.hasError) return const ClinicErrorScreen();
        if (!userSnap.hasData) return const ClinicLoadingScreen();
        final data = userSnap.data?.data();
        final clinicId = data?['clinicId'] as String?;
        if (data == null || clinicId == null || clinicId.isEmpty) {
          return const ClinicRequestScreen();
        }
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: ClinicAccess.instance.clinicDoc(clinicId),
          builder: (context, clinicSnap) {
            if (clinicSnap.hasError) return const ClinicErrorScreen();
            if (!clinicSnap.hasData) return const ClinicLoadingScreen();
            final clinic = clinicSnap.data?.data();
            if (clinic == null) return const ClinicRequestScreen();
            if (clinic['status'] == 'approved') {
              return AppShell(
                key: ValueKey('clinic-$clinicId'),
                clinicId: clinicId,
              );
            }
            if (clinic['status'] == 'rejected') {
              return ClinicRejectedScreen(
                clinicName: clinic['name'] as String? ?? '',
              );
            }
            return PendingApprovalScreen(
              clinicName: clinic['name'] as String? ?? '',
              clinicId: clinicId,
            );
          },
        );
      },
    );
  }
}

class AppShell extends StatefulWidget {
  final String? clinicId;

  const AppShell({super.key, this.clinicId});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  int _index = 0;

  // Short fade + lift + scale each time a tab opens.
  late final AnimationController _tabAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    value: 1,
  );

  @override
  void initState() {
    super.initState();
    ClinicStore.instance.attachClinic(widget.clinicId);
  }

  @override
  void dispose() {
    ClinicStore.instance.attachClinic(null);
    _tabAnim.dispose();
    super.dispose();
  }

  List<_TabInfo> get _tabs => [
    _TabInfo(
      t('Home'),
      AppIcons.house,
      AppIcons.houseFill,
    ),
    _TabInfo(
      t('Screen'),
      AppIcons.crosshair,
      AppIcons.crosshairFill,
    ),
    _TabInfo(
      t('Patients'),
      AppIcons.users,
      AppIcons.usersFill,
    ),
    _TabInfo(
      t('Settings'),
      AppIcons.gear,
      AppIcons.gearFill,
    ),
  ];

  void _goTo(int index) {
    if (_index == index) return;
    setState(() => _index = index);
    _tabAnim.forward(from: 0);
  }

  void _openResult(Patient patient, {EyeSide? eye, int? quality, GradeDetail? detail}) {
    final latest = ClinicStore.instance.byId(patient.id) ?? patient;
    Navigator.of(context).push(
      BackdropScaleRoute<void>(
        builder: (_) => ResultScreen(
          patient: latest,
          eye: eye ?? latest.eye,
          quality: quality,
          detail: detail,
        ),
      ),
    );
  }

  List<Widget> _buildScreens() {
    return [
      HomeScreen(onNavigate: _goTo, onOpenResult: (p) => _openResult(p)),
      ScreeningScreen(
        onAnalyzed: (p, eye, quality, detail) =>
            _openResult(p, eye: eye, quality: quality, detail: detail),
      ),
      PatientsScreen(
        onNewScreening: () => _goTo(1),
        onOpenResult: (p) => _openResult(p),
      ),
      const SettingsScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) {
        final tabs = _tabs;
        return Scaffold(
          backgroundColor: AppColors.page,
          appBar: _buildAppBar(context),
          body: AnimatedBuilder(
            animation: _tabAnim,
            builder: (context, child) {
              final v = _tabAnim.value;
              final tCurve = Curves.easeOutCubic.transform(v);
              return Opacity(
                opacity: tCurve,
                child: Transform.translate(
                  offset: Offset(0, 14 * (1 - tCurve)),
                  child: Transform.scale(
                    scale: 0.985 + 0.015 * tCurve,
                    child: child,
                  ),
                ),
              );
            },
            child: ListenableBuilder(
              listenable: ClinicStore.instance,
              builder: (context, _) =>
                  IndexedStack(index: _index, children: _buildScreens()),
            ),
          ),
          bottomNavigationBar: _BottomNav(
            index: _index,
            tabs: tabs,
            onTap: _goTo,
          ),
        );
      },
    );
  }

  void _openSearch() {
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x8C0B1229),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Entrance(
          offsetY: 30,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.page,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              top: false,
              child: StatefulBuilder(
                builder: (context, setSheetState) {
                  final query = controller.text;
                  final results = ClinicStore.instance.patients
                      .where((p) => p.matchesQuery(query))
                      .toList();
                  return Padding(
                    padding: EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 14,
                      bottom: 16,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: AppColors.borderStrong,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          t('Find a patient'),
                          style: const TextStyle(
                            fontFamily: AppTheme.display,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: controller,
                          autofocus: true,
                          onChanged: (_) => setSheetState(() {}),
                          decoration: InputDecoration(
                            hintText: t('Search name or patient ID…'),
                            prefixIcon: const Icon(
                              AppIcons.magnifyingGlass,
                              size: 20,
                              color: AppColors.hint,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Flexible(
                          child: results.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 24,
                                  ),
                                  child: Center(
                                    child: Text(
                                      t('No patient matches that search.'),
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  shrinkWrap: true,
                                  itemCount: results.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 8),
                                  itemBuilder: (context, i) {
                                    final p = results[i];
                                    return AppCard(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      shadow: false,
                                      radius: 14,
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.of(sheetContext).pop();
                                          _openResult(p);
                                        },
                                        child: Row(
                                          children: [
                                            PersonAvatar(
                                              initials: p.initials,
                                              style: p.avatarStyle,
                                              size: 36,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    p.name,
                                                    style: AppText.personName,
                                                  ),
                                                  Text(
                                                    '${p.id} · ${t(p.dateLabel)}',
                                                    style: AppText.personMeta,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            GradeChip(p.grade),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _openNotifications() {
    final pending = ClinicStore.instance.pendingReferralList;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x8C0B1229),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final pendingText = pending.length == 1
            ? '${pending.length} ${t('Patient').toLowerCase()} ${t('still need a referral.~~one')}'
            : '${pending.length} ${t('Patients').toLowerCase()} ${t('still need a referral.')}';
        return Entrance(
          offsetY: 30,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.page,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.borderStrong,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      t('Pending referrals'),
                      style: const TextStyle(
                        fontFamily: AppTheme.display,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pending.isEmpty
                          ? t('All referrals are sent.')
                          : pendingText,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (pending.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          children: [
                            const Icon(
                              AppIcons.checkCircle,
                              color: AppColors.success,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(t('Nothing pending right now.')),
                          ],
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: pending.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, i) {
                            final p = pending[i];
                            return AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              shadow: false,
                              radius: 14,
                              child: InkWell(
                                onTap: () {
                                  Navigator.of(sheetContext).pop();
                                  _openResult(p);
                                },
                                child: Row(
                                  children: [
                                    PersonAvatar(
                                      initials: p.initials,
                                      style: p.avatarStyle,
                                      size: 36,
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.name,
                                            style: AppText.personName,
                                          ),
                                          Text(
                                            '${p.grade.label} · ${p.eye.label}',
                                            style: AppText.personMeta,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      AppIcons.caretRight,
                                      color: AppColors.hint,
                                    ),
                                  ],
                                ),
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
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    String title;
    String meta;
    switch (_index) {
      case 1:
        title = t('New screening');
        meta = t('Patient, image, review');
        break;
      case 2:
        title = t('Patients');
        meta = t('Clinic records');
        break;
      case 3:
        title = t('Settings');
        meta = t('Clinic, language, model');
        break;
      default:
        title = '';
        meta = '';
    }

    return AppBar(
      backgroundColor: AppColors.page,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 76,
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
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                    letterSpacing: -0.2,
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
          icon: AppIcons.magnifyingGlass,
          label: t('Search patients'),
          onTap: _openSearch,
        ),
        if (_index == 0) ...[
          const SizedBox(width: 8),
          _TopIconButton(
            icon: AppIcons.bell,
            label: t('Pending referrals'),
            onTap: _openNotifications,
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
            child: Text(
              AuthService.instance.ready
                  ? AuthService.instance.initials
                  : 'AS',
              style: const TextStyle(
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
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
              decoration: BoxDecoration(
                color: active ? AppColors.primarySoft : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedScale(
                    scale: active ? 1.08 : 1,
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutBack,
                    child: Icon(
                      active ? tab.activeIcon : tab.icon,
                      size: 22,
                      color: color,
                      fill: active ? 1 : 0,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    tab.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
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
