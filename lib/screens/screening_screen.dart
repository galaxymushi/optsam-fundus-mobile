import 'dart:io';
import 'dart:ui' as ui;

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/retina_art.dart';

class ScreeningScreen extends StatefulWidget {
  final void Function(Patient patient, EyeSide eye, int quality) onAnalyzed;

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
  String? _imagePath;
  int _quality = 92;
  DrGrade _gradedResult = DrGrade.moderate;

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
    if (_quality >= 85) return 'Good';
    if (_quality >= 65) return 'Fair';
    return 'Low';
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
      // Deterministic sample grade from the image bytes (model not connected).
      var hash = 7;
      for (var i = 0; i < bytes.length; i += 97) {
        hash = (hash * 31 + bytes[i]) & 0x7fffffff;
      }
      if (!mounted) return;
      setState(() {
        _imagePath = file.path;
        _quality = quality;
        _gradedResult = DrGrade.values[hash % DrGrade.values.length];
      });
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        camera
            ? 'Could not open the camera. Check the camera permission, or use Upload.'
            : 'Could not open the gallery. Check the photo permission, or use Capture.',
      );
    }
  }

  void _useSample() {
    setState(() {
      _imagePath = null;
      _quality = 92;
      _gradedResult = DrGrade.moderate;
    });
  }

  Future<void> _startAnalysis() async {
    if (_analyzing) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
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
    widget.onAnalyzed(patient, _eye, _quality);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _progressController.reset();
      setState(() => _analyzing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Eyebrow('Step 1 of 3'),
            const SizedBox(height: 6),
            Text(
              'New screening',
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            const SizedBox(height: 6),
            const Text(
              'Confirm who you are screening, then capture or upload the fundus image.',
              style: AppText.screenSub,
            ),
            const SizedBox(height: 16),

            // Stepper.
            Wrap(
              spacing: 6,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: const [
                _StepPill(number: 1, label: 'Patient', current: true),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.borderStrong,
                ),
                _StepPill(number: 2, label: 'Image', current: false),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.borderStrong,
                ),
                _StepPill(number: 3, label: 'Review', current: false),
              ],
            ),
            const SizedBox(height: 18),

            // Patient details card.
            AppCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CardHead(
                    icon: Icons.person_outline_rounded,
                    title: 'Patient details',
                    subtitle: 'Saved to the clinic record',
                  ),
                  const SizedBox(height: 16),
                  _FieldLabel('Full name'),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Patient full name',
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Enter the patient name'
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
                            _FieldLabel('Age'),
                            TextFormField(
                              controller: _ageController,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: const InputDecoration(
                                hintText: 'Age',
                              ),
                              validator: (v) {
                                final n = int.tryParse(v ?? '');
                                if (n == null || n < 1 || n > 120) {
                                  return 'Enter a valid age';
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
                            _FieldLabel('Sex'),
                            DropdownButtonFormField<String>(
                              initialValue: _sex,
                              icon: const Icon(
                                Icons.expand_more_rounded,
                                color: AppColors.muted,
                              ),
                              items: const ['Female', 'Male', 'Other']
                                  .map(
                                    (s) => DropdownMenuItem(
                                      value: s,
                                      child: Text(s),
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
                  _FieldLabel('Patient ID'),
                  TextFormField(
                    controller: _idController,
                    decoration: InputDecoration(
                      hintText: 'Auto: ${ClinicStore.instance.nextPatientId()}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  _FieldLabel('Diabetes history'),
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
                          label: option,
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
                    icon: Icons.photo_camera_outlined,
                    title: 'Fundus image',
                    subtitle: _imagePath == null
                        ? 'Sample image · capture or upload a real photo'
                        : 'Photo captured · ready for review',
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
                          label: 'Right eye (OD)',
                          selected: _eye == EyeSide.od,
                          onTap: () => setState(() => _eye = EyeSide.od),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _EyeButton(
                          label: 'Left eye (OS)',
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
                      const Text(
                        'Image quality',
                        style: TextStyle(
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
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: _quality / 100,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            gradient: LinearGradient(
                              colors: [_qualityColor, _qualityColor],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _imagePath == null
                        ? 'Sample image in use. Capture or upload to screen a real photo.'
                        : 'Quality score is a simple resolution check until the model is connected.',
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
                    label: _analyzing ? 'Analyzing image…' : 'Analyze image',
                    icon: Icons.auto_awesome_outlined,
                    expand: true,
                    loading: _analyzing,
                    onPressed: _analyzing ? null : _startAnalysis,
                  ),
                  const SizedBox(height: 8),
                  const Center(
                    child: Text(
                      'Demo grading · model not connected yet',
                      style: TextStyle(fontSize: 12, color: AppColors.hint),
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
                                  widthFactor: _progressController.value.clamp(
                                    0.02,
                                    1.0,
                                  ),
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
                                  _progressLabel,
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
    return Container(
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
          child: Container(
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
          child: Container(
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
                  Icons.visibility_outlined,
                  size: 17,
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
            if (hasImage)
              Image.file(File(imagePath!), fit: BoxFit.cover)
            else ...[
              Positioned.fill(
                child: CustomPaint(painter: _DashedFramePainter()),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = (constraints.maxHeight * 0.96).clamp(
                        120.0,
                        230.0,
                      );
                      return RetinaArt(size: size);
                    },
                  ),
                ),
              ),
            ],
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
                      hasImage ? 'Photo captured' : 'Sample image',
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
                    icon: Icons.photo_camera_outlined,
                    label: hasImage ? 'Retake' : 'Capture',
                    onTap: onCapture,
                  ),
                  const SizedBox(width: 8),
                  _StageButton(
                    icon: Icons.photo_library_outlined,
                    label: 'Upload',
                    onTap: onUpload,
                  ),
                  if (hasImage) ...[
                    const SizedBox(width: 8),
                    _StageButton(
                      icon: Icons.restore_rounded,
                      label: 'Sample',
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
    return const Row(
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
    );
  }
}
