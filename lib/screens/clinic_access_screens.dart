import 'package:material_ui/material_ui.dart';
import '../icons.dart';

import '../app_state.dart';
import '../auth.dart';
import '../clinic_access.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_toggle.dart';
import '../widgets/motion.dart';

/// Shared branded backdrop for clinic access screens.
class _AccessScaffold extends StatelessWidget {
  final Widget child;

  const _AccessScaffold({required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE9F1FF), AppColors.page, Color(0xFFFFFFFF)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 28),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          'assets/images/optsam_logo.png',
          height: 30,
          semanticLabel: 'Optsam Fundus',
        ),
        const Spacer(),
        const LanguageToggle(showToast: false),
      ],
    );
  }
}

/// Shown while the app checks the clinic membership.
class ClinicLoadingScreen extends StatelessWidget {
  const ClinicLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return _AccessScaffold(
      child: Column(
        children: [
          const _BrandHeader(),
          const SizedBox(height: 120),
          Image.asset('assets/images/optsam_logo.png', height: 56),
          const SizedBox(height: 18),
          const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4),
          ),
        ],
      ),
    );
  }
}

/// Shown when the clinic membership cannot be loaded (for example offline).
class ClinicErrorScreen extends StatelessWidget {
  const ClinicErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _AccessScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _BrandHeader(),
            const SizedBox(height: 60),
            Center(
              child: Image.asset('assets/images/optsam_logo.png', height: 52),
            ),
            const SizedBox(height: 22),
            Text(
              t('Could not load clinic access'),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              t('Check your internet connection and try again.'),
              style: AppText.screenSub,
            ),
            const SizedBox(height: 20),
            AppButton(
              label: t('Sign out'),
              icon: AppIcons.logout,
              expand: true,
              onPressed: () => AuthService.instance.signOut(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Signed-in user without a clinic yet: sends an access request to Optsam.
class ClinicRequestScreen extends StatefulWidget {
  const ClinicRequestScreen({super.key});

  @override
  State<ClinicRequestScreen> createState() => _ClinicRequestScreenState();
}

class _ClinicRequestScreenState extends State<ClinicRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _placeCtrl = TextEditingController();
  final _doctorCtrl = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _placeCtrl.dispose();
    _doctorCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final uid = AuthService.instance.currentUser?.uid;
      if (uid == null) {
        setState(() => _error = t('Sign-in failed. Try again.'));
        return;
      }
      await ClinicAccess.instance.requestAccess(
        uid: uid,
        email: AuthService.instance.email,
        clinicName: _nameCtrl.text,
        clinicPlace: _placeCtrl.text,
        doctorName: _doctorCtrl.text,
      );
      // The access gate listens to the user document and opens the pending
      // screen as soon as the request is saved.
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error = t(
          'Could not send the request. Check your internet connection.',
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return _AccessScaffold(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _BrandHeader(),
            const SizedBox(height: 26),
            Entrance(
              offsetY: 12,
              scale: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(t('Clinic access'), icon: AppIcons.shieldCheck),
                  const SizedBox(height: 10),
                  Text(
                    t('Request clinic access'),
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(
                      'Optsam approves every clinic before it can use the app. Each clinic gets its own private records.',
                    ),
                    style: AppText.screenSub,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Entrance(
              delay: const Duration(milliseconds: 90),
              child: AppCard(
                padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/optsam_logo.png',
                          height: 26,
                          semanticLabel: 'Optsam Fundus',
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            t('Non-profit eye screening programme'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      t('Clinic name'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: t('For example: Mwanza Eye Clinic'),
                      ),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? t('Enter the clinic name')
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      t('Location'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _placeCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: t('Town or region'),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? t('Enter the clinic location')
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      t('Clinician name'),
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _doctorCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        hintText: t('For example: Dr. Amina H. Salum'),
                      ),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? t('Enter the clinician name')
                          : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.dangerSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _error!,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    AppButton(
                      label: t('Send request'),
                      icon: AppIcons.paperPlaneTilt,
                      expand: true,
                      loading: _busy,
                      onPressed: _busy ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: _busy ? null : () => AuthService.instance.signOut(),
                icon: const Icon(AppIcons.logout, size: 18),
                label: Text(t('Sign out')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clinic request sent: shown until Optsam approves the clinic.
class PendingApprovalScreen extends StatelessWidget {
  final String clinicName;
  final String clinicId;

  const PendingApprovalScreen({
    super.key,
    required this.clinicName,
    required this.clinicId,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _AccessScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _BrandHeader(),
            const SizedBox(height: 26),
            Entrance(
              offsetY: 12,
              scale: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(t('Clinic access'), icon: AppIcons.clock),
                  const SizedBox(height: 10),
                  Text(
                    t('Waiting for Optsam approval'),
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(
                      'Your request was sent to Optsam. This screen opens the app automatically after approval.',
                    ),
                    style: AppText.screenSub,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/optsam_logo.png',
                        height: 28,
                        semanticLabel: 'Optsam Fundus',
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amberSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          t('Pending'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    clinicName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t('Private records for this clinic only'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 14),
                  Text(
                    t(
                      'Only Optsam can approve a clinic. When it is approved, your clinic records and profile open here.',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: () => AuthService.instance.signOut(),
                icon: const Icon(AppIcons.logout, size: 18),
                label: Text(t('Sign out')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clinic request rejected by Optsam: the clinic cannot use the app.
class ClinicRejectedScreen extends StatelessWidget {
  final String clinicName;

  const ClinicRejectedScreen({super.key, required this.clinicName});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _AccessScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _BrandHeader(),
            const SizedBox(height: 26),
            Entrance(
              offsetY: 12,
              scale: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(
                    t('Clinic access'),
                    icon: AppIcons.warning,
                    color: AppColors.danger,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t('Clinic request rejected'),
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t(
                      'Optsam did not approve this clinic. Contact Optsam if you think this is a mistake.',
                    ),
                    style: AppText.screenSub,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Image.asset(
                        'assets/images/optsam_logo.png',
                        height: 28,
                        semanticLabel: 'Optsam Fundus',
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.dangerSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          t('Rejected'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    clinicName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t('Private records for this clinic only'),
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1, color: AppColors.border),
                  const SizedBox(height: 14),
                  Text(
                    t(
                      'Your clinic cannot use the app until Optsam approves it.',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: () => AuthService.instance.signOut(),
                icon: const Icon(AppIcons.logout, size: 18),
                label: Text(t('Sign out')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
