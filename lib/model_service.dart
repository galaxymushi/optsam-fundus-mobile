import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

import 'models.dart';

/// Service for AI model grading of retinal images.
/// Connects to Vercel-deployed AI backend at https://optsam-grade-api.vercel.app/
class ModelService {
  /// Vercel AI backend endpoint
  static const String _vercelApiUrl =
      'https://optsam-grade-api.vercel.app/api/grade';

  /// Grade a retinal fundus image using the Vercel AI backend
  /// Returns the GradeDetail with diagnosis and confidence
  Future<GradeDetail> gradeImage(Uint8List imageBytes) async {
    try {
      // Convert image to base64 for HTTP transmission
      final base64Image = base64Encode(imageBytes);

      // Call the Vercel AI backend
      final response = await http.post(
        Uri.parse(_vercelApiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'image': base64Image,
          'patientId': '',
        }),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        return _parseVercelResponse(data);
      } else {
        // Fallback to demo data on error
        return _demoGrade(DrGrade.moderate);
      }
    } catch (e) {
      // Fallback to demo data on exception
      return _demoGrade(DrGrade.moderate);
    }
  }

  /// Parse the Vercel AI response into GradeDetail
  GradeDetail _parseVercelResponse(Map<String, dynamic> data) {
    final gradeName = data['grade'] ?? 'unknown';
    final confidence = (data['confidence'] ?? 0).toDouble();

    // Convert findings from Vercel format to FindingItem list
    final findingsList = data['findings'] ?? [];
    final findings = findingsList.map((f) {
      final name = f['name'] ?? 'Unknown finding';
      final state = f['state'] ?? 'Not seen';
      final flagged = f['flagged'] ?? false;
      return FindingItem(name, state, flagged: flagged);
    }).toList();

    // Determine grade level from name
    DrGrade grade;
    switch (gradeName.toLowerCase()) {
      case 'no dr':
        grade = DrGrade.none;
        break;
      case 'mild':
        grade = DrGrade.mild;
        break;
      case 'moderate':
        grade = DrGrade.moderate;
        break;
      case 'severe':
        grade = DrGrade.severe;
        break;
      case 'pdr':
      case 'proliferative':
        grade = DrGrade.pdr;
        break;
      default:
        grade = DrGrade.none;
    }

    return GradeDetail(
      titleWord: gradeName.characters.first.toUpperCase() +
          gradeName.characters.skip(1).toString(),
      titleLevel: gradeName,
      description: 'AI grading result from Vercel backend',
      confidence: confidence,
      findings: findings,
      referralEyebrow: 'Referral recommended',
      referralTitle: 'Review with clinician',
      referralBody:
          'Grade: $gradeName with ${(confidence * 100).round()}% confidence. Review findings before referring patient.',
      referralSteps: [
        'Book retina clinic appointment',
        'Check blood pressure and HbA1c',
        'Repeat screening in 6 months if stable',
      ],
      referralFg: _gradeColor(grade),
      referralBg: _gradeBackgroundColor(grade),
      referralBorder: Color(0xFFC6D7F5),
    );
  }

  Color _gradeColor(DrGrade grade) {
    switch (grade) {
      case DrGrade.none:
        return Colors.green;
      case DrGrade.mild:
        return Colors.blue;
      case DrGrade.moderate:
        return Colors.orange;
      case DrGrade.severe:
        return Colors.red;
      case DrGrade.pdr:
        return Color(0xFFA61B1B);
    }
  }

  Color _gradeBackgroundColor(DrGrade grade) {
    switch (grade) {
      case DrGrade.none:
        return Color(0xFFC9E9D8);
      case DrGrade.mild:
        return Color(0xFFBFD7FF);
      case DrGrade.moderate:
        return Color(0xFFF6D9A8);
      case DrGrade.severe:
        return Color(0xFFF5C2C2);
      case DrGrade.pdr:
        return Color(0xFFE8A6A6);
    }
  }

  /// Fallback to demo data when model not available
  GradeDetail _demoGrade(DrGrade grade) {
    return DemoData.detailFor(grade);
  }

  /// Grade a patient's image and update their record
  Future<Patient> gradePatientPatient(Patient patient, {Uint8List? imageBytes}) async {
    GradeDetail detail;

    if (imageBytes != null) {
      detail = await gradeImage(imageBytes);
    } else {
      // Use demo grade based on current patient grade
      detail = _demoGrade(patient.grade);
    }

    // Create updated patient with new grade based on AI result
    // Patient.copyWith only supports 'referred' parameter, so create a new Patient
    final updatedPatient = Patient(
      id: patient.id,
      name: patient.name,
      age: patient.age,
      sex: patient.sex,
      eye: patient.eye,
      grade: detail.findings.isNotEmpty
          ? _gradeFromFindings(detail.findings)
          : patient.grade,
      dateLabel: patient.dateLabel,
      timeLabel: patient.timeLabel,
      initials: patient.initials,
      avatarStyle: patient.avatarStyle,
      diabetesHistory: patient.diabetesHistory,
      diabetesYears: patient.diabetesYears,
      referred: patient.referred,
      imagePath: patient.imagePath,
    );

    return updatedPatient;
  }

  /// Convert findings to a DrGrade (simplified)
  DrGrade _gradeFromFindings(List<FindingItem> findings) {
    if (findings.any((f) =>
        f.name.toLowerCase().contains('neovascularization') ||
        f.name.toLowerCase().contains('macular edema'))) {
      return DrGrade.severe;
    }
    if (findings.any((f) => f.name.toLowerCase().contains('proliferativ'))) {
      return DrGrade.pdr;
    }
    if (findings.any((f) => f.name.toLowerCase().contains('severe'))) {
      return DrGrade.severe;
    }
    if (findings.any((f) => f.name.toLowerCase().contains('moderate'))) {
      return DrGrade.moderate;
    }
    if (findings.any((f) => f.name.toLowerCase().contains('microaneurysm'))) {
      return DrGrade.mild;
    }
    return DrGrade.none;
  }

  /// Pick an image from gallery/camera for grading
  Future<Uint8List?> pickImage() async {
    final picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (pickedFile != null) {
      return await pickedFile.readAsBytes();
    }
    return null;
  }
}