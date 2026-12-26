import 'package:material_ui/material_ui.dart';
import '../icons.dart';

import '../app_state.dart';
import '../auth.dart';
import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_toggle.dart';
import '../widgets/motion.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _signOut() async {
    final ok = await showScaleFadeDialog<bool>(
      context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(t('Sign out of this account?')),
          content: Text(
            t('Your records stay safe in your account.'),
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t('Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t('Sign out')),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      await AuthService.instance.signOut();
    }
  }

  Future<void> _editClinic() async {
    final store = ClinicStore.instance;
    final nameCtrl = TextEditingController(text: store.clinicName);
    final placeCtrl = TextEditingController(text: store.clinicPlace);
    final doctorCtrl = TextEditingController(text: store.doctorName);
    final saved = await showScaleFadeDialog<bool>(
      context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(t('Clinic profile')),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: t('Clinic name'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: placeCtrl,
                  decoration: InputDecoration(labelText: t('Location')),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: doctorCtrl,
                  decoration: InputDecoration(
                    labelText: t('Clinician name'),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t('Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t('Save')),
            ),
          ],
        );
      },
    );
    if (saved == true) {
      await store.updateClinic(
        clinicName: nameCtrl.text,
        clinicPlace: placeCtrl.text,
        doctorName: doctorCtrl.text,
      );
      if (!mounted) return;
      showAppToast(context, t('Clinic profile saved'));
    }
  }

  void _openTerms() {
    showScaleFadeDialog<void>(
      context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(t('Terms of service')),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/optsam_logo.png',
                  height: 26,
                  semanticLabel: 'Optsam Fundus',
                ),
                const SizedBox(height: 12),
                Text(
                  t(
                    'Optsam Fundus is a screening aid for eye clinics. It is not a substitute for a clinician\'s examination or diagnosis.\n\nResults shown while the AI model is not connected are demo grades only.\n\nYou are responsible for patient consent and for the accuracy of entered clinic details.\n\nEach clinic must be approved by Optsam before use. Clinic records are stored in a private space for that clinic. Images stay on this phone.\n\nBy using the app you agree to these terms.',
                  ),
                  style: const TextStyle(fontSize: 13.5, height: 1.5),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(t('Close')),
            ),
          ],
        );
      },
    );
  }

  void _openPrivacy() {
    showScaleFadeDialog<void>(
      context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(t('Privacy')),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/optsam_logo.png',
                  height: 26,
                  semanticLabel: 'Optsam Fundus',
                ),
                const SizedBox(height: 12),
                Text(
                  t(
                    'Patient records and clinic details are saved to your clinic\'s private space in Firebase Firestore. Only your approved clinic can read them. Captured images stay on this phone.\n\nWhen the AI model is connected later, images will be sent only for grading and will not be kept on the server.\n\nYou can remove saved records by clearing the app storage in Android settings.',
                  ),
                  style: const TextStyle(fontSize: 13.5, height: 1.5),
                ),
              ],
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(t('Close')),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return ListenableBuilder(
      listenable: ClinicStore.instance,
      builder: (context, _) {
        final store = ClinicStore.instance;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Entrance(
                offsetY: 10,
                scale: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow(t('Preferences')),
                    const SizedBox(height: 6),
                    Text(
                      t('Settings'),
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t(
                        'Clinic profile, language and how the model is configured.',
                      ),
                      style: AppText.screenSub,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              if (AuthService.instance.ready) ...[
                Entrance(
                  delay: const Duration(milliseconds: 40),
                  child: AppCard(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CardHead(
                          icon: AppIcons.user,
                          title: t('Account'),
                          subtitle: t('Signed in as'),
                        ),
                        const SizedBox(height: 8),
                        _SettingRow(
                          icon: AppIcons.mail,
                          title: AuthService.instance.email,
                          subtitle: t(
                            'Records sync to Firebase Firestore',
                          ),
                          trailing: const Icon(
                            AppIcons.cloudDone,
                            size: 20,
                            color: AppColors.success,
                          ),
                        ),
                        _SettingRow(
                          icon: AppIcons.logout,
                          title: t('Sign out'),
                          subtitle: t('Use another account on this phone'),
                          showDivider: false,
                          trailing: AppButton(
                            label: t('Sign out'),
                            kind: AppButtonKind.soft,
                            onPressed: _signOut,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              Entrance(
                delay: const Duration(milliseconds: 70),
                child: AppCard(
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CardHead(
                        icon: AppIcons.hospital,
                        title: t('Clinic & app'),
                        subtitle: t('Synced to your account'),
                      ),
                      const SizedBox(height: 8),
                      if (AuthService.instance.ready)
                        _SettingRow(
                          icon: AppIcons.shieldCheck,
                          title: t('Clinic access'),
                          subtitle: t(
                            'Approved by Optsam - private to this clinic',
                          ),
                          trailing: const Icon(
                            AppIcons.checkCircle,
                            size: 20,
                            color: AppColors.success,
                          ),
                        ),
                      _SettingRow(
                        icon: AppIcons.hospital,
                        title: store.clinicName,
                        subtitle: '${store.clinicPlace} · ${store.doctorName}',
                        trailing: AppButton(
                          label: t('Edit'),
                          kind: AppButtonKind.soft,
                          onPressed: _editClinic,
                        ),
                      ),
                      _SettingRow(
                        icon: AppIcons.eye,
                        title: t('Language'),
                        subtitle: t(
                          'English or Kiswahili · saved on this phone',
                        ),
                        trailing: const LanguageToggle(),
                      ),
                      _SettingRow(
                        icon: AppIcons.sparkle,
                        title: t('Model'),
                        subtitle: t(
                          'AI grading model not connected · results are demo grades',
                        ),
                        trailing: GradeChip(
                          DrGrade.none,
                          label: t('Demo'),
                        ),
                      ),
                      _SettingRow(
                        icon: AppIcons.shieldCheck,
                        title: t('Privacy'),
                        subtitle: t('Records sync to your account; images stay on this phone'),
                        trailing: AppButton(
                          label: t('Open'),
                          kind: AppButtonKind.soft,
                          onPressed: _openPrivacy,
                        ),
                      ),
                      _SettingRow(
                        icon: AppIcons.info,
                        title: t('Terms of service'),
                        subtitle: t('Screening aid only; not a medical diagnosis'),
                        trailing: AppButton(
                          label: t('Open'),
                          kind: AppButtonKind.soft,
                          onPressed: _openTerms,
                        ),
                      ),
                      _SettingRow(
                        icon: AppIcons.clock,
                        title: t('Offline mode'),
                        subtitle: t(
                          'Keep screening when the network drops; sync later',
                        ),
                        showDivider: false,
                        trailing: _SegSmall(
                          options: [t('On'), t('Off')],
                          selected: store.offline ? 0 : 1,
                          onChanged: (i) {
                            store.setOffline(i == 0);
                            showAppToast(
                              context,
                              i == 0
                                  ? t('Offline mode is on')
                                  : t('Offline mode is off'),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // About card.
              Entrance(
                delay: const Duration(milliseconds: 130),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Image.asset(
                          'assets/images/optsam_logo.png',
                          height: 34,
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Optsam Fundus',
                        style: TextStyle(
                          fontFamily: AppTheme.display,
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        t(
                          'Retinal screening for eye clinics: capture a fundus image, grade diabetic retinopathy, and refer the people who need care - including where connectivity is thin.',
                        ),
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: Color(0xFFB9C4DE),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: const Color(0x4D8FB4FF),
                          ),
                        ),
                        child: const Text(
                          'v0.4.0',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF8FB4FF),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Founder: J.M. SAMWELI',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFDCE6FF),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Co-Founder: J.M. EMANUELI',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFDCE6FF),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2),
                            child: Icon(
                              AppIcons.shieldCheck,
                              size: 16,
                              color: Color(0xFF6B7A99),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t(
                                "Screening aid only. Not a substitute for a clinician's examination or diagnosis.",
                              ),
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.5,
                                color: Color(0xFF8E9CB8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;
  final bool showDivider;

  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(bottom: BorderSide(color: AppColors.border))
            : null,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 19, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.4,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          trailing,
        ],
      ),
    );
  }
}

class _SegSmall extends StatelessWidget {
  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  const _SegSmall({
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++)
            PressScale(
              scale: 0.94,
              child: Material(
                color: i == selected ? AppColors.primary : AppColors.surface,
                child: InkWell(
                  onTap: () => onChanged(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    child: Text(
                      options[i],
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: i == selected ? Colors.white : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
