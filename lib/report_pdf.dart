import 'dart:io';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'l10n.dart';
import 'models.dart';
import 'store.dart';

/// Builds a clean A4 screening receipt (PDF report) with the Optsam Fundus
/// logo, clinic details, patient details, grade, findings and referral advice.
Future<List<int>> buildPatientReceiptPdfBytes({
  required Patient patient,
  required EyeSide eye,
  int? quality,
}) async {
  final logoData = await rootBundle.load('assets/images/optsam_logo.png');
  final logo = pw.MemoryImage(logoData.buffer.asUint8List());
  final detail = DemoData.detailFor(patient.grade);
  final store = ClinicStore.instance;

  final navy = PdfColor.fromHex('#0B1229');
  final primary = PdfColor.fromHex('#0A5FF2');
  final ink = PdfColor.fromHex('#111A33');
  final muted = PdfColor.fromHex('#6E7B93');
  final border = PdfColor.fromHex('#DDE8FB');
  final gradeColor = PdfColor.fromHex(
    '#${(patient.grade.fg.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
  );
  final gradeBg = PdfColor.fromHex(
    '#${(patient.grade.bg.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
  );

  pw.Widget labelValue(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 110,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontSize: 9, color: muted),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: 9.5,
                color: ink,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget sectionTitle(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        text.toUpperCase(),
        style: pw.TextStyle(
          fontSize: 8.5,
          letterSpacing: 1.1,
          fontWeight: pw.FontWeight.bold,
          color: primary,
        ),
      ),
    );
  }

  pw.Widget card({required pw.Widget child}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(14),
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        borderRadius: pw.BorderRadius.circular(10),
        border: pw.Border.all(color: border, width: 0.8),
      ),
      child: child,
    );
  }

  final historyText = patient.diabetesYears != null
      ? '${t('Diabetes')} - ${patient.diabetesYears} ${t('yrs')}'
      : t(patient.diabetesHistory);

  final doc = pw.Document(
    title: '${t('Screening receipt')} ${patient.id}',
    author: 'Optsam Fundus',
    creator: 'Optsam Fundus',
  );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (context) => [
        // Header band with logo and receipt number.
        pw.Container(
          padding: const pw.EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: pw.BoxDecoration(
            color: navy,
            borderRadius: pw.BorderRadius.circular(12),
          ),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 7,
                ),
                decoration: pw.BoxDecoration(
                  color: PdfColors.white,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Image(logo, height: 26, fit: pw.BoxFit.contain),
              ),
              pw.SizedBox(width: 12),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Optsam Fundus',
                    style: pw.TextStyle(
                      fontSize: 17,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    t('Screening receipt'),
                    style: const pw.TextStyle(
                      fontSize: 9,
                      color: PdfColor(0.72, 0.8, 0.96),
                    ),
                  ),
                ],
              ),
              pw.Spacer(),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(
                    t('Receipt No.'),
                    style: const pw.TextStyle(
                      fontSize: 8,
                      color: PdfColor(0.72, 0.8, 0.96),
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    patient.id,
                    style: pw.TextStyle(
                      fontSize: 11.5,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 14),

        // Clinic and patient details.
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: card(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    sectionTitle(t('Clinic')),
                    pw.Text(
                      store.clinicName,
                      style: pw.TextStyle(
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    pw.SizedBox(height: 2),
                    pw.Text(
                      store.clinicPlace,
                      style: pw.TextStyle(fontSize: 9, color: muted),
                    ),
                    pw.SizedBox(height: 6),
                    pw.Text(
                      '${t('Screened by')}: ${store.doctorName}',
                      style: pw.TextStyle(fontSize: 9, color: ink),
                    ),
                  ],
                ),
              ),
            ),
            pw.SizedBox(width: 10),
            pw.Expanded(
              child: card(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    sectionTitle(t('Patient')),
                    labelValue(t('Full name'), patient.name),
                    labelValue(
                      t('Age / Sex'),
                      '${patient.age} / ${t(patient.sex)}',
                    ),
                    labelValue(
                      t('Date / Time'),
                      '${patient.dateLabel} - ${patient.timeLabel}',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 10),

        // Screening meta.
        card(
          child: pw.Row(
            children: [
              pw.Expanded(
                child: labelValue(t('Eye'), eye.label),
              ),
              pw.Expanded(
                child: labelValue(t('Patient ID'), patient.id),
              ),
              pw.Expanded(
                child: labelValue(t('Diabetes'), historyText),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 10),

        // Result banner.
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            color: gradeBg,
            borderRadius: pw.BorderRadius.circular(10),
            border: pw.Border.all(color: gradeColor, width: 0.9),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      t('Grade').toUpperCase(),
                      style: pw.TextStyle(
                        fontSize: 8.5,
                        letterSpacing: 1.1,
                        fontWeight: pw.FontWeight.bold,
                        color: gradeColor,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      patient.grade.label,
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      t(detail.description),
                      style: pw.TextStyle(fontSize: 8.5, color: muted),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(width: 14),
              pw.Column(
                children: [
                  pw.Text(
                    '${detail.confidence}%',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: gradeColor,
                    ),
                  ),
                  pw.Text(
                    t('Confidence'),
                    style: pw.TextStyle(fontSize: 8, color: muted),
                  ),
                  if (quality != null) ...[
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '${t('Quality')}: $quality%',
                      style: pw.TextStyle(fontSize: 8, color: muted),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 10),

        // Findings.
        card(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              sectionTitle(t('Findings')),
              for (var i = 0; i < detail.findings.length; i++) ...[
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 4),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          t(detail.findings[i].name),
                          style: pw.TextStyle(fontSize: 9.5, color: ink),
                        ),
                      ),
                      pw.Text(
                        t(detail.findings[i].state),
                        style: pw.TextStyle(
                          fontSize: 8.5,
                          fontWeight: pw.FontWeight.bold,
                          color: detail.findings[i].flagged
                              ? PdfColor.fromHex('#B76A00')
                              : PdfColor.fromHex('#1F9D61'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (i < detail.findings.length - 1)
                  pw.Divider(height: 1, thickness: 0.5, color: border),
              ],
            ],
          ),
        ),
        pw.SizedBox(height: 10),

        // Referral advice.
        card(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              sectionTitle(t('Referral')),
              pw.Text(
                t(detail.referralTitle),
                style: pw.TextStyle(
                  fontSize: 12.5,
                  fontWeight: pw.FontWeight.bold,
                  color: navy,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                t(detail.referralBody),
                style: pw.TextStyle(fontSize: 9, color: muted, lineSpacing: 1.6),
              ),
              pw.SizedBox(height: 6),
              for (final step in detail.referralSteps)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 2),
                  child: pw.Text(
                    '- ${t(step)}',
                    style: pw.TextStyle(fontSize: 9, color: ink),
                  ),
                ),
            ],
          ),
        ),
        pw.SizedBox(height: 14),

        // Signatures.
        pw.Row(
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(height: 0.8, color: muted),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    t('Clinician signature'),
                    style: pw.TextStyle(fontSize: 8.5, color: muted),
                  ),
                ],
              ),
            ),
            pw.SizedBox(width: 30),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Container(height: 0.8, color: muted),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    t('Patient signature'),
                    style: pw.TextStyle(fontSize: 8.5, color: muted),
                  ),
                ],
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 16),

        // Footer.
        pw.Container(
          padding: const pw.EdgeInsets.only(top: 8),
          decoration: pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: border, width: 0.8)),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                t(
                  'Optsam Fundus is a screening aid, not a diagnosis. A qualified clinician makes the final decision.',
                ),
                style: pw.TextStyle(fontSize: 7.5, color: muted),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                t(
                  'Demo grading output. The AI model is not connected yet, so this grade is sample data and not a real clinical result.',
                ),
                style: pw.TextStyle(fontSize: 7.5, color: muted),
              ),
              pw.SizedBox(height: 6),
              pw.Row(
                children: [
                  pw.Text(
                    t('Issued by Optsam Fundus - non-profit eye screening'),
                    style: pw.TextStyle(
                      fontSize: 7.5,
                      fontWeight: pw.FontWeight.bold,
                      color: primary,
                    ),
                  ),
                  pw.Spacer(),
                  pw.Text(
                    patient.id,
                    style: pw.TextStyle(fontSize: 7.5, color: muted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );

  return doc.save();
}

/// Builds the receipt PDF and writes it to a temporary file for sharing.
Future<File> buildPatientReceiptPdf({
  required Patient patient,
  required EyeSide eye,
  int? quality,
}) async {
  final bytes = await buildPatientReceiptPdfBytes(
    patient: patient,
    eye: eye,
    quality: quality,
  );
  final dir = await getTemporaryDirectory();
  final safeId = patient.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  final file = File('${dir.path}/Optsam_Fundus_$safeId.pdf');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}
