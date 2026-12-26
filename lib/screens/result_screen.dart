import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../icons.dart';
import 'package:share_plus/share_plus.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../models.dart';
import '../report_pdf.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

class ResultScreen extends StatefulWidget {
  final Patient patient;
  final EyeSide eye;
  final int? quality;
  final GradeDetail? detail;

  const ResultScreen({
    super.key,
    required this.patient,
    this.eye = EyeSide.od,
    this.quality,
    this.detail,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  bool _busy = false;
  bool _pdfBusy = false;

  Future<void> _saveAndFinish() async {
    if (_busy) return;
    setState(() => _busy = true);
    await ClinicStore.instance.savePatient(widget.patient);
    if (!mounted) return;
    setState(() => _busy = false);
    Navigator.of(context).pop();
    showAppToast(context, t('Screening saved to the clinic record'));
  }

  Future<void> _refer() async {
    final current =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    if (current.referred) {
      showAppToast(context, t('Referral already marked as sent'));
      return;
    }
    setState(() => _busy = true);
    await ClinicStore.instance.markReferred(widget.patient.id);
    if (!mounted) return;
    setState(() => _busy = false);
    showAppToast(context, t('Referral marked as sent to the retina clinic'));
  }

  String _reportText(Patient patient) {
    final detail = widget.detail ?? DemoData.detailFor(patient.grade);
    return '${t('Optsam Fundus report')}\n'
        '${t('Patient')}: ${patient.name} (${patient.id})\n'
        '${t('Age')} / ${t('Sex')}: ${patient.age} / ${t(patient.sex)}\n'
        '${t('Eye')}: ${widget.eye.label}\n'
        '${t('Date')}: ${patient.dateLabel} ${patient.timeLabel}\n'
        '${t('Grade')}: ${patient.grade.label}\n'
        '${t('Confidence')}: ${detail.confidence}%\n'
        '${t('Findings')}:\n'
        '${detail.findings.map((f) => '- ${t(f.name)}: ${t(f.state)}').join('\n')}\n'
        '${t('Referral')}: ${t(detail.referralTitle)}\n'
        '${t(detail.referralBody)}\n\n'
        '${t('Demo grading output. The AI model is not connected yet, so this grade is sample data and not a real clinical result.')}';
  }

  Future<void> _share() async {
    final patient =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    try {
      await SharePlus.instance.share(
        ShareParams(
          subject: '${t('Optsam Fundus report')} - ${patient.name}',
          text: _reportText(patient),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, t('Could not open the share sheet'));
    }
  }

  Future<void> _sharePdf() async {
    if (_pdfBusy || _busy) return;
    final patient =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    setState(() => _pdfBusy = true);
    try {
      final file = await buildPatientReceiptPdf(
        patient: patient,
        eye: widget.eye,
        quality: widget.quality,
        detail: widget.detail,
      );
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: '${t('Screening receipt')} - ${patient.name}',
          text: '${t('Optsam Fundus report')} - ${patient.name}',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, t('Could not create the PDF receipt'));
    } finally {
      if (mounted) setState(() => _pdfBusy = false);
    }
  }

  Future<void> _copy() async {
    final patient =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    await Clipboard.setData(ClipboardData(text: _reportText(patient)));
    if (!mounted) return;
    showAppToast(context, t('Report copied to clipboard'));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    final patient =
        ClinicStore.instance.byId(widget.patient.id) ?? widget.patient;
    final eye = widget.eye;
    final detail = widget.detail ?? DemoData.detailFor(patient.grade);
    final activeIndex = patient.grade.index;
    final eyeLabel = eye.label;
    final historyText = patient.diabetesYears != null
        ? '${t('Diabetes')} · ${patient.diabetesYears} ${t('yrs')}'
        : t(patient.diabetesHistory);
    final hasPhoto =
        patient.imagePath != null && File(patient.imagePath!).existsSync();

    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: AppBar(
        backgroundColor: AppColors.page,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 76,
        leadingWidth: 52,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
            tooltip: t('Back'),
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(
              AppIcons.arrowLeft,
              color: AppColors.ink,
            ),
          ),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              t('Screening result'),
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
              t('AI-assisted grading · review before referral'),
              style: const TextStyle(fontSize: 12.5, color: AppColors.muted),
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
            Entrance(
              offsetY: 12,
              scale: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(t('Step 3 of 3 · Review')),
                  const SizedBox(height: 6),
                  Text(
                    t('Screening result'),
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t(
                      'AI-assisted grading. Review the findings before you decide on referral.',
                    ),
                    style: AppText.screenSub,
                  ),
                  const SizedBox(height: 12),
                  GradeChip(
                    patient.grade,
                    label: '${t('Completed')} ${patient.timeLabel}',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.detail != null
                          ? AppColors.successSoft
                          : AppColors.amberSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: widget.detail != null
                            ? const Color(0xFFB7DFC9)
                            : const Color(0xFFF3DDB4),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            widget.detail != null
                                ? AppIcons.checkCircle
                                : AppIcons.info,
                            size: 18,
                            color: widget.detail != null
                                ? AppColors.success
                                : AppColors.amber,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            t(
                              widget.detail != null
                                  ? 'Graded by the Vercel AI backend. Review findings before referral.'
                                  : 'Demo grading output. The AI model is not connected yet, so this grade is sample data and not a real clinical result.',
                            ),
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.45,
                              color: widget.detail != null
                                  ? const Color(0xFF1E4D35)
                                  : const Color(0xFF6B4E12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Fundus image preview.
            Entrance(
              delay: const Duration(milliseconds: 70),
              child: _FundusPreview(
                imagePath: hasPhoto ? patient.imagePath : null,
                eyeLabel: eyeLabel,
              ),
            ),
            const SizedBox(height: 16),

            // Patient strip.
            Entrance(
              delay: const Duration(milliseconds: 110),
              child: AppCard(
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
                                '${patient.age} · ${t(patient.sex)} · ${patient.id}',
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
            ),
            const SizedBox(height: 16),

            // Grade card.
            Entrance(
              delay: const Duration(milliseconds: 150),
              child: AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('DIABETIC RETINOPATHY GRADE'),
                      style: const TextStyle(
                        fontSize: 14.5,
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
                                        text: '${t(detail.titleWord)} ',
                                        style: const TextStyle(
                                          fontFamily: AppTheme.display,
                                          fontSize: 34,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -0.8,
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
                                          letterSpacing: -0.8,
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
                                t(detail.description),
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
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 320),
                                height: i == activeIndex ? 12 : 8,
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
                              t(
                                const [
                                  'No DR',
                                  'Mild',
                                  'Moderate',
                                  'Severe',
                                  'PDR',
                                ][i],
                              ),
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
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
                      t('Findings'),
                      trailing: Text(
                        eye.code,
                        style: const TextStyle(
                          fontSize: 14.5,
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
            ),
            const SizedBox(height: 16),

            // Referral card.
            Entrance(
              delay: const Duration(milliseconds: 190),
              child: AppCard(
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
                          AppIcons.warning,
                          size: 17,
                          color: detail.referralFg,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            t(detail.referralEyebrow).toUpperCase(),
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
                      t(detail.referralTitle),
                      style: const TextStyle(
                        fontFamily: AppTheme.display,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF3B2A12),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      t(detail.referralBody),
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
                                t(step),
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
            ),
            const SizedBox(height: 16),

            // Actions + meta.
            Entrance(
              delay: const Duration(milliseconds: 230),
              child: AppCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    AppButton(
                      label: t('Save & finish'),
                      icon: AppIcons.check,
                      expand: true,
                      loading: _busy,
                      onPressed: _busy ? null : _saveAndFinish,
                    ),
                    const SizedBox(height: 9),
                    AppButton(
                      label: patient.referred
                          ? t('Referral sent')
                          : t('Refer patient'),
                      icon: patient.referred
                          ? AppIcons.checkCircle
                          : AppIcons.paperPlaneTilt,
                      kind: AppButtonKind.ghost,
                      expand: true,
                      onPressed: _busy ? null : _refer,
                    ),
                    const SizedBox(height: 9),
                    AppButton(
                      label: t('Share PDF receipt'),
                      icon: AppIcons.shareNetwork,
                      kind: AppButtonKind.ghost,
                      expand: true,
                      loading: _pdfBusy,
                      onPressed: (_busy || _pdfBusy) ? null : _sharePdf,
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: t('Copy'),
                            icon: AppIcons.copy,
                            kind: AppButtonKind.soft,
                            expand: true,
                            onPressed: _busy ? null : _copy,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: AppButton(
                            label: t('Share'),
                            icon: AppIcons.shareNetwork,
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
                    _MetaRow(t('Model'), widget.detail != null ? t('Vercel AI backend') : t('Demo grading')),
                    _MetaRow(t('Image quality'), '${widget.quality ?? 92}%'),
                    _MetaRow(t('Screened by'), ClinicStore.instance.doctorName),
                    _MetaRow(
                      t('Referral'),
                      patient.referred
                          ? t('Sent to retina clinic')
                          : patient.grade.needsReferral
                          ? t('Pending')
                          : t('Not needed'),
                    ),
                  ],
                ),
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
                    color: AppColors.hint,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    t(
                      'Optsam Fundus is a screening aid, not a diagnosis. A qualified clinician makes the final decision.',
                    ),
                    style: const TextStyle(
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

/// Real fundus photograph: the captured photo when there is one, otherwise
/// the bundled sample fundus image.
class _FundusPreview extends StatelessWidget {
  final String? imagePath;
  final String eyeLabel;

  const _FundusPreview({required this.imagePath, required this.eyeLabel});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: const Color(0xFF070D20),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F0B1229),
            blurRadius: 26,
            offset: Offset(0, 12),
            spreadRadius: -16,
          ),
        ],
      ),
      child: Stack(
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                imagePath != null
                    ? Image.file(File(imagePath!), fit: BoxFit.cover)
                    : Image.asset(
                        'assets/images/fundus_sample.jpg',
                        fit: BoxFit.cover,
                        semanticLabel: 'Fundus photograph',
                      ),
                LayoutBuilder(
                  builder: (context, c) {
                    final w = c.maxWidth;
                    final h = c.maxHeight;
                    return Stack(
                      children: [
                        CustomPaint(
                          size: Size(w, h),
                          painter: _RetinaMarkPainter(),
                        ),
                        Positioned(
                          left: w * 0.71 - 46,
                          top: h * 0.5 - 30,
                          child: _MarkLabel(text: t('Optic disc')),
                        ),
                        Positioned(
                          left: w * 0.35 - 46,
                          top: h * 0.525 + 22,
                          child: _MarkLabel(text: t('Macula / fovea')),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
          Positioned(
            left: 12,
            top: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xB3091026),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0x29FFFFFF)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    AppIcons.eye,
                    size: 14,
                    color: Color(0xFFDCE6FF),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    eyeLabel,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFFDCE6FF),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (imagePath == null)
            Positioned(
              right: 12,
              bottom: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xB3091026),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0x29FFFFFF)),
                ),
                child: Text(
                  t('Sample image'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFDCE6FF),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Draws the optic disc ring and the macula/fovea ring on top of the fundus image.
/// Positions match the website sample (disc on the right, macula on the left).
class _RetinaMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final disc = Offset(size.width * 0.71, size.height * 0.5);
    final discR = size.height * 0.11;
    final fovea = Offset(size.width * 0.35, size.height * 0.525);
    final foveaR = size.height * 0.075;

    final discPaint = Paint()
      ..color = const Color(0xFFFFD166)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(disc, discR, discPaint);

    final foveaPaint = Paint()
      ..color = const Color(0xFF5CE1E6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(fovea, foveaR, foveaPaint);

    final dot = Paint()..color = const Color(0xFF5CE1E6);
    canvas.drawCircle(fovea, 3.5, dot);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MarkLabel extends StatelessWidget {
  final String text;

  const _MarkLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xB3091026),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFFFFFFFF),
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
      label: '${t('Model confidence')} $percent%',
      child: SizedBox(
        width: 92,
        height: 92,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 92,
              height: 92,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: percent / 100),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => CircularProgressIndicator(
                  value: v,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.page,
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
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
                    letterSpacing: -0.3,
                    color: AppColors.navy,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  t('CONFIDENCE'),
                  style: const TextStyle(
                    fontSize: 10,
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
            child: Icon(
              item.flagged ? AppIcons.warning : AppIcons.check,
              size: 15,
              color: fg,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              t(item.name),
              style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            t(item.state).toUpperCase(),
            style: const TextStyle(
              fontSize: 14,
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
