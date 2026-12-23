import 'package:cloud_firestore/cloud_firestore.dart';

const Map<String, double> gradePoints = {
  'A+': 4.0,
  'A': 4.0,
  'A-': 3.7,
  'B+': 3.3,
  'B': 3.0,
  'B-': 2.7,
  'C+': 2.3,
  'C': 2.0,
  'C-': 1.7,
  'D+': 1.3,
  'D': 1.0,
  'E': 0.0,
  'F': 0.0,
};

class Module {
  String name;
  int credits;
  String grade;

  Module({required this.name, required this.credits, required this.grade});

  Map<String, dynamic> toMap() => {
    'name': name,
    'credits': credits,
    'grade': grade,
  };

  factory Module.fromMap(Map<String, dynamic> m) => Module(
    name: m['name'] ?? '',
    credits: (m['credits'] as num?)?.toInt() ?? 0,
    grade: m['grade'] ?? 'A',
  );

  double get points => (gradePoints[grade] ?? 0) * credits;
}

class Semester {
  final String id;
  final int number;
  String name;
  List<Module> modules;

  Semester({
    required this.id,
    required this.number,
    required this.name,
    List<Module>? modules,
  }) : modules = modules ?? [];

  factory Semester.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return Semester(
      id: doc.id,
      number: (d['number'] as num?)?.toInt() ?? 0,
      name: d['name'] ?? '',
      modules: (d['modules'] as List? ?? [])
          .map((e) => Module.fromMap(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }

  int get totalCredits => modules.fold(0, (sum, m) => sum + m.credits);
  double get totalPoints => modules.fold(0.0, (sum, m) => sum + m.points);
  double get gpa => totalCredits == 0 ? 0 : totalPoints / totalCredits;
}

class GpaSummary {
  final double gpa;
  final int totalCredits;
  final int totalModules;

  GpaSummary(this.gpa, this.totalCredits, this.totalModules);

  factory GpaSummary.from(List<Semester> semesters) {
    final credits = semesters.fold(0, (a, s) => a + s.totalCredits);
    final points = semesters.fold(0.0, (a, s) => a + s.totalPoints);
    final modules = semesters.fold(0, (a, s) => a + s.modules.length);
    return GpaSummary(credits == 0 ? 0 : points / credits, credits, modules);
  }
}
