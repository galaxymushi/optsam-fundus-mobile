import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n.dart';
import 'models.dart';

/// Holds clinic records, clinic profile and preferences.
/// Saves to the phone so new screenings survive an app restart.
class ClinicStore extends ChangeNotifier {
  ClinicStore._();

  static final ClinicStore instance = ClinicStore._();

  static const _patientsKey = 'clinic_patients_v1';
  static const _clinicKey = 'clinic_profile_v1';
  static const _offlineKey = 'clinic_offline_v1';

  List<Patient> _patients = List<Patient>.from(DemoData.patients);
  String _clinicName = DemoData.clinicName;
  String _clinicPlace = DemoData.clinicPlace;
  String _doctorName = DemoData.doctorName;
  bool _offline = false;
  bool _loaded = false;
  String? _clinicId;
  bool _syncing = false;

  List<Patient> get patients => List.unmodifiable(_patients);
  bool get syncing => _syncing;

  /// True when records are linked to an approved clinic in Firebase.
  bool get cloudEnabled => _clinicId != null;
  String? get clinicId => _clinicId;

  String get _patientsStoreKey =>
      _clinicId == null ? _patientsKey : '${_patientsKey}_$_clinicId';
  String get _clinicStoreKey =>
      _clinicId == null ? _clinicKey : '${_clinicKey}_$_clinicId';
  String get clinicName => _clinicName;
  String get clinicPlace => _clinicPlace;
  String get doctorName => _doctorName;
  bool get offline => _offline;
  bool get loaded => _loaded;

  /// Real date label shown in the app, for example "21 Dec 2026".
  String get todayLabel {
    final now = DateTime.now();
    return formatDate(now);
  }

  String get todayLongLabel {
    final now = DateTime.now();
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return '${t(days[now.weekday - 1])}, $todayLabel';
  }

  String get doctorShort {
    // "Dr. Amina H. Salum" -> "Dr. Amina"
    final parts = _doctorName.split(' ');
    if (parts.length >= 2) return '${parts[0]} ${parts[1]}';
    return _doctorName;
  }

  static String formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  Future<void> load() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawPatients = prefs.getString(_patientsStoreKey);
      if (rawPatients != null) {
        final list = jsonDecode(rawPatients) as List<dynamic>;
        _patients = list
            .map((e) => Patient.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final rawClinic = prefs.getString(_clinicStoreKey);
      if (rawClinic != null) {
        final map = jsonDecode(rawClinic) as Map<String, dynamic>;
        _clinicName = map['clinicName'] as String? ?? _clinicName;
        _clinicPlace = map['clinicPlace'] as String? ?? _clinicPlace;
        _doctorName = map['doctorName'] as String? ?? _doctorName;
      }
      _offline = prefs.getBool(_offlineKey) ?? false;
    } catch (_) {
      // Fresh install or bad data: keep the starting records.
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> _persistPatients() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _patientsStoreKey,
        jsonEncode(_patients.map((p) => p.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _persistClinic() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _clinicStoreKey,
        jsonEncode({
          'clinicName': _clinicName,
          'clinicPlace': _clinicPlace,
          'doctorName': _doctorName,
        }),
      );
    } catch (_) {}
  }

  /// Links the store to an approved clinic and loads its records.
  /// Each clinic has its own Firestore space: clinics/{clinicId}/patients.
  void attachClinic(String? clinicId) {
    if (_clinicId == clinicId) return;
    _clinicId = clinicId;
    _patients = clinicId == null
        ? List<Patient>.from(DemoData.patients)
        : <Patient>[];
    _clinicName = DemoData.clinicName;
    _clinicPlace = DemoData.clinicPlace;
    _doctorName = DemoData.doctorName;
    notifyListeners();
    if (clinicId != null) {
      _loadFromCloud(clinicId);
    }
  }

  CollectionReference<Map<String, dynamic>>? _patientsRef() {
    final clinicId = _clinicId;
    if (clinicId == null) return null;
    return FirebaseFirestore.instance
        .collection('clinics')
        .doc(clinicId)
        .collection('patients');
  }

  DocumentReference<Map<String, dynamic>>? _clinicRef() {
    final clinicId = _clinicId;
    if (clinicId == null) return null;
    return FirebaseFirestore.instance.collection('clinics').doc(clinicId);
  }

  Future<void> _loadFromCloud(String clinicId) async {
    // Show the cached copy first so the clinic can work offline.
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawPatients = prefs.getString(_patientsStoreKey);
      if (rawPatients != null) {
        final list = jsonDecode(rawPatients) as List<dynamic>;
        if (_clinicId != clinicId) return;
        _patients = list
            .map((e) => Patient.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      final rawClinic = prefs.getString(_clinicStoreKey);
      if (rawClinic != null) {
        final map = jsonDecode(rawClinic) as Map<String, dynamic>;
        _clinicName = map['clinicName'] as String? ?? _clinicName;
        _clinicPlace = map['clinicPlace'] as String? ?? _clinicPlace;
        _doctorName = map['doctorName'] as String? ?? _doctorName;
      }
      notifyListeners();
    } catch (_) {}

    _syncing = true;
    notifyListeners();
    try {
      final ref = _clinicRef();
      if (ref == null) return;
      final clinicSnap = await ref.get();
      final patientsSnap = await ref.collection('patients').get();
      if (_clinicId != clinicId) return;
      if (clinicSnap.exists) {
        final map = clinicSnap.data() ?? {};
        _clinicName = map['name'] as String? ?? _clinicName;
        _clinicPlace = map['place'] as String? ?? _clinicPlace;
        _doctorName = map['doctorName'] as String? ?? _doctorName;
      }
      final list = patientsSnap.docs
          .map((d) => Patient.fromJson(d.data()))
          .toList();
      list.sort((a, b) => b.id.compareTo(a.id));
      _patients = list;
    } catch (_) {
      // Network or rules problem: keep working with the cached records.
    }
    _syncing = false;
    notifyListeners();
    await _persistPatients();
    await _persistClinic();
  }

  Future<void> _cloudSavePatient(Patient patient) async {
    if (_offline) return;
    try {
      await _patientsRef()?.doc(patient.id).set(patient.toJson());
    } catch (_) {}
  }

  Future<void> _cloudSaveClinic() async {
    if (_offline) return;
    try {
      await _clinicRef()?.update({
        'name': _clinicName,
        'place': _clinicPlace,
        'doctorName': _doctorName,
      });
    } catch (_) {}
  }

  /// Pushes every local record to the signed-in account.
  Future<void> _syncAllToCloud() async {
    final ref = _patientsRef();
    if (ref == null || _offline) return;
    _syncing = true;
    notifyListeners();
    try {
      for (final p in _patients) {
        await ref.doc(p.id).set(p.toJson());
      }
      await _cloudSaveClinic();
    } catch (_) {}
    _syncing = false;
    notifyListeners();
  }

  /// Adds a new screening or replaces an older record with the same ID.
  Future<void> savePatient(Patient patient) async {
    final index = _patients.indexWhere((p) => p.id == patient.id);
    if (index >= 0) {
      _patients[index] = patient;
    } else {
      _patients.insert(0, patient);
    }
    notifyListeners();
    await _persistPatients();
    await _cloudSavePatient(patient);
  }

  Future<void> markReferred(String id) async {
    final index = _patients.indexWhere((p) => p.id == id);
    if (index < 0) return;
    _patients[index] = _patients[index].copyWith(referred: true);
    notifyListeners();
    await _persistPatients();
    await _cloudSavePatient(_patients[index]);
  }

  Patient? byId(String id) {
    for (final p in _patients) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Next free patient ID, e.g. OF-2026-0143.
  String nextPatientId() {
    final year = DateTime.now().year;
    var highest = 0;
    for (final p in _patients) {
      final match = RegExp(r'-(\d+)$').firstMatch(p.id);
      if (match != null) {
        final n = int.tryParse(match.group(1)!) ?? 0;
        if (n > highest) highest = n;
      }
    }
    final next = highest + 1;
    return 'OF-$year-${next.toString().padLeft(4, '0')}';
  }

  Future<void> updateClinic({
    required String clinicName,
    required String clinicPlace,
    required String doctorName,
  }) async {
    _clinicName = clinicName.trim().isEmpty
        ? DemoData.clinicName
        : clinicName.trim();
    _clinicPlace = clinicPlace.trim().isEmpty
        ? DemoData.clinicPlace
        : clinicPlace.trim();
    _doctorName = doctorName.trim().isEmpty
        ? DemoData.doctorName
        : doctorName.trim();
    notifyListeners();
    await _persistClinic();
    await _cloudSaveClinic();
  }

  Future<void> setOffline(bool value) async {
    _offline = value;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_offlineKey, value);
    } catch (_) {}
    if (!value) {
      await _syncAllToCloud();
    }
  }

  int screeningsOnDate(String dateLabel) =>
      _patients.where((p) => p.dateLabel == dateLabel).length;

  int get pendingReferrals =>
      _patients.where((p) => p.grade.needsReferral && !p.referred).length;

  List<Patient> get pendingReferralList =>
      _patients.where((p) => p.grade.needsReferral && !p.referred).toList();

  /// Busiest day count for the week chart, 7 entries ending today.
  List<int> weeklyCounts() {
    final now = DateTime.now();
    final result = <int>[];
    for (var i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      result.add(screeningsOnDate(formatDate(day)));
    }
    return result;
  }
}
