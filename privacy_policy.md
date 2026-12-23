# Privacy Policy - Optsam Fundus

## Effective Date: December 2026

## 1. Introduction
Optsam Fundus is a retinal screening aid application developed to help eye clinic staff screen for diabetic retinopathy. This privacy policy explains how we collect, use, and protect user and patient data.

## 2. Data We Collect

### 2.1 Patient Data
- Name, age, sex/ gender
- Patient ID number
- Eye examined (OD/OS)
- Diabetes history duration
- Screening images (fundus photographs)
- Grading results (DR classification: No DR, Mild, Moderate, Severe, PDR)
- Referral status
- Clinic affiliation

### 2.2 User/ Clinician Data
- Name and contact information
- Professional license number
- Clinic name and location
- Login credentials (email/password)

### 2.3 Technical Data
- Device type and operating system
- App version number
- Usage timestamps and frequency
- IP address (for server logs only)

## 3. How We Use Your Data

### 3.1 Patient Screening
- Store screening results in secure Firestore database
- Calculate AI grading results (when Vercel AI model deployed)
- Track patient progress over time
- Generate PDF receipts for patient records

### 3.2 Clinical Operations
- Enable referral workflow to retina clinics
- Maintain clinic-level patient records
- Support clinic admin functions (add/remove clinics)
- Provide analytics on screening volumes (aggregated, anonymized)

### 3.3 App Improvement
- Fix bugs and improve app performance
- Evaluate AI model accuracy
- Plan new features based on usage patterns

## 4. Data Storage and Security

### 4.1 Firestore Database
- All clinical data stored in Firebase Firestore
- Data hosted on Google Cloud servers in region: us-central1
- Each clinic records tagged with clinicID
- Admin users (galaxymushi@gmail.com) have elevated access

### 4.2 Image Storage
- Fundus photographs stored temporarily on device
- PDF receipts generated locally then shared
- No permanent image storage without explicit user consent

### 4.3 Security Measures
- Firebase Authentication with email/password
- No Google sign-in or third-party auth
- Data encrypted in transit (HTTPS)
- No data sold to third parties

## 5. Data Retention

- Patient records retained while clinic subscribes to Optsam Fundus
- Clinic admin can delete clinics (which deletes all patient records)
- Screening history kept per patient for longitudinal tracking
- Anonymous analytics retained for app improvement purposes

## 6. User Rights

### 6.1 Tanzanian Data Protection Act (2022)
As required under Tanzania's Data Protection Act [No. 24 of 2022], users have the right to:

- **Access**: Request a copy of their patient data
- **Correction**: Request inaccurate data be corrected
- **Deletion**: Request their data be deleted (clinics can delete via admin)
- **Portability**: Request data be transferred to another system
- **Objection**: Object to specific data processing activities

### 6.2 How to Exercise Rights
- Contact: galaxymushi@gmail.com
- Through app: Admin screen → Delete clinic option
- Data export: PDF receipts contain patient data

## 7. Third-Party Services

### 7.1 Firebase
- Authentication: email/password only
- Firestore: clinical data storage
- Analytics: aggregated usage metrics (opt-out available in settings)

### 7.2 Share Plus
- Used for sharing PDF receipts
- No data stored by Share Plus SDK

### 7.3 TensorFlow Lite / Vercel AI
- Model processing on device or via API
- No patient images stored by AI providers
- Falls back to demo data if endpoint unavailable

## 8. Children's Data
- Optsam Fundus not intended for users under 18
- No knowling collection of data from children

## 9. Changes to This Policy
- Privacy policy updated when major features added
- Users notified via app on next login
- Material changes require admin consent

## 10. Contact
- **Data Protection Officer**: galaxymushi@gmail.com
- **App**: Optsam Fundus, com.optsam.fundus
- **Version**: 0.4.0

---
*This policy complies with Tanzania Data Protection Act No. 24 of 2022 and aligns with Firebase/Firestore terms of service.*