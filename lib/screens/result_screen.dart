import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ResultScreen extends StatefulWidget {
  final Patient patient;
  final EyeSide eye;
  final int? quality;

  const ResultScreen({
    super.key,
    required this.patient,
    this.eye = EyeSide.od,
    this.quality,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _busy = false;

  Future<void> _saveAndFinish() async {
    if (_busy) return;
    setState(() => _busy = true);
    await ClinicStore.instance.savePatient(widget.patient);
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pop();
    showAppToast(context, 'Screening saved to the clinic record');
  }

  Future<void> _refer() async {
    final current =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    if (current.referred) {
      showAppToast(context, 'Referral already marked as sent');
      return;
    }
    setState(() => _busy = true);
    await ClinicStore.instance.markReferred(widget.patient.id);
    if (!mounted) return;
    setState(() => _busy = false);
    showAppToast(context, 'Referral marked as sent to the retina clinic');
  }

  String _reportText(Patient patient) {
    final detail = DemoData.detailFor(patient.grade);
    return 'Optsam Fundus screening report\n'
        'Patient: ${patient.name} (${patient.id})\n'
        'Age / sex: ${patient.age} / ${patient.sex}\n'
        'Eye: ${widget.eye.label}\n'
        'Date: ${patient.dateLabel} ${patient.timeLabel}\n'
        'Grade: ${patient.grade.label}\n'
        'Confidence: ${detail.confidence}%\n'
        'Findings:\n'
        '${detail.findings.map((f) => '- ${f.name}: ${f.state}').join('\n')}\n'
        'Referral: ${detail.referralTitle}\n'
        '${detail.referralBody}\n\n'
        'Demo grading output. The AI model is not connected. Not a diagnosis.';
  }

  Future<void> _share() async {
    final patient =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: 'Optsam Fundus report - ${patient.name}',
          text: _reportText(patient),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, 'Could not open the share sheet');
    }
  }

  Future<void> _copy() async {
    final patient =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    await Clipboard.setData(ClipboardData(text: _reportText(patient)));
    if (!mounted) return;
    showAppToast(context, 'Report copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final patient =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    final eye = widget.eye;
    final detail = DemoData.detailFor(patient.grade);
    final activeIndex = patient.grade.index;
    final eyeLabel = eye.label;
    final sexShort = patient.sex == 'Female' ? 'Female' : patient.sex;
    final historyText = patient.diabetesYears != null
        ? 'Diabetes · ${patient.diabetesYears} yrs'
        : patient.diabetesHistory;

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: AppBar(
        backgroundColor: AppColors.page,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 68,
        leadingWidth: 52,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          ),
        ),
        titleSpacing: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Screening result',
              style: TextStyle(
                fontFamily: AppTheme.display,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: 1),
            Text(
              'AI-assisted grading · review before referral',
              style: TextStyle(fontSize: 12.5, color: AppColors.muted),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('Step 3 of 3 · Review'),
            const SizedBox(height: 6),
            Text(
              'Screening result',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'AI-assisted grading. Review the findings before you decide on referral.',
              style: AppText.screenSub,
            ),
            const SizedBox(height: 12),
            GradeChip(patient.grade, label: 'Completed ${patient.timeLabel}'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.amberSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFF3DDB4)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppColors.amber,
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Demo grading output. The AI model is not connected yet, so this grade is sample data and not a real clinical result.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: Color(0xFF6B4E12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Patient strip.
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PersonAvatar(
                        initials: patient.initials,
                        style: patient.avatarStyle,
                        size: 46,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              patient.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${patient.age} · $sexShort · ${patient.id}',
                              style: AppText.personMeta,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      InfoPill(eyeLabel.toUpperCase()),
                      InfoPill(historyText),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Grade card.
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DIABETIC RETINOPATHY GRADE',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.9,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${detail.titleWord} ',
                                      style: const TextStyle(
                                        fontFamily: AppTheme.display,
                                        fontSize: 34,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -1.0,
                                        color: AppColors.navy,
                                        height: 1.1,
                                      ),
                                    ),
                                    TextSpan(
                                      text: detail.titleLevel,
                                      style: TextStyle(
                                        fontFamily: AppTheme.display,
                                        fontSize: 34,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -1.0,
                                        color: patient.grade.fg,
                                        height: 1.1,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              detail.description,
                              style: const TextStyle(
                                fontSize: 13.5,
                                height: 1.5,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      _ConfidenceDonut(
                        percent: detail.confidence,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Severity scale.
                  Row(
                    children: [
                      for (var i = 0; i < 5; i++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(right: i < 4 ? 5 : 0),
                            child: Container(
                              height: 8,
                              decoration: BoxDecoration(
                                color: const [
                                  Color(0xFFC9E9D8),
                                  Color(0xFFBFD7FF),
                                  Color(0xFFF6D9A8),
                                  Color(0xFFF5C2C2),
                                  Color(0xFFE8A6A6),
                                ][i],
                                borderRadius: BorderRadius.circular(999),
                                border: i == activeIndex
                                    ? Border.all(
                                        color: AppColors.amber,
                                        width: 2,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < 5; i++)
                        Expanded(
                          child: Text(
                            const [
                              'No DR',
                              'Mild',
                              'Moderate',
                              'Severe',
                              'PDR',
                            ][i],
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: i == activeIndex
                                  ? AppColors.amber
                                  : AppColors.hint,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                  const SizedBox(height: 16),

                  // Findings.
                  SectionHeader(
                    'Findings',
                    trailing: Text(
                      eyeLabel.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                  for (var i = 0; i < detail.findings.length; i++) ...[
                    _FindingRow(item: detail.findings[i]),
                    if (i < detail.findings.length - 1)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.border,
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Referral card.
            AppCard(
              color: detail.referralBg,
              borderColor: detail.referralBorder,
              padding: const EdgeInsets.all(18),
              shadow: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 17,
                        color: detail.referralFg,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          detail.referralEyebrow.toUpperCase(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: detail.referralFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    detail.referralTitle,
                    style: const TextStyle(
                      fontFamily: AppTheme.display,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF3B2A12),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    detail.referralBody,
                    style: const TextStyle(
                      fontSize: 12.5,
                      height: 1.55,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final step in detail.referralSteps)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 7, right: 8),
                            child: SizedBox(
                              width: 4,
                              height: 4,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: AppColors.muted,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              step,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.5,
                                color: Color(0xFF5B4A2F),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Actions + meta.
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AppButton(
                    label: 'Save & finish',
                    icon: Icons.check_rounded,
                    expand: true,
                    loading: _busy,
                    onPressed: _busy ? null : _saveAndFinish,
                  ),
                  const SizedBox(height: 9),
                  AppButton(
                    label: patient.referred ? 'Referral sent' : 'Refer patient',
                    icon: patient.referred
                        ? Icons.check_circle_outline_rounded
                        : Icons.send_outlined,
                    kind: AppButtonKind.ghost,
                    expand: true,
                    onPressed: _busy ? null : _refer,
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Copy',
                          icon: Icons.copy_rounded,
                          kind: AppButtonKind.soft,
                          expand: true,
                          onPressed: _busy ? null : _copy,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: AppButton(
                          label: 'Share',
                          icon: Icons.ios_share_rounded,
                          kind: AppButtonKind.soft,
                          expand: true,
                          onPressed: _busy ? null : _share,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                  const SizedBox(height: 14),
                  const _MetaRow('Model', 'Not connected · demo grading'),
                  _MetaRow('Image quality', '${widget.quality ?? 92}%'),
                  _MetaRow('Screened by', ClinicStore.instance.doctorName),
                  _MetaRow(
                    'Referral',
                    patient.referred
                        ? 'Sent to retina clinic'
                        : patient.grade.needsReferral
                        ? 'Pending'
                        : 'Not needed',
                  ),
                ],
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
                    color: AppColors.hint,
                  ),
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Optsam Fundus is a screening aid, not a diagnosis. A qualified clinician makes the final decision.',
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfidenceDonut extends StatelessWidget {
  final int percent;
  final Color color;

  const _ConfidenceDonut({required this.percent, required this.color});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Model confidence $percent percent',
      child: SizedBox(
        width: 92,
        height: 92,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: CircularProgressIndicator(
                value: percent / 100,
                strokeWidth: 8,
                strokeCap: StrokeCap.round,
                backgroundColor: AppColors.page,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$percent%',
                  style: const TextStyle(
                    fontFamily: AppTheme.display,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    color: AppColors.navy,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 1),
                const Text(
                  'CONFIDENCE',
                  style: TextStyle(
                    fontSize: 7.5,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.4,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FindingRow extends StatelessWidget {
  final FindingItem item;

  const _FindingRow({required this.item});

  @override
  Widget build(BuildContext context) {
    final bg = item.flagged ? AppColors.amberSoft : AppColors.successSoft;
    final fg = item.flagged ? AppColors.amber : AppColors.success;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(Icons.check_rounded, size: 15, color: fg),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item.name,
              style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            item.state.toUpperCase(),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final String label;
  final String value;

  const _MetaRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
