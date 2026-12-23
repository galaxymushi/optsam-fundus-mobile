import 'app_state.dart';

/// Looks up the Kiswahili text for an English key.
/// Returns the English text when the app language is English or when
/// no translation exists yet.
String t(String en) {
  if (appLanguage.value == 0) return en;
  return swahili[en] ?? en;
}

/// English -> Kiswahili dictionary for every visible string in the app.
const Map<String, String> swahili = {
  // Shared / data values
  'Female': 'Mwanamke',
  'Male': 'Mwanaume',
  'Other': 'Nyingine',
  'None': 'Hakuna',
  'Known diabetes': 'Kisukari kinachojulikana',
  'Unknown': 'Haijulikani',
  'Yesterday': 'Jana',
  'Monday': 'Jumatatu',
  'Tuesday': 'Jumanne',
  'Wednesday': 'Jumatano',
  'Thursday': 'Alhamisi',
  'Friday': 'Ijumaa',
  'Saturday': 'Jumamosi',
  'Sunday': 'Jumapili',
  'Right eye (OD)': 'Jicho la kulia (OD)',
  'Left eye (OS)': 'Jicho la kushoto (OS)',
  'No DR': 'Hakuna DR',
  'Mild NPDR': 'Kidogo NPDR',
  'Moderate NPDR': 'Wastani NPDR',
  'Severe NPDR': 'Kali NPDR',
  'Mild': 'Kidogo',
  'Moderate': 'Wastani',
  'Severe': 'Kali',
  'Low': 'Chini',
  'High': 'Juu',
  'Present': 'Vipo',
  'Not seen': 'Havionekani',

  // Tabs and app bar
  'Home': 'Nyumbani',
  'Screen': 'Chunguza',
  'Patients': 'Wagonjwa',
  'Settings': 'Mipangilio',
  'New screening': 'Uchunguzi mpya',
  'Patient, image, review': 'Mgonjwa, picha, ukaguzi',
  'Clinic records': 'Kumbukumbu za kliniki',
  'Clinic, language, model': 'Kliniki, lugha, modeli',
  'Search patients': 'Tafuta wagonjwa',
  'Pending referrals': 'Rufaa zinazosubiri',
  'Find a patient': 'Tafuta mgonjwa',
  'Search name or patient ID…': 'Tafuta jina au kitambulisho cha mgonjwa…',
  'No patient matches that search.': 'Hakuna mgonjwa anayelingana na utafutaji huo.',
  'All referrals are sent.': 'Rufaa zote zimetumwa.',
  'Nothing pending right now.': 'Hakuna kinachosubiri kwa sasa.',
  'still need a referral.': 'bado wanahitaji rufaa.',
  'still need a referral.~~one': 'bado anahitaji rufaa.',

  // Welcome
  'Eye screening companion': 'Msaidizi wa uchunguzi wa macho',
  'Welcome to\nOptsam Fundus': 'Karibu\nOptsam Fundus',
  'Screen, grade and refer retinal images with confidence. Built for clinics in the field.':
      'Piga picha, pima na peleka picha za retina kwa uhakika. Imeundwa kwa kliniki za nyanjani.',
  'Guided screening': 'Uchunguzi wa mwongozo',
  'Capture or load a fundus image with a clear quality check.':
      'Piga au pakia picha ya fundus na ukaguzi wa ubora ulio wazi.',
  'Instant grading': 'Upimaji wa haraka',
  'See the DR grade, confidence and findings in seconds.':
      'Ona kiwango cha DR, uhakika na matokeo kwa sekunde chache.',
  'Patient records': 'Kumbukumbu za wagonjwa',
  'Keep every screening with the person it belongs to.':
      'Hifadhi kila uchunguzi pamoja na mtu wake.',
  'Language': 'Lugha',
  'Choose English or Kiswahili': 'Chagua Kiingereza au Kiswahili',
  'Get started': 'Anza sasa',
  'Demo data · No sign-in needed': 'Data ya mfano · Hakuna kuingia kwenye akaunti',
  'Language set to English': 'Lugha imewekwa Kiingereza',
  'Language set to Kiswahili': 'Lugha imewekwa Kiswahili',

  // Home
  'Good morning': 'Habari za asubuhi',
  'Good afternoon': 'Habari za mchana',
  'Good evening': 'Habari za jioni',
  'Today at a glance': 'Leo kwa muhtasari',
  'Screening overview': 'Muhtasari wa uchunguzi',
  'Capture, grade and refer retinal images. Every result stays attached to the patient record.':
      'Piga, pima na peleka picha za retina. Kila matokeo huambatanishwa na kumbukumbu ya mgonjwa.',
  'Screenings today': 'Uchunguzi wa leo',
  'Saved on this device': 'Yamehifadhiwa kwenye kifaa hiki',
  'Referrals pending': 'Rufaa zinazosubiri',
  'All referrals are sent': 'Rufaa zote zimetumwa',
  'Open the bell to review them': 'Fungua kengele kuzikagua',
  'Patients on record': 'Wagonjwa kwenye kumbukumbu',
  'Stored on this phone': 'Yamehifadhiwa kwenye simu hii',
  'Start a screening in under two minutes': 'Anzisha uchunguzi ndani ya dakika mbili',
  'Capture with the camera or upload a fundus photo, then review the findings and decide on referral.':
      'Piga kwa kamera au pakia picha ya fundus, kisha kagua matokeo na uamue kuhusu rufaa.',
  'Open the camera': 'Fungua kamera',
  'Recent screenings': 'Uchunguzi wa hivi karibuni',
  'View all': 'Ona zote',
  'Needs attention': 'Zinazohitaji uangalizi',
  'No urgent cases. All high-grade patients are referred.':
      'Hakuna kesi za dharura. Wagonjwa wote wenye kiwango cha juu wametumwa kwa rufaa.',
  'Open result': 'Fungua matokeo',
  'referral sent': 'rufaa imetumwa',
  'needs referral': 'inahitaji rufaa',
  'Screenings this week': 'Uchunguzi wa wiki hii',
  'Capture tip': 'Kidokezo cha kupiga picha',
  'Dilate before you shoot': 'Panua mboni kabla ya kupiga picha',
  'Dilated pupils give the camera a wider view of the retina and cut down on grading uncertainty - especially with cataracts or small pupils.':
      'Mboni zilizopanuliwa humpa kamera mwonekano pana zaidi wa retina na hupunguza shaka wakati wa upimaji - hasa kwa upara au mboni ndogo.',

  // Screening
  'Step 1 of 3': 'Hatua 1 kati ya 3',
  'Confirm who you are screening, then capture or upload the fundus image.':
      'Thibitisha unayemchunguza, kisha piga au pakia picha ya fundus.',
  'Patient': 'Mgonjwa',
  'Image': 'Picha',
  'Review': 'Kagua',
  'Patient details': 'Taarifa za mgonjwa',
  'Saved to the clinic record': 'Huhifadhiwa kwenye kumbukumbu ya kliniki',
  'Full name': 'Jina kamili',
  'Patient full name': 'Jina kamili la mgonjwa',
  'Enter the patient name': 'Weka jina la mgonjwa',
  'Age': 'Umri',
  'Enter a valid age': 'Weka umri sahihi',
  'Sex': 'Jinsia',
  'Patient ID': 'Kitambulisho cha mgonjwa',
  'Diabetes history': 'Historia ya kisukari',
  'Fundus image': 'Picha ya fundus',
  'Sample image · capture or upload a real photo':
      'Picha ya mfano · piga au pakia picha halisi',
  'Photo captured · ready for review': 'Picha imepigwa · tayari kwa ukaguzi',
  'Image quality': 'Ubora wa picha',
  'Good': 'Nzuri',
  'Fair': 'Wastani',
  'Sample image in use. Capture or upload to screen a real photo.':
      'Picha ya mfano inatumika. Piga au pakia ili kuchunguza picha halisi.',
  'Quality score is a simple resolution check until the model is connected.':
      'Alama ya ubora ni ukaguzi rahisi wa azimio hadi modeli iunganishwe.',
  'Analyzing image…': 'Inachambua picha…',
  'Analyze image': 'Chambua picha',
  'Demo grading · model not connected yet':
      'Upimaji wa mfano · modeli haijaunganishwa bado',
  'Checking image quality…': 'Inakagua ubora wa picha…',
  'Running the grading model…': 'Inaendesha modeli ya upimaji…',
  'Preparing findings…': 'Inaandaa matokeo…',
  'Photo captured': 'Picha imepigwa',
  'Sample image': 'Picha ya mfano',
  'Retake': 'Piga tena',
  'Capture': 'Piga',
  'Upload': 'Pakia',
  'Sample': 'Mfano',
  'Optsam Fundus is a screening aid, not a diagnosis. A qualified clinician makes the final decision.':
      'Optsam Fundus ni msaidizi wa uchunguzi, si utambuzi. Mtaalamu mwenye sifa hufanya uamuzi wa mwisho.',
  'Could not open the camera. Check the camera permission, or use Upload.':
      'Imeshindikana kufungua kamera. Kagua ruhusa ya kamera, au tumia Pakia.',
  'Could not open the gallery. Check the photo permission, or use Capture.':
      'Imeshindikana kufungua picha. Kagua ruhusa ya picha, au tumia Piga.',

  // Result
  'Completed': 'Imekamilika',
  'Diabetes': 'Kisukari',
  'yrs': 'miaka',
  'Eye': 'Jicho',
  'Date': 'Tarehe',
  'Grade': 'Kiwango',
  'Confidence': 'Uhakika',
  'Screening result': 'Matokeo ya uchunguzi',
  'AI-assisted grading · review before referral':
      'Upimaji kwa msaada wa AI · kagua kabla ya rufaa',
  'Step 3 of 3 · Review': 'Hatua 3 kati ya 3 · Kagua',
  'AI-assisted grading. Review the findings before you decide on referral.':
      'Upimaji kwa msaada wa AI. Kagua matokeo kabla ya kuamua kuhusu rufaa.',
  'Demo grading output. The AI model is not connected yet, so this grade is sample data and not a real clinical result.':
      'Matokeo ya upimaji wa mfano. Modeli ya AI haijaunganishwa bado, hivyo kiwango hiki ni data ya mfano na si matokeo halisi ya kliniki.',
  'DIABETIC RETINOPATHY GRADE': 'KIWANGO CHA RETINOPATHY YA KISUKARI',
  'Findings': 'Matokeo',
  'CONFIDENCE': 'UHAKIKA',
  'Model': 'Modeli',
  'Not connected · demo grading': 'Haijaunganishwa · upimaji wa mfano',
  'Screened by': 'Alichunguza',
  'Referral': 'Rufaa',
  'Sent to retina clinic': 'Imetumwa kwa kliniki ya retina',
  'Pending': 'Inasubiri',
  'Not needed': 'Haihitajiki',
  'Save & finish': 'Hifadhi na maliza',
  'Refer patient': 'Peleka mgonjwa kwa rufaa',
  'Referral sent': 'Rufaa imetumwa',
  'Copy': 'Nakili',
  'Share': 'Shiriki',
  'Back': 'Rudi',
  'Screening saved to the clinic record':
      'Uchunguzi umehifadhiwa kwenye kumbukumbu ya kliniki',
  'Referral already marked as sent': 'Rufaa tayari imewekwa kama imetumwa',
  'Referral marked as sent to the retina clinic':
      'Rufaa imewekwa kama imetumwa kwa kliniki ya retina',
  'Could not open the share sheet': 'Imeshindikana kufungua dirisha la kushiriki',
  'Report copied to clipboard': 'Ripoti imenakiliwa',
  'Model confidence': 'Uhakika wa modeli',
  'Optsam Fundus report': 'Ripoti ya Optsam Fundus',
  'Signs': 'Dalili',

  // Grades: titles and descriptions
  'Proliferative': 'Proliferative',
  'More than mild, less than severe. Microaneurysms, dot hemorrhages and hard exudates are visible. Refer for a full ophthalmology review.':
      'Zaidi ya kidogo, chini ya kali. Microaneurysms, damu kwenye retina na exudates ngumu vinaonekana. Peleka kwa ukaguzi kamili wa ophthalmologist.',
  'Only microaneurysms are visible. No hard exudates, hemorrhages or neovascularization. Control blood sugar and review at the next visit.':
      'Microaneurysms tu vinaonekana. Hakuna exudates ngumu, damu wala mishipa mipya. Dhibiti sukari ya damu na ukaguliwe tena kwenye ziara ijayo.',
  'Extensive dot and blot hemorrhages, venous beading and hard exudates are visible. High risk of progression to PDR. Refer now.':
      'Damu nyingi kwenye retina, venous beading na exudates ngumu vinaonekana. Hatari kubwa ya kuwa PDR. Peleka sasa.',
  'New vessels and pre-retinal hemorrhage are visible. This is sight-threatening and needs same-day ophthalmology care.':
      'Mishipa mipya ya damu na damu mbele ya retina vinaonekana. Hali hii inatishia kuona na inahitaji huduma ya ophthalmologist siku hiyo hiyo.',
  'No signs of diabetic retinopathy are visible in this image. Keep the patient on the routine annual screening pathway.':
      'Hakuna dalili za retinopathy ya kisukari kwenye picha hii. Endelea kumchunguza mgonjwa kila mwaka.',

  // Finding names
  'Microaneurysms': 'Microaneurysms',
  'Dot and blot hemorrhages': 'Damu kwenye retina (dot/blot)',
  'Hard exudates': 'Exudates ngumu',
  'Neovascularization': 'Mishipa mipya ya damu',
  'Macular edema suspicion': 'Shaka ya uvimbe wa macula',
  'Venous beading': 'Venous beading',
  'Pre-retinal hemorrhage': 'Damu mbele ya retina',

  // Referral guidance
  'Referral recommended': 'Rufaa inashauriwa',
  'Refer within 4 weeks': 'Peleka ndani ya wiki 4',
  'Moderate NPDR with exudates near the macula warrants an ophthalmologist review and, if available, an OCT.':
      'NPDR ya wastani yenye exudates karibu na macula inahitaji ukaguzi wa ophthalmologist na, ikiwa inapatikana, OCT.',
  'Book retina clinic appointment': 'Panga miadi ya kliniki ya retina',
  'Check blood pressure and HbA1c': 'Pima shinikizo la damu na HbA1c',
  'Repeat screening in 6 months if stable':
      'Rudia uchunguzi baada ya miezi 6 ikiwa hali ni tulivu',
  'Referral advised': 'Rufaa inashauriwa',
  'Refer within 12 months': 'Peleka ndani ya miezi 12',
  'Mild NPDR rarely needs urgent care. Book a routine ophthalmology review and tighten metabolic control.':
      'NPDR ya kidogo mara chache huhitaji huduma ya haraka. Panga ukaguzi wa kawaida wa ophthalmologist na udhibiti sukari vizuri.',
  'Book routine retina review': 'Panga ukaguzi wa kawaida wa retina',
  'Repeat screening in 12 months': 'Rudia uchunguzi baada ya miezi 12',
  'Urgent referral': 'Rufaa ya dharura',
  'Refer within 1 week': 'Peleka ndani ya wiki 1',
  'Severe NPDR carries a high risk of vision loss. An ophthalmologist should review the eye and decide on laser or anti-VEGF treatment.':
      'NPDR kali ina hatari kubwa ya kupoteza uwezo wa kuona. Ophthalmologist akague jicho na kuamua kuhusu matibabu ya laser au anti-VEGF.',
  'Book urgent retina clinic appointment':
      'Panga miadi ya haraka ya kliniki ya retina',
  'Check blood pressure, HbA1c and lipids':
      'Pima shinikizo la damu, HbA1c na lipids',
  'Repeat screening in 3 to 6 months':
      'Rudia uchunguzi baada ya miezi 3 hadi 6',
  'Emergency referral': 'Rufaa ya dharura',
  'Refer today': 'Peleka leo',
  'Proliferative diabetic retinopathy can bleed or detach the retina at any time. Send the patient to the retina clinic on the same day.':
      'Retinopathy ya kisukari ya proliferative inaweza kuvuja damu au kutoa retina wakati wowote. Mpeleke mgonjwa kliniki ya retina siku hiyo hiyo.',
  'Send to retina clinic today': 'Mpeleke kliniki ya retina leo',
  'Start treatment planning with the ophthalmologist':
      'Anzisha mipango ya matibabu na ophthalmologist',
  'No referral needed': 'Hakuna rufaa inayohitajika',
  'Screen again in 12 months': 'Chunguza tena baada ya miezi 12',
  'No diabetic retinopathy was found. Advise the patient to keep blood sugar and blood pressure under control and return for annual screening.':
      'Hakuna retinopathy ya kisukari iliyopatikana. Mshauri mgonjwa adhibiti sukari na shinikizo la damu na arudi kwa uchunguzi wa mwaka.',
  'Give routine eye-health advice': 'Toa ushauri wa kawaida wa afya ya macho',
  'Check blood pressure and HbA1c at the clinic':
      'Pima shinikizo la damu na HbA1c kliniki',

  // Patients screen
  'Records': 'Kumbukumbu',
  'Every screening, kept with the person it belongs to.':
      'Kila uchunguzi huhifadhiwa pamoja na mtu wake.',
  'Search patient or ID…': 'Tafuta mgonjwa au kitambulisho…',
  'Clear search': 'Futa utafutaji',
  'All': 'Wote',
  'Needs referral': 'Wanahitaji rufaa',
  'Normal': 'Kawaida',

  // Settings
  'Preferences': 'Mapendeleo',
  'Clinic profile, language and how the model is configured.':
      'Wasifu wa kliniki, lugha na jinsi modeli imewekwa.',
  'Clinic & app': 'Kliniki na programu',
  'Applies to this device': 'Inahusu kifaa hiki',
  'Edit': 'Badilisha',
  'English or Kiswahili · saved on this phone':
      'Kiingereza au Kiswahili · huhifadhiwa kwenye simu hii',
  'AI grading model not connected · results are demo grades':
      'Modeli ya upimaji wa AI haijaunganishwa · matokeo ni ya mfano',
  'Demo': 'Mfano',
  'Privacy': 'Faragha',
  'Records and images stay on this device':
      'Kumbukumbu na picha huhifadhiwa kwenye kifaa hiki',
  'Open': 'Fungua',
  'Offline mode': 'Hali ya nje ya mtandao',
  'Keep screening when the network drops; sync later':
      'Endelea kuchunguza mtandao ukikatika; sawazisha baadaye',
  'On': 'Washa',
  'Off': 'Zima',
  'Offline mode is on': 'Hali ya nje ya mtandao imewashwa',
  'Offline mode is off': 'Hali ya nje ya mtandao imezimwa',
  'Clinic profile': 'Wasifu wa kliniki',
  'Clinic name': 'Jina la kliniki',
  'Location': 'Mahali',
  'Clinician name': 'Jina la mtaalamu',
  'Cancel': 'Ghairi',
  'Save': 'Hifadhi',
  'Close': 'Funga',
  'Clinic profile saved': 'Wasifu wa kliniki umehifadhiwa',
  'Patient records and clinic details are saved to your clinic\'s private space in Firebase Firestore. Only your approved clinic can read them. Captured images stay on this phone.\n\nWhen the AI model is connected later, images will be sent only for grading and will not be kept on the server.\n\nYou can remove saved records by clearing the app storage in Android settings.':
      'Kumbukumbu za wagonjwa na taarifa za kliniki huhifadhiwa katika nafasi ya siri ya kliniki yako kwenye Firebase Firestore. Kliniki yako pekee iliyoidhinishwa inaweza kuzisoma. Picha zilizopigwa hubaki kwenye simu hii.\n\nModeli ya AI ikiunganishwa baadaye, picha zitatumwa kwa ajili ya upimaji tu na hazitahifadhiwa kwenye seva.\n\nUnaweza kufuta kumbukumbu zilizohifadhiwa kwa kufuta kumbukumbu za programu kwenye mipangilio ya Android.',
  'Retinal screening for eye clinics: capture a fundus image, grade diabetic retinopathy, and refer the people who need care - including where connectivity is thin.':
      'Uchunguzi wa retina kwa kliniki za macho: piga picha ya fundus, pima retinopathy ya kisukari, na peleka watu wanaohitaji huduma - hata mahali mtandao ni hafifu.',
  "Screening aid only. Not a substitute for a clinician's examination or diagnosis.":
      'Msaidizi wa uchunguzi tu. Si mbadala wa ukaguzi au utambuzi wa mtaalamu.',

  // Sign in and account
  'Sign in': 'Ingia',
  'Create account': 'Fungua akaunti',
  'Welcome back': 'Karibu tena',
  'Create your account': 'Fungua akaunti yako',
  'Sign in to sync your clinic records.':
      'Ingia ili kusawazisha kumbukumbu za kliniki yako.',
  'Sign in to sync your clinic records':
      'Ingia ili kusawazisha kumbukumbu za kliniki',
  'Email': 'Barua pepe',
  'Password': 'Nenosiri',
  'Forgot password?': 'Umesahau nenosiri?',
  'Show password': 'Onyesha nenosiri',
  'Hide password': 'Ficha nenosiri',
  'Enter your email': 'Weka barua pepe yako',
  'Enter a valid email address': 'Weka barua pepe sahihi',
  'Enter your password': 'Weka nenosiri lako',
  'Password must be at least 6 characters':
      'Nenosiri lihitaji angalau herufi 6',
  'That email address is not valid.': 'Barua pepe hiyo si sahihi.',
  'Wrong email or password.': 'Barua pepe au nenosiri si sahihi.',
  'This email is already registered. Sign in instead.':
      'Barua pepe hii imesajiliwa tayari. Ingia badala yake.',
  'Use at least 6 characters for the password.':
      'Tumia angalau herufi 6 kwa nenosiri.',
  'Too many attempts. Wait a minute and try again.':
      'Majaribio mengi mno. Subiri dakika moja kisha ujaribu tena.',
  'No internet connection.': 'Hakuna mtandao.',
  'Email sign-in is not enabled for this project.':
      'Kuingia kwa barua pepe hakujawashwa kwenye mradi huu.',
  'Sign-in failed. Try again.': 'Kuingia kumeshindikana. Jaribu tena.',
  'Password reset link sent to your email.':
      'Kiungo cha kubadilisha nenosiri kimetumwa kwenye barua pepe yako.',
  'Your records sync to your account.':
      'Kumbukumbu zako zinasawazishwa na akaunti yako.',
  'Account': 'Akaunti',
  'Signed in as': 'Umeingia kama',
  'Records sync to Firebase Firestore':
      'Kumbukumbu zinasawazishwa na Firebase Firestore',
  'Sign out': 'Toka',
  'Sign out of this account?': 'Toka kwenye akaunti hii?',
  'Your records stay safe in your account.':
      'Kumbukumbu zako zinabaki salama kwenye akaunti yako.',
  'Use another account on this phone':
      'Tumia akaunti nyingine kwenye simu hii',
  'Synced to your account': 'Inasawazishwa na akaunti yako',
  'Records sync to your account; images stay on this phone':
      'Kumbukumbu zinasawazishwa na akaunti yako; picha hubaki kwenye simu hii',
  'Terms of service': 'Masharti ya matumizi',
  'Screening aid only; not a medical diagnosis':
      'Msaada wa uchunguzi tu; si uchunguzi wa daktari',
  "Optsam Fundus is a screening aid for eye clinics. It is not a substitute for a clinician's examination or diagnosis.\n\nResults shown while the AI model is not connected are demo grades only.\n\nYou are responsible for patient consent and for the accuracy of entered clinic details.\n\nEach clinic must be approved by Optsam before use. Clinic records are stored in a private space for that clinic. Images stay on this phone.\n\nBy using the app you agree to these terms.":
      "Optsam Fundus ni msaada wa uchunguzi kwa kliniki za macho. Si mbadala wa ukaguzi au utambuzi wa mtaalamu.\n\nMatokeo yanayoonyeshwa modeli ya AI haijaunganishwa ni ya mfano tu.\n\nWewe unawajibika kwa kibali cha mgonjwa na usahihi wa maelezo ya kliniki.\n\nKila kliniki lazima iidhinishwe na Optsam kabla ya kutumia. Kumbukumbu za kliniki huhifadhiwa katika nafasi ya siri ya kliniki hiyo. Picha hubaki kwenye simu hii.\n\nKwa kutumia app hii unakubali masharti haya.",

  // Clinic access and approval
  'Clinic access': 'Ufikiaji wa kliniki',
  'Approved by Optsam - private to this clinic':
      'Imeidhinishwa na Optsam - ni ya siri kwa kliniki hii',
  'Request clinic access': 'Omba ufikiaji wa kliniki',
  'Optsam approves every clinic before it can use the app. Each clinic gets its own private records.':
      'Optsam huidhinisha kila kliniki kabla ya kutumia app. Kila kliniki ina kumbukumbu zake za siri.',
  'Non-profit eye screening programme':
      'Programu isiyo ya faida ya uchunguzi wa macho',
  'For example: Mwanza Eye Clinic': 'Mfano: Kliniki ya Macho Mwanza',
  'Town or region': 'Mji au mkoa',
  'For example: Dr. Amina H. Salum': 'Mfano: Dk. Amina H. Salum',
  'Enter the clinic name': 'Weka jina la kliniki',
  'Enter the clinic location': 'Weka mahali kliniki ilipo',
  'Enter the clinician name': 'Weka jina la mtaalamu',
  'Send request': 'Tuma ombi',
  'Could not send the request. Check your internet connection.':
      'Imeshindikana kutuma ombi. Angalia mtandao wako.',
  'Waiting for Optsam approval': 'Inasubiri idhini ya Optsam',
  'Your request was sent to Optsam. This screen opens the app automatically after approval.':
      'Ombi lako limetumwa kwa Optsam. Skrini hii itafungua app yenyewe baada ya idhini.',
  'Private records for this clinic only':
      'Kumbukumbu za siri za kliniki hii pekee',
  'Only Optsam can approve a clinic. When it is approved, your clinic records and profile open here.':
      'Optsam pekee inaweza kuidhinisha kliniki. Ikishaidhinishwa, kumbukumbu na wasifu wa kliniki yako hufunguka hapa.',
  'Could not load clinic access': 'Imeshindikana kupata hali ya ufikiaji',
  'Check your internet connection and try again.':
      'Angalia mtandao wako na ujaribu tena.',
  'Sign in to request clinic access. Every clinic is approved by Optsam before use.':
      'Ingia ili kuomba ufikiaji wa kliniki. Kila kliniki huidhinishwa na Optsam kabla ya kutumia.',
  'Each clinic has private records. Only Optsam can approve a clinic.':
      'Kila kliniki ina kumbukumbu za siri. Optsam pekee inaweza kuidhinisha kliniki.',

  // Consent and PDF receipt
  'Patient consent & permission': 'Kibali cha mgonjwa na ruhusa',
  'I confirm the patient agreed to fundus photography and to saving this screening record at this clinic. Optsam Fundus is a screening aid, not a diagnosis.':
      'Nathibitisha kuwa mgonjwa alikubali kupigwa picha ya fundus na kuhifadhi kumbukumbu hii ya uchunguzi kwenye kliniki hii. Optsam Fundus ni msaada wa uchunguzi, si utambuzi.',
  'Confirm patient consent first': 'Thibitisha kibali cha mgonjwa kwanza',
  'Patient has given consent': 'Mgonjwa ametoa kibali',
  'Share PDF receipt': 'Shiriki risiti ya PDF',
  'Could not create the PDF receipt': 'Imeshindikana kutengeneza risiti ya PDF',
  'Screening receipt': 'Risiti ya uchunguzi',
  'Receipt No.': 'Namba ya risiti',
  'Clinic': 'Kliniki',
  'Age / Sex': 'Umri / Jinsia',
  'Date / Time': 'Tarehe / Saa',
  'Quality': 'Ubora',
  'Clinician signature': 'Sahihi ya mtaalamu',
  'Patient signature': 'Sahihi ya mgonjwa',
  'Issued by Optsam Fundus - non-profit eye screening':
      'Imetolewa na Optsam Fundus - uchunguzi wa macho usio wa faida',

  // Optsam admin
  'Optsam admin': 'Msimamizi wa Optsam',
  'Clinic requests': 'Maombi ya kliniki',
  'Review clinic requests. Approve or reject clinics, and manage Optsam admins.':
      'Kagua maombi ya kliniki. Idhinisha au kataa kliniki, na simamia wasimamizi wa Optsam.',
  'All clinics': 'Kliniki zote',
  'Approved': 'Imeidhinishwa',
  'Rejected': 'Imekataliwa',
  'Requested on': 'Imeombwa tarehe',
  'Approve': 'Idhinisha',
  'Reject': 'Kataa',
  'Try again': 'Jaribu tena',
  'Approve clinic?': 'Idhinisha kliniki?',
  'Approve this clinic? It will open the app and get its own private records.':
      'Idhinisha kliniki hii? Itafungua app na kupata kumbukumbu zake za siri.',
  'Reject clinic?': 'Kataa kliniki?',
  'Reject this clinic? The clinic will not be able to use the app.':
      'Kataa kliniki hii? Kliniki haitaweza kutumia app.',
  'Clinic approved': 'Kliniki imeidhinishwa',
  'Clinic rejected': 'Kliniki imekataliwa',
  'Could not update the clinic. Try again.':
      'Imeshindikana kubadilisha kliniki. Jaribu tena.',
  'No clinic requests yet.': 'Bado hakuna maombi ya kliniki.',
  'No pending clinic requests.': 'Hakuna maombi ya kliniki yanayosubiri.',
  'No approved clinics yet.': 'Bado hakuna kliniki zilizoidhinishwa.',
  'No rejected clinics yet.': 'Bado hakuna kliniki zilizokataliwa.',
  'Could not load clinics. Check your internet connection.':
      'Imeshindikana kupakia kliniki. Angalia mtandao wako.',
  'Admins': 'Wasimamizi',
  'Only Optsam admins can see clinic requests and manage admins.':
      'Wasimamizi wa Optsam pekee wanaweza kuona maombi ya kliniki na kusimamia wasimamizi.',
  'Add admin': 'Ongeza msimamizi',
  'User ID (UID)': 'Kitambulisho cha mtumiaji (UID)',
  'Enter the user ID (UID)': 'Weka kitambulisho cha mtumiaji (UID)',
  'UID must be at least 6 characters':
      'UID lazima iwe na angalau herufi 6',
  'You are already an admin.': 'Wewe tayari ni msimamizi.',
  'New admins must sign in once so Firebase creates their user ID. Copy the UID from Firebase Authentication, then paste it here.':
      'Msimamizi mpya lazima aingie angalau mara moja ili Firebase itengeneze kitambulisho chake. Nakili UID kutoka Firebase Authentication, kisha uibandike hapa.',
  'Add': 'Ongeza',
  'Admin added': 'Msimamizi ameongezwa',
  'Could not add admin. Check the UID and try again.':
      'Imeshindikana kuongeza msimamizi. Angalia UID na ujaribu tena.',
  'You': 'Wewe',
  'Remove': 'Ondoa',
  'Remove admin?': 'Ondoa msimamizi?',
  'Remove this admin? They will lose the Optsam admin screen.':
      'Ondoa msimamizi huyu? Hatapata skrini ya msimamizi wa Optsam.',
  'Admin removed': 'Msimamizi ameondolewa',
  'You cannot remove your own admin access.':
      'Huwezi kuondoa ufikiaji wako mwenyewe wa msimamizi.',
  'Could not remove the admin. Try again.':
      'Imeshindikana kumuondoa msimamizi. Jaribu tena.',
  'Remove clinic?': 'Ondoa kliniki?',
  'Clinic removed': 'Kliniki imeondolewa',
  'Could not remove the clinic. Try again.':
      'Imeshindikana kuondoa kliniki. Jaribu tena.',
  'This will delete all patient records for this clinic.':
      'Hii itaanza kujenga wakala kila kumbukumbu za wagonjwa kwa kliniki hii.',
  'Could not load admins. Check your internet connection.':
      'Imeshindikana kupakia wasimamizi. Angalia mtandao wako.',
  'No admins found.': 'Hakuna wasimamizi.',
  'Clinic records stay private to each clinic. Optsam admins cannot read patient records.':
      'Kumbukumbu za kliniki hubaki siri kwa kila kliniki. Wasimamizi wa Optsam hawawezi kusoma kumbukumbu za wagonjwa.',
  'Clinic request rejected': 'Ombi la kliniki limekataliwa',
  'Optsam did not approve this clinic. Contact Optsam if you think this is a mistake.':
      'Optsam haikuidhinisha kliniki hii. Wasiliana na Optsam kama unaona hii ni kosa.',
  'Your clinic cannot use the app until Optsam approves it.':
      'Kliniki yako haiwezi kutumia app hadi Optsam iidhinishe.',
};
