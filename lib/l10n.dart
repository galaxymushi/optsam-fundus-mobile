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
  'Patient records, captured images and clinic details stay on this phone. They are not sent to any server while the app works offline.\n\nWhen the AI model is connected later, images will be sent only for grading and will not be kept on the server.\n\nYou can remove all saved records by clearing the app storage in Android settings.':
      'Kumbukumbu za wagonjwa, picha zilizopigwa na taarifa za kliniki huhifadhiwa kwenye simu hii. Hazitumwi kwa seva yoyote wakati programu inafanya kazi nje ya mtandao.\n\nModeli ya AI ikiunganishwa baadaye, picha zitatumwa kwa ajili ya upimaji tu na hazitahifadhiwa kwenye seva.\n\nUnaweza kufuta kumbukumbu zote kwa kufuta kumbukumbu za programu kwenye mipangilio ya Android.',
  'Retinal screening for eye clinics: capture a fundus image, grade diabetic retinopathy, and refer the people who need care - including where connectivity is thin.':
      'Uchunguzi wa retina kwa kliniki za macho: piga picha ya fundus, pima retinopathy ya kisukari, na peleka watu wanaohitaji huduma - hata mahali mtandao ni hafifu.',
  "Screening aid only. Not a substitute for a clinician's examination or diagnosis.":
      'Msaidizi wa uchunguzi tu. Si mbadala wa ukaguzi au utambuzi wa mtaalamu.',
};
