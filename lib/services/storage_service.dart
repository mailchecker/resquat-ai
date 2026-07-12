import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants.dart';
import '../models/pain_record.dart';
import '../models/paps_profile.dart';
import '../models/squat_session.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  late Box<SquatSession> _sessionsBox;
  late Box<PainRecord> _painBox;
  late Box<PapsProfile> _papsBox;

  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(SquatSessionAdapter());
    Hive.registerAdapter(PainRecordAdapter());
    Hive.registerAdapter(PapsProfileAdapter());

    _sessionsBox = await Hive.openBox<SquatSession>(HiveBoxNames.squatSessions);
    _painBox = await Hive.openBox<PainRecord>(HiveBoxNames.painRecords);
    _papsBox = await Hive.openBox<PapsProfile>(HiveBoxNames.papsProfile);
  }

  // --- Squat sessions ---
  Future<void> addSession(SquatSession session) => _sessionsBox.add(session);

  List<SquatSession> get sessions =>
      _sessionsBox.values.toList()..sort((a, b) => a.dateTime.compareTo(b.dateTime));

  SquatSession? get latestSession =>
      sessions.isEmpty ? null : sessions.last;

  // --- Pain records ---
  Future<void> addPainRecord(PainRecord record) => _painBox.add(record);

  List<PainRecord> get painRecords =>
      _painBox.values.toList()..sort((a, b) => b.dateTime.compareTo(a.dateTime));

  List<PainRecord> get latestPainRecords {
    if (_painBox.isEmpty) return [];
    final latestDate = painRecords.first.dateTime;
    return painRecords
        .where((r) =>
            r.dateTime.difference(latestDate).inMinutes.abs() < 5)
        .toList();
  }

  // --- PAPS profile (single record, overwritten) ---
  Future<void> savePapsProfile(PapsProfile profile) async {
    await _papsBox.clear();
    await _papsBox.add(profile);
  }

  PapsProfile? get papsProfile =>
      _papsBox.isEmpty ? null : _papsBox.values.first;
}
