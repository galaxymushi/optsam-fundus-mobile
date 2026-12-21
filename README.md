# Optsam Fundus

Flutter Android app for eye clinics: screen, grade and refer retinal images. Built for the Optsam Fundus project.

## Status

Working app shell with demo AI grading. Camera capture, gallery upload, patient records and settings work for real. The AI grading model and the backend are not connected yet, so grading results are sample data. Do not use it for real diagnosis.

## What works

- Welcome: official logo, launch reveal, English / Kiswahili choice (saved), Get started. All screens switch language at once.
- Look: Clash Display headings with Inter body text, Material Symbols Rounded icons, scale + fade transitions and staggered entrance motion.
- Home: real counts from saved records, recent screenings, week chart, pending referrals, needs-attention card.
- Screen: patient form, eye choice, camera capture, gallery upload, real fundus photo preview (bundled sample from Wikimedia Commons), resolution-based quality score, analyze step. New records are saved on the phone.
- Result: fundus photo preview, grade, confidence donut, findings, referral advice. Save, mark referral sent, copy or share the report.
- Patients: search, All / Needs referral / Normal filters, saved records.
- Settings: edit clinic profile, language, privacy info, offline mode. All saved on the phone.
- Search icon: find any patient and open the result. Bell icon: pending referrals.

## Not connected yet

- AI grading model (grades are demo output, chosen from the image bytes).
- Real fundus camera SDK and server sync.

## Build

```bash
flutter pub get
flutter run                 # needs a phone or emulator
flutter test
flutter build apk --release
```

Release builds use the debug signing key for now. A proper upload key is needed for the Play Store.

## Package

`com.optsam.fundus`
