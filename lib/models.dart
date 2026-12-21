import 'package:material_ui/material_ui.dart';

import 'l10n.dart';
import 'theme.dart';

enum DrGrade { none, mild, moderate, severe, pdr }

extension DrGradeX on DrGrade {
  String get label {
    switch (this) {
      case DrGrade.none:
        return t('No DR');
      case DrGrade.mild:
        return t('Mild NPDR');
      case DrGrade.moderate:
        return t('Moderate NPDR');
      case DrGrade.severe:
        return t('Severe NPDR');
      case DrGrade.pdr:
        return 'PDR';
    }
  }

  String get shortLabel {
    switch (this) {
      case DrGrade.none:
        return t('No DR');
      case DrGrade.mild:
        return t('Mild');
      case DrGrade.moderate:
        return t('Moderate');
      case DrGrade.severe:
        return t('Severe');
      case DrGrade.pdr:
        return 'PDR';
    }
  }

  Color get fg {
    switch (this) {
      case DrGrade.none:
        return AppColors.success;
      case DrGrade.mild:
        return AppColors.info;
      case DrGrade.moderate:
        return AppColors.amber;
      case DrGrade.severe:
        return AppColors.danger;
      case DrGrade.pdr:
        return const Color(0xFFA61B1B);
    }
  }

  Color get bg {
    switch (this) {
      case DrGrade.none:
        return AppColors.successSoft;
      case DrGrade.mild:
        return AppColors.infoSoft;
      case DrGrade.moderate:
        return AppColors.amberSoft;
      case DrGrade.severe:
        return AppColors.dangerSoft;
      case DrGrade.pdr:
        return const Color(0xFFFBE3E3);
    }
  }

  bool get needsReferral => this != DrGrade.none;
}

enum EyeSide { od, os }

extension EyeSideX on EyeSide {
  String get label =>
      t(this == EyeSide.od ? 'Right eye (OD)' : 'Left eye (OS)');
  String get code => this == EyeSide.od ? 'OD' : 'OS';
}

class Patient {
  final String id;
  final String name;
  final int age;
  final String sex;
  final EyeSide eye;
  final DrGrade grade;
  final String dateLabel;
  final String timeLabel;
  final String initials;
  final int avatarStyle; // 1..5
  final String diabetesHistory;
  final int? diabetesYears;
  final bool referred;
  final String? imagePath;

  const Patient({
    required this.id,
    required this.name,
    required this.age,
    required this.sex,
    required this.eye,
    required this.grade,
    required this.dateLabel,
    required this.timeLabel,
    required this.initials,
    required this.avatarStyle,
    this.diabetesHistory = 'Known diabetes',
    this.diabetesYears,
    this.referred = false,
    this.imagePath,
  });

  Patient copyWith({bool? referred}) {
    return Patient(
      id: id,
      name: name,
      age: age,
      sex: sex,
      eye: eye,
      grade: grade,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      initials: initials,
      avatarStyle: avatarStyle,
      diabetesHistory: diabetesHistory,
      diabetesYears: diabetesYears,
      referred: referred ?? this.referred,
      imagePath: imagePath,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'age': age,
    'sex': sex,
    'eye': eye.name,
    'grade': grade.name,
    'dateLabel': dateLabel,
    'timeLabel': timeLabel,
    'initials': initials,
    'avatarStyle': avatarStyle,
    'diabetesHistory': diabetesHistory,
    'diabetesYears': diabetesYears,
    'referred': referred,
    'imagePath': imagePath,
  };

  static Patient fromJson(Map<String, dynamic> json) {
    return Patient(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Unknown',
      age: (json['age'] as num?)?.toInt() ?? 0,
      sex: json['sex'] as String? ?? 'Unknown',
      eye: EyeSide.values.firstWhere(
        (e) => e.name == json['eye'],
        orElse: () => EyeSide.od,
      ),
      grade: DrGrade.values.firstWhere(
        (g) => g.name == json['grade'],
        orElse: () => DrGrade.none,
      ),
      dateLabel: json['dateLabel'] as String? ?? '',
      timeLabel: json['timeLabel'] as String? ?? '',
      initials: json['initials'] as String? ?? 'NA',
      avatarStyle: (json['avatarStyle'] as num?)?.toInt() ?? 1,
      diabetesHistory: json['diabetesHistory'] as String? ?? 'Unknown',
      diabetesYears: (json['diabetesYears'] as num?)?.toInt(),
      referred: json['referred'] as bool? ?? false,
      imagePath: json['imagePath'] as String?,
    );
  }

  bool matchesQuery(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return name.toLowerCase().contains(q) || id.toLowerCase().contains(q);
  }
}

class FindingItem {
  final String name;
  final String state; // Present, Not seen, Low, ...
  final bool flagged;

  const FindingItem(this.name, this.state, {required this.flagged});
}

class GradeDetail {
  final String titleWord;
  final String titleLevel;
  final String description;
  final int confidence;
  final List<FindingItem> findings;
  final String referralEyebrow;
  final String referralTitle;
  final String referralBody;
  final List<String> referralSteps;
  final Color referralFg;
  final Color referralBg;
  final Color referralBorder;

  const GradeDetail({
    required this.titleWord,
    required this.titleLevel,
    required this.description,
    required this.confidence,
    required this.findings,
    required this.referralEyebrow,
    required this.referralTitle,
    required this.referralBody,
    required this.referralSteps,
    required this.referralFg,
    required this.referralBg,
    required this.referralBorder,
  });
}

class DemoData {
  static const clinicName = 'Mwanza Eye Clinic';
  static const clinicPlace = 'Mwanza, Tanzania';
  static const doctorName = 'Dr. Amina H. Salum';
  static const todayLabel = 'Monday, 21 December 2026';
  static const modelName = 'Optsam Fundus v0.9';

  static const neema = Patient(
    id: 'OF-2026-0142',
    name: 'Neema J. Mushi',
    age: 54,
    sex: 'Female',
    eye: EyeSide.od,
    grade: DrGrade.moderate,
    dateLabel: '21 Dec 2026',
    timeLabel: '09:42',
    initials: 'NM',
    avatarStyle: 3,
    diabetesYears: 9,
  );

  static const joseph = Patient(
    id: 'OF-2026-0139',
    name: 'Joseph K. Mwakyusa',
    age: 61,
    sex: 'Male',
    eye: EyeSide.os,
    grade: DrGrade.none,
    dateLabel: '21 Dec 2026',
    timeLabel: '09:15',
    initials: 'JM',
    avatarStyle: 2,
  );

  static const amina = Patient(
    id: 'OF-2026-0128',
    name: 'Amina H. Salum',
    age: 47,
    sex: 'Female',
    eye: EyeSide.od,
    grade: DrGrade.mild,
    dateLabel: '20 Dec 2026',
    timeLabel: '08:51',
    initials: 'AS',
    avatarStyle: 1,
  );

  static const bakari = Patient(
    id: 'OF-2026-0131',
    name: 'Bakari M. Ndulu',
    age: 68,
    sex: 'Male',
    eye: EyeSide.os,
    grade: DrGrade.severe,
    dateLabel: '20 Dec 2026',
    timeLabel: '08:20',
    initials: 'BN',
    avatarStyle: 4,
  );

  static const grace = Patient(
    id: 'OF-2026-0115',
    name: 'Grace T. Kimaro',
    age: 39,
    sex: 'Female',
    eye: EyeSide.od,
    grade: DrGrade.none,
    dateLabel: '19 Dec 2026',
    timeLabel: 'Yesterday',
    initials: 'GK',
    avatarStyle: 5,
  );

  static const hamisi = Patient(
    id: 'OF-2026-0102',
    name: 'Hamisi O. Juma',
    age: 45,
    sex: 'Male',
    eye: EyeSide.od,
    grade: DrGrade.none,
    dateLabel: '18 Dec 2026',
    timeLabel: '18 Dec',
    initials: 'HJ',
    avatarStyle: 2,
  );

  static const recent = <Patient>[neema, joseph, amina, bakari, grace];

  static const patients = <Patient>[
    neema,
    joseph,
    bakari,
    amina,
    grace,
    hamisi,
  ];

  static const weekBars = <double>[0.58, 0.71, 0.55, 0.84, 1.0, 0.45, 0.39];
  static const weekLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static GradeDetail detailFor(DrGrade grade) {
    switch (grade) {
      case DrGrade.moderate:
        return const GradeDetail(
          titleWord: 'Moderate',
          titleLevel: 'NPDR',
          description: 'More than mild, less than severe. Microaneurysms, dot hemorrhages and hard exudates are visible. Refer for a full ophthalmology review.',
          confidence: 87,
          findings: [
            FindingItem('Microaneurysms', 'Present', flagged: true),
            FindingItem('Dot and blot hemorrhages', 'Present', flagged: true),
            FindingItem('Hard exudates', 'Present', flagged: true),
            FindingItem('Neovascularization', 'Not seen', flagged: false),
            FindingItem('Macular edema suspicion', 'Low', flagged: false),
          ],
          referralEyebrow: 'Referral recommended',
          referralTitle: 'Refer within 4 weeks',
          referralBody: 'Moderate NPDR with exudates near the macula warrants an ophthalmologist review and, if available, an OCT.',
          referralSteps: [
            'Book retina clinic appointment',
            'Check blood pressure and HbA1c',
            'Repeat screening in 6 months if stable',
          ],
          referralFg: AppColors.amber,
          referralBg: AppColors.amberSoft,
          referralBorder: Color(0xFFF3DDB4),
        );
      case DrGrade.mild:
        return const GradeDetail(
          titleWord: 'Mild',
          titleLevel: 'NPDR',
          description: 'Only microaneurysms are visible. No hard exudates, hemorrhages or neovascularization. Control blood sugar and review at the next visit.',
          confidence: 89,
          findings: [
            FindingItem('Microaneurysms', 'Present', flagged: true),
            FindingItem('Dot and blot hemorrhages', 'Not seen', flagged: false),
            FindingItem('Hard exudates', 'Not seen', flagged: false),
            FindingItem('Neovascularization', 'Not seen', flagged: false),
            FindingItem('Macular edema suspicion', 'Low', flagged: false),
          ],
          referralEyebrow: 'Referral advised',
          referralTitle: 'Refer within 12 months',
          referralBody: 'Mild NPDR rarely needs urgent care. Book a routine ophthalmology review and tighten metabolic control.',
          referralSteps: [
            'Book routine retina review',
            'Check blood pressure and HbA1c',
            'Repeat screening in 12 months',
          ],
          referralFg: AppColors.primaryDeep,
          referralBg: AppColors.primarySoft,
          referralBorder: Color(0xFFC6D7F5),
        );
      case DrGrade.severe:
        return const GradeDetail(
          titleWord: 'Severe',
          titleLevel: 'NPDR',
          description: 'Extensive dot and blot hemorrhages, venous beading and hard exudates are visible. High risk of progression to PDR. Refer now.',
          confidence: 91,
          findings: [
            FindingItem('Microaneurysms', 'Present', flagged: true),
            FindingItem('Dot and blot hemorrhages', 'Present', flagged: true),
            FindingItem('Hard exudates', 'Present', flagged: true),
            FindingItem('Venous beading', 'Present', flagged: true),
            FindingItem('Neovascularization', 'Not seen', flagged: false),
            FindingItem('Macular edema suspicion', 'High', flagged: true),
          ],
          referralEyebrow: 'Urgent referral',
          referralTitle: 'Refer within 1 week',
          referralBody: 'Severe NPDR carries a high risk of vision loss. An ophthalmologist should review the eye and decide on laser or anti-VEGF treatment.',
          referralSteps: [
            'Book urgent retina clinic appointment',
            'Check blood pressure, HbA1c and lipids',
            'Repeat screening in 3 to 6 months',
          ],
          referralFg: AppColors.danger,
          referralBg: AppColors.dangerSoft,
          referralBorder: Color(0xFFF6CFCF),
        );
      case DrGrade.pdr:
        return const GradeDetail(
          titleWord: 'Proliferative',
          titleLevel: 'PDR',
          description: 'New vessels and pre-retinal hemorrhage are visible. This is sight-threatening and needs same-day ophthalmology care.',
          confidence: 93,
          findings: [
            FindingItem('Microaneurysms', 'Present', flagged: true),
            FindingItem('Dot and blot hemorrhages', 'Present', flagged: true),
            FindingItem('Neovascularization', 'Present', flagged: true),
            FindingItem('Pre-retinal hemorrhage', 'Present', flagged: true),
            FindingItem('Macular edema suspicion', 'High', flagged: true),
          ],
          referralEyebrow: 'Emergency referral',
          referralTitle: 'Refer today',
          referralBody: 'Proliferative diabetic retinopathy can bleed or detach the retina at any time. Send the patient to the retina clinic on the same day.',
          referralSteps: [
            'Send to retina clinic today',
            'Check blood pressure and HbA1c',
            'Start treatment planning with the ophthalmologist',
          ],
          referralFg: Color(0xFFA61B1B),
          referralBg: Color(0xFFFBE3E3),
          referralBorder: Color(0xFFF3C4C4),
        );
      case DrGrade.none:
        return const GradeDetail(
          titleWord: 'No',
          titleLevel: 'DR',
          description: 'No signs of diabetic retinopathy are visible in this image. Keep the patient on the routine annual screening pathway.',
          confidence: 94,
          findings: [
            FindingItem('Microaneurysms', 'Not seen', flagged: false),
            FindingItem('Dot and blot hemorrhages', 'Not seen', flagged: false),
            FindingItem('Hard exudates', 'Not seen', flagged: false),
            FindingItem('Neovascularization', 'Not seen', flagged: false),
            FindingItem('Macular edema suspicion', 'Low', flagged: false),
          ],
          referralEyebrow: 'No referral needed',
          referralTitle: 'Screen again in 12 months',
          referralBody: 'No diabetic retinopathy was found. Advise the patient to keep blood sugar and blood pressure under control and return for annual screening.',
          referralSteps: [
            'Give routine eye-health advice',
            'Check blood pressure and HbA1c at the clinic',
            'Repeat screening in 12 months',
          ],
          referralFg: AppColors.success,
          referralBg: AppColors.successSoft,
          referralBorder: Color(0xFFC9E9D8),
        );
    }
  }
}
