import 'package:material_ui/material_ui.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/retina_art.dart';

class HomeScreen extends StatelessWidget {
  final ValueChanged<int> onNavigate;
  final ValueChanged<Patient> onOpenResult;

  const HomeScreen({
    super.key,
    required this.onNavigate,
    required this.onOpenResult,
  });

  @override
  Widget build(BuildContext context) {
    final store = ClinicStore.instance;
    final patients = store.patients;
    final recent = patients.take(4).toList();
    Patient? urgent;
    for (final p in patients) {
      if (p.grade == DrGrade.severe || p.grade == DrGrade.pdr) {
        urgent = p;
        break;
      }
    }
    urgent ??= store.pendingReferralList.isEmpty
        ? null
        : store.pendingReferralList.first;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting (the app bar carries the logo on this tab).
          Text(
            '$greeting, ${store.doctorShort}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 2),
          Text(
            '${store.todayLongLabel} · ${store.clinicName}',
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
          const SizedBox(height: 18),

          const Eyebrow(
            'Today at a glance',
            icon: Icons.verified_user_outlined,
          ),
          const SizedBox(height: 6),
          Text(
            'Screening overview',
            style: Theme.of(context).textTheme.headlineLarge,
          ),
          const SizedBox(height: 6),
          const Text(
            'Capture, grade and refer retinal images. Every result stays attached to the patient record.',
            style: AppText.screenSub,
          ),
          const SizedBox(height: 14),
          AppButton(
            label: 'New screening',
            icon: Icons.add_rounded,
            expand: true,
            onPressed: () => onNavigate(1),
          ),
          const SizedBox(height: 20),

          _StatCard(
            label: 'Screenings today',
            value: '${store.screeningsOnDate(store.todayLabel)}',
            icon: Icons.center_focus_weak_outlined,
            note: 'Saved on this device',
          ),
          const SizedBox(height: 12),
          _StatCard(
            label: 'Referrals pending',
            value: '${store.pendingReferrals}',
            icon: Icons.warning_amber_rounded,
            note: store.pendingReferrals == 0
                ? 'All referrals are sent'
                : 'Open the bell to review them',
          ),
          const SizedBox(height: 12),
          _StatCard(
            label: 'Patients on record',
            value: '${patients.length}',
            icon: Icons.people_outline_rounded,
            note: 'Stored on this phone',
          ),
          const SizedBox(height: 20),

          _CtaCard(onStart: () => onNavigate(1)),

          const SizedBox(height: 24),

          SectionHeader(
            'Recent screenings',
            trailing: LinkButton('View all', onPressed: () => onNavigate(2)),
          ),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < recent.length; i++) ...[
                  _RecentRow(
                    patient: recent[i],
                    onTap: () => onOpenResult(recent[i]),
                  ),
                  if (i < recent.length - 1)
                    const Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),

          _WeekCard(counts: store.weeklyCounts()),
          const SizedBox(height: 16),

          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionHeader('Needs attention'),
                if (urgent == null)
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.successSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFC9E9D8)),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline_rounded,
                          size: 19,
                          color: AppColors.success,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'No urgent cases. All high-grade patients are referred.',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF1B5E3D),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.dangerSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFF6CFCF)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            size: 19,
                            color: AppColors.danger,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                urgent.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xFF8A1F1F),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${urgent.grade.label} · ${urgent.eye.label} · ${urgent.referred ? 'referral sent' : 'needs referral'}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: Color(0xFFA64B4B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              LinkButton(
                                'Open result',
                                color: const Color(0xFFA61B1B),
                                trailingIcon: null,
                                onPressed: () => onOpenResult(urgent!),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          const _TipCard(),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final String note;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.note,
  });

  @override
  Widget build(BuildContext context) {
    final noteWidget = Text(
      note,
      style: const TextStyle(fontSize: 12, color: AppColors.muted),
    );

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontFamily: AppTheme.display,
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
              height: 1.05,
              letterSpacing: -0.9,
            ),
          ),
          const SizedBox(height: 6),
          noteWidget,
        ],
      ),
    );
  }
}

class _CtaCard extends StatelessWidget {
  final VoidCallback onStart;

  const _CtaCard({required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, Color(0xFF3D82FF), Color(0xFF6AA4FF)],
          stops: [0.0, 0.62, 1.0],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x400B1229),
            blurRadius: 34,
            offset: Offset(0, 16),
            spreadRadius: -18,
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -18,
            top: -10,
            child: Opacity(opacity: 0.55, child: TargetArt(size: 150)),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Start a screening in under two minutes',
                  style: TextStyle(
                    fontFamily: AppTheme.display,
                    fontWeight: FontWeight.w700,
                    fontSize: 21,
                    height: 1.2,
                    letterSpacing: -0.4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Capture with the camera or upload a fundus photo, then review the findings and decide on referral.',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.5,
                    color: Color(0xF2FFFFFF),
                  ),
                ),
                const SizedBox(height: 16),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                  child: InkWell(
                    onTap: onStart,
                    borderRadius: BorderRadius.circular(13),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.center_focus_weak_rounded,
                            size: 18,
                            color: AppColors.primaryDeep,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Open the camera',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ],
                      ),
                    ),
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

class _RecentRow extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const _RecentRow({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final eyeShort = patient.eye == EyeSide.od
        ? 'Right eye (OD)'
        : 'Left eye (OS)';
    final sexShort = patient.sex == 'Female' ? 'F' : 'M';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              PersonAvatar(
                initials: patient.initials,
                style: patient.avatarStyle,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.personName,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${patient.age} · $sexShort · $eyeShort',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.personMeta,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  GradeChip(patient.grade),
                  const SizedBox(height: 5),
                  Text(
                    patient.timeLabel,
                    style: const TextStyle(fontSize: 12, color: AppColors.hint),
                  ),
                ],
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.hint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeekCard extends StatelessWidget {
  final List<int> counts;

  const _WeekCard({required this.counts});

  double _barFactor(int index) {
    final maxCount = counts.fold<int>(0, (a, b) => a > b ? a : b);
    if (maxCount == 0) return 0.06;
    final v = counts[index];
    if (v == 0) return 0.06;
    return (v / maxCount).clamp(0.12, 1.0);
  }

  String _dayLabel(int index) {
    final day = DateTime.now().subtract(Duration(days: 6 - index));
    const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    return labels[day.weekday - 1];
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Screenings this week',
            style: TextStyle(
              fontFamily: AppTheme.display,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 112,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: _barFactor(i),
                              child: Container(
                                width: 24,
                                decoration: BoxDecoration(
                                  color: i == 0
                                      ? AppColors.primary
                                      : AppColors.primary100,
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(6),
                                    bottom: Radius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _dayLabel(i),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.hint,
                          ),
                        ),
                      ],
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

class _TipCard extends StatelessWidget {
  const _TipCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Eyebrow(
            'Capture tip',
            icon: Icons.auto_awesome_outlined,
            color: Color(0xFF8FB4FF),
          ),
          const SizedBox(height: 10),
          const Text(
            'Dilate before you shoot',
            style: TextStyle(
              fontFamily: AppTheme.display,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Dilated pupils give the camera a wider view of the retina and cut down on grading uncertainty - especially with cataracts or small pupils.',
            style: TextStyle(
              fontSize: 13,
              height: 1.55,
              color: Color(0xFFB9C4DE),
            ),
          ),
        ],
      ),
    );
  }
}
