# Optsam Fundus

Flutter Android app for eye clinics: screen, grade and refer retinal images. Built for the Optsam Fundus project.

## Status

UI prototype with demo data. The camera, the AI model and the backend are not connected yet. Do not use it for real diagnosis.

## Screens

- Welcome: official logo, launch reveal, English / Kiswahili choice, Get started.
- Home: greeting, clinic overview, recent screenings, needs-attention list.
- Screen: patient form, eye choice, capture stage, image quality, analyze step.
- Result: DR grade, confidence, findings, referral advice, actions.
- Patients: search and filters (All, Needs referral, Normal).
- Settings: clinic info, language toggle, model, privacy, offline mode.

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
