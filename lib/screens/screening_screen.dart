import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import '../icons.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../models.dart';
import '../model_service.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';

class ScreeningScreen extends StatefulWidget {
  final void Function(Patient patient, EyeSide eye, int quality, GradeDetail? detail) onAnalyzed;

  const ScreeningScreen({super.key, required this.onAnalyzed});

  @override
  State<ScreeningScreen> createState() => _ScreeningScreenState();
}

class _ScreeningScreenState extends State<ScreeningScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _idController = TextEditingController();
  final _picker = ImagePicker();

  String _sex = 'Female';
  String _history = 'Unknown';
  EyeSide _eye = EyeSide.od;
  bool _analyzing = false;
  bool _consent = false;
  String? _imagePath;
  int _quality = 92;
  DrGrade _gradedResult = DrGrade.moderate;
  GradeDetail? _gradeDetail;
  final ModelService _modelService = ModelService();

  late final AnimationController _progressController;
  String _progressLabel = 'Checking image quality…';
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _progressController =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 2200),
          )
          ..addListener(() {
            final v = _progressController.value;
            final label = v < 0.4
                ? 'Checking image quality…'
                : v < 0.78
                ? 'Running the grading model…'
                : 'Preparing findings…';
            if (label != _progressLabel) {
              setState(() => _progressLabel = label);
            }
          })
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed && !_navigated) {
              _navigated = true;
              _finishAnalysis();
            }
          });
  }

  @override
  void dispose() {
    _progressController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _idController.dispose();
    super.dispose();
  }

  String _initialsFrom(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'NA';
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String get _qualityWord {
    if (_quality >= 85) return t('Good');
    if (_quality >= 65) return t('Fair');
    return t('Low');
  }

  Color get _qualityColor {
    if (_quality >= 85) return AppColors.success;
    if (_quality >= 65) return AppColors.amber;
    return AppColors.danger;
  }

  Future<void> _pickImage({required bool camera}) async {
    try {
      final file = await _picker.pickImage(
        source: camera ? ImageSource.camera : ImageSource.gallery,
        maxWidth: 2048,
        imageQuality: 92,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      var quality = 70;
      try {
        final codec = await ui.instantiateImageCodec(Uint8List.fromList(bytes));
        final frame = await codec.getNextFrame();
        final shortest = frame.image.width < frame.image.height
            ? frame.image.width
            : frame.image.height;
        // Simple resolution-based quality check until the real model is added.
        quality = ((shortest / 1200) * 96).round().clamp(35, 96);
        frame.image.dispose();
      } catch (_) {}
      if (!mounted) return;
      setState(() {
        _imagePath = file.path;
        _quality = quality;
      });
      // Grade the real image via the Vercel AI backend.
      GradeDetail? detail;
      try {
        detail = await _modelService.gradeImage(Uint8List.fromList(bytes));
      } catch (_) {
        detail = null;
      }
      if (!mounted) return;
      DrGrade grade = _gradedResult;
      if (detail != null) {
        final name = detail.titleLevel.toLowerCase();
        if (name.contains('no')) {
          grade = DrGrade.none;
        } else if (name.contains('mild')) {
          grade = DrGrade.mild;
        } else if (name.contains('moderate')) {
          grade = DrGrade.moderate;
        } else if (name.contains('severe')) {
          grade = DrGrade.severe;
        } else if (name.contains('pdr') || name.contains('prolifer')) {
          grade = DrGrade.pdr;
        }
      }
      setState(() {
        _gradedResult = grade;
        _gradeDetail = detail;
      });
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        camera
            ? t(
                'Could not open the camera. Check the camera permission, or use Upload.',
              )
            : t(
                'Could not open the gallery. Check the photo permission, or use Capture.',
              ),
      );
    }
  }

  void _useSample() {
    setState(() {
      _imagePath = null;
      _quality = 92;
      _gradedResult = DrGrade.moderate;
      _gradeDetail = null;
    });
  }

  Future<void> _startAnalysis() async {
    if (_analyzing) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_consent) {
      showAppToast(context, t('Confirm patient consent first'));
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _analyzing = true;
      _navigated = false;
      _progressLabel = 'Checking image quality…';
    });
    _progressController.forward(from: 0);
  }

  Future<void> _finishAnalysis() async {
    final name = _nameController.text.trim();
    final age = int.tryParse(_ageController.text.trim()) ?? 0;
    final now = TimeOfDay.now();
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    var avatarStyle = 1;
    for (final unit in name.codeUnits) {
      avatarStyle = (avatarStyle + unit) % 5 + 1;
    }
    final id = _idController.text.trim().isEmpty
        ? ClinicStore.instance.nextPatientId()
        : _idController.text.trim();
    final patient = Patient(
      id: id,
      name: name,
      age: age,
      sex: _sex,
      eye: _eye,
      grade: _gradedResult,
      dateLabel: ClinicStore.instance.todayLabel,
      timeLabel: time,
      initials: _initialsFrom(name),
      avatarStyle: avatarStyle,
      diabetesHistory: _history,
      imagePath: _imagePath,
    );
    await ClinicStore.instance.savePatient(patient);
    if (!mounted) return;
    widget.onAnalyzed(patient, _eye, _quality, _gradeDetail);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _progressController.reset();
      setState(() => _analyzing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Eyebrow(t('Step 1 of 3')),
            const SizedBox(height: 6),
            Text(
              t('New screening'),
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            Text(
              t(
                'Confirm who you are screening, then capture or upload the fundus image.',
              ),
              style: AppText.screenSub,
            ),
            const SizedBox(height: 16),

            // Stepper.
            Wrap(
              spacing: 6,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _StepPill(number: 1, label: t('Patient'), current: true),
                const Icon(
                  AppIcons.caretRight,
                  size: 16,
                  color: AppColors.borderStrong,
                ),
                _StepPill(number: 2, label: t('Image'), current: false),
                const Icon(
                  AppIcons.caretRight,
                  size: 16,
                  color: AppColors.borderStrong,
                ),
                _StepPill(number: 3, label: t('Review'), current: false),
              ],
            ),
            const SizedBox(height: 18),

            // Patient details card.
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CardHead(
                    icon: AppIcons.user,
                    title: t('Patient details'),
                    subtitle: t('Saved to the clinic record'),
                  ),
                  const SizedBox(height: 16),
                  _FieldLabel(t('Full name')),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      hintText: t('Patient full name'),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? t('Enter the patient name')
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel(t('Age')),
                            TextFormField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                hintText: t('Age'),
                              ),
                              validator: (v) {
                                final n = int.tryParse(v ?? '');
                                if (n == null || n < 1 || n > 120) {
                                  return t('Enter a valid age');
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _FieldLabel(t('Sex')),
                            DropdownButtonFormField<String>(
                              initialValue: _sex,
                              icon: const Icon(
                                AppIcons.caretDown,
                                color: AppColors.muted,
                              ),
                              items: const ['Female', 'Male', 'Other']
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(t(s)),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _sex = v ?? 'Female'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _FieldLabel(t('Patient ID')),
                  TextFormField(
                    controller: _idController,
                    decoration: InputDecoration(
                      hintText: 'Auto: ${ClinicStore.instance.nextPatientId()}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _FieldLabel(t('Diabetes history')),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final option in const [
                        'None',
                        'Known diabetes',
                        'Unknown',
                      ])
                        _HistoryChip(
                          label: t(option),
                          selected: _history == option,
                          onTap: () => setState(() => _history = option),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Fundus image card.
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CardHead(
                    icon: AppIcons.camera,
                    title: t('Fundus image'),
                    subtitle: _imagePath == null
                        ? t('Sample image · capture or upload a real photo')
                        : t('Photo captured · ready for review'),
                  ),
                  const SizedBox(height: 16),
                  _CaptureStage(
                    imagePath: _imagePath,
                    onCapture: () => _pickImage(camera: true),
                    onUpload: () => _pickImage(camera: false),
                    onSample: _useSample,
                  ),
                  const SizedBox(height: 14),

                  // Eye selector.
                  Row(
                    children: [
                      Expanded(
                        child: _EyeButton(
                          label: t('Right eye (OD)'),
                          selected: _eye == EyeSide.od,
                          onTap: () => setState(() => _eye = EyeSide.od),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _EyeButton(
                          label: t('Left eye (OS)'),
                          selected: _eye == EyeSide.os,
                          onTap: () => setState(() => _eye = EyeSide.os),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Quality meter.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        t('Image quality'),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                      Text(
                        '$_qualityWord · $_quality%',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: _qualityColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Container(
                      height: 8,
                      decoration: BoxDecoration(
                        color: AppColors.page,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.05, end: _quality / 100),
                        duration: const Duration(milliseconds: 650),
                        curve: Curves.easeOutCubic,
                        builder: (context, factor, _) =>
                            FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: factor,
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  color: _qualityColor,
                                ),
                              ),
                            ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _imagePath == null
                        ? t(
                            'Sample image in use. Capture or upload to screen a real photo.',
                          )
                        : t(
                            'Quality score is a simple resolution check until the model is connected.',
                          ),
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.hint,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                  const SizedBox(height: 16),

                  AppButton(
                    label: _analyzing
                        ? t('Analyzing image…')
                        : t('Analyze image'),
                    icon: AppIcons.sparkle,
                    expand: true,
                    loading: _analyzing,
                    onPressed: _analyzing ? null : _startAnalysis,
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      t('Demo grading · model not connected yet'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.hint,
                      ),
                    ),
                  ),

                  if (_analyzing) ...[
                    const SizedBox(height: 14),
                    AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, _) {
                        return Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: Container(
                                height: 8,
                                color: AppColors.page,
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: _progressController.value
                                      .clamp(0.02, 1.0),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(999),
                                      gradient: const LinearGradient(
                                        colors: [
                                          AppColors.primary,
                                          Color(0xFF6AA4FF),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  t(_progressLabel),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const Text(
                                  DemoData.modelName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Patient consent and permission card with the Optsam logo.
            AppCard(
              padding: const EdgeInsets.all(18),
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
                          t('Patient consent & permission'),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    t(
                      'I confirm the patient agreed to fundus photography and to saving this screening record at this clinic. Optsam Fundus is a screening aid, not a diagnosis.',
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: Checkbox(
                          value: _consent,
                          activeColor: AppColors.primary,
                          onChanged: (v) =>
                              setState(() => _consent = v ?? false),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _consent = !_consent),
                          behavior: HitTestBehavior.opaque,
                          child: Text(
                            t('Patient has given consent'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const _DisclaimerNote(),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: AppColors.ink,
        ),
      ),
    );
  }
}

class _StepPill extends StatelessWidget {
  final int number;
  final String label;
  final bool current;

  const _StepPill({
    required this.number,
    required this.label,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: current ? AppColors.primarySoft : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: current ? AppColors.primary200 : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: current ? AppColors.primary : AppColors.page,
            ),
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: current ? Colors.white : AppColors.muted,
              ),
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: current ? AppColors.primaryDeep : AppColors.hint,
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _HistoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.94,
      child: Material(
        color: selected ? AppColors.primarySoft : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? AppColors.primary200 : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primaryDeep : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EyeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _EyeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.96,
      child: Material(
        color: selected ? AppColors.primarySoft : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  AppIcons.eye,
                  size: 17,
                  fill: selected ? 1 : 0,
                  color: selected ? AppColors.primaryDeep : AppColors.muted,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: selected ? AppColors.primaryDeep : AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CaptureStage extends StatelessWidget {
  final String? imagePath;
  final VoidCallback onCapture;
  final VoidCallback onUpload;
  final VoidCallback onSample;

  const _CaptureStage({
    required this.imagePath,
    required this.onCapture,
    required this.onUpload,
    required this.onSample,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath != null;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const RadialGradient(
            center: Alignment(0, -1),
            radius: 1.25,
            colors: [Color(0xFF0E1A3D), Color(0xFF0B1229), Color(0xFF070D20)],
            stops: [0.0, 0.6, 1.0],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _DashedFramePainter()),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 380),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
                  child: child,
                ),
              ),
              child: hasImage
                  ? SizedBox.expand(
                      key: ValueKey(imagePath),
                      child: Image.file(File(imagePath!), fit: BoxFit.cover),
                    )
                  : _FundusSample(key: const ValueKey('sample')),
            ),
            // Status badge.
            Positioned(
              left: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xBF091026),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0x29FFFFFF)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: hasImage
                            ? const Color(0xFF4ADE80)
                            : const Color(0xFFF5B54B),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      hasImage ? t('Photo captured') : t('Sample image'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.4,
                        color: Color(0xFFDCE6FF),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Capture / upload tools.
            Positioned(
              left: 0,
              right: 0,
              bottom: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _StageButton(
                    icon: hasImage
                        ? AppIcons.cameraRotate
                        : AppIcons.camera,
                    label: hasImage ? t('Retake') : t('Capture'),
                    onTap: onCapture,
                  ),
                  const SizedBox(width: 8),
                  _StageButton(
                    icon: AppIcons.image,
                    label: t('Upload'),
                    onTap: onUpload,
                  ),
                  if (hasImage) ...[
                    const SizedBox(width: 8),
                    _StageButton(
                      icon: AppIcons.repeat,
                      label: t('Sample'),
                      onTap: onSample,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Real fundus photograph shown in the capture stage until the user takes
/// or uploads a photo.
class _FundusSample extends StatelessWidget {
  const _FundusSample({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final d = (constraints.maxHeight * 0.78).clamp(120.0, 250.0);
        return Center(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 48),
            child: Container(
              width: d,
              height: d,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0x33FFFFFF), width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x99000000),
                    blurRadius: 26,
                    offset: Offset(0, 12),
                    spreadRadius: -6,
                  ),
                ],
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/fundus_sample.jpg',
                  fit: BoxFit.cover,
                  semanticLabel: 'Sample fundus photograph',
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StageButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _StageButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.94,
      child: Material(
        color: const Color(0x1FFFFFFF),
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(13),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0x33FFFFFF)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedFramePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    // Build the inset rect around the full stage.
    final rect = Rect.fromLTWH(14, 14, size.width - 28, size.height - 28);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, const Radius.circular(16)));
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + 6).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += 11;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DisclaimerNote extends StatelessWidget {
  const _DisclaimerNote();

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}
