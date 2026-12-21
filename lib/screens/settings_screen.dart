import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_toggle.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  Future<void> _editClinic() async {
    final store = ClinicStore.instance;
    final nameCtrl = TextEditingController(text: store.clinicName);
    final placeCtrl = TextEditingController(text: store.clinicPlace);
    final doctorCtrl = TextEditingController(text: store.doctorName);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Clinic profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Clinic name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: placeCtrl,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: doctorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Clinician name',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Save'),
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
      showAppToast(context, 'Clinic profile saved');
    }
  }

  void _openPrivacy() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Privacy'),
          content: const SingleChildScrollView(
            child: Text(
              'Patient records, captured images and clinic details stay on this phone. '
              'They are not sent to any server while the app works offline.\n\n'
              'When the AI model is connected later, images will be sent only for grading '
              'and will not be kept on the server.\n\n'
              'You can remove all saved records by clearing the app storage in Android settings.',
              style: TextStyle(fontSize: 13.5, height: 1.5),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ClinicStore.instance,
      builder: (context, _) {
        final store = ClinicStore.instance;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Eyebrow('Preferences'),
              const SizedBox(height: 6),
              Text(
                'Settings',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 6),
              const Text(
                'Clinic profile, language and how the model is configured.',
                style: AppText.screenSub,
              ),
              const SizedBox(height: 18),

              AppCard(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CardHead(
                      icon: Icons.local_hospital_outlined,
                      title: 'Clinic & app',
                      subtitle: 'Applies to this device',
                    ),
                    const SizedBox(height: 8),
                    _SettingRow(
                      icon: Icons.local_hospital_outlined,
                      title: store.clinicName,
                      subtitle: '${store.clinicPlace} · ${store.doctorName}',
                      trailing: AppButton(
                        label: 'Edit',
                        kind: AppButtonKind.soft,
                        onPressed: _editClinic,
                      ),
                    ),
                    const _SettingRow(
                      icon: Icons.visibility_outlined,
                      title: 'Language',
                      subtitle: 'English or Kiswahili · saved on this phone',
                      trailing: LanguageToggle(),
                    ),
                    const _SettingRow(
                      icon: Icons.auto_awesome_outlined,
                      title: 'Model',
                      subtitle: 'AI grading model not connected · results are demo grades',
                      trailing: GradeChip(DrGrade.none, label: 'Demo'),
                    ),
                    _SettingRow(
                      icon: Icons.verified_user_outlined,
                      title: 'Privacy',
                      subtitle: 'Records and images stay on this device',
                      trailing: AppButton(
                        label: 'Open',
                        kind: AppButtonKind.soft,
                        onPressed: _openPrivacy,
                      ),
                    ),
                    _SettingRow(
                      icon: Icons.schedule_rounded,
                      title: 'Offline mode',
                      subtitle:
                          'Keep screening when the network drops; sync later',
                      showDivider: false,
                      trailing: _SegSmall(
                        options: const ['On', 'Off'],
                        selected: store.offline ? 0 : 1,
                        onChanged: (i) {
                          store.setOffline(i == 0);
                          showAppToast(
                            context,
                            i == 0
                                ? 'Offline mode is on'
                                : 'Offline mode is off',
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // About card.
              Container(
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
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Retinal screening for eye clinics: capture a fundus image, grade diabetic retinopathy, and refer the people who need care - including where connectivity is thin.',
                      style: TextStyle(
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
                        border: Border.all(color: const Color(0x4D8FB4FF)),
                      ),
                      child: const Text(
                        'v0.2.0',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF8FB4FF),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.verified_user_outlined,
                            size: 16,
                            color: Color(0xFF6B7A99),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Screening aid only. Not a substitute for a clinician's examination or diagnosis.",
                            style: TextStyle(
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
                  child: Padding(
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
