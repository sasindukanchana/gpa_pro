import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:gpa_pro/models/semester.dart';

class SemesterService {
  CollectionReference<Map<String, dynamic>> get _col {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('semesters');
  }

  Stream<List<Semester>> watchSemesters() {
    return _col
        .orderBy('number')
        .snapshots()
        .map((snap) => snap.docs.map(Semester.fromDoc).toList());
  }

  Future<List<Semester>> getSemesters() async {
    final snap = await _col.orderBy('number').get();
    return snap.docs.map(Semester.fromDoc).toList();
  }

  Future<void> addNextSemester(List<Semester> existing) async {
    final used = existing.map((s) => s.number).toSet();
    final next = List.generate(
      8,
      (i) => i + 1,
    ).firstWhere((n) => !used.contains(n), orElse: () => 0);
    if (next == 0) throw Exception('You already have 8 semesters.');

    await _col.doc('semester_$next').set({
      'number': next,
      'name': 'Semester $next',
      'modules': [],
    });
  }

  Future<void> saveModules(String semesterId, List<Module> modules) {
    return _col.doc(semesterId).update({
      'modules': modules.map((m) => m.toMap()).toList(),
    });
  }

  Future<void> deleteSemester(String semesterId) {
    return _col.doc(semesterId).delete();
  }
}
