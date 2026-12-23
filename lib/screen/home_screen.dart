import 'package:flutter/material.dart';
import 'package:gpa_pro/models/semester.dart';
import 'package:gpa_pro/screen/semester_page.dart';
import 'package:gpa_pro/service/firebase_service.dart';
import 'package:gpa_pro/service/semester_service.dart';
import 'package:gpa_pro/theme/app_colors.dart';
import 'package:gpa_pro/service/pdf_service.dart';
import 'package:printing/printing.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FirebaseService _auth = FirebaseService();
  final SemesterService _semesterService = SemesterService();

  Map<String, dynamic>? _profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final data = await _auth.getUserProfile();
      if (!mounted) return;
      setState(() => _profile = data);
    } catch (_) {}
  }

  Future<void> _editField({required String title, required String key}) async {
    final controller = TextEditingController(
      text: (_profile?[key] as String?) ?? '',
    );

    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: primaryBackgroundColor,
        title: Text(title, style: TextStyle(color: titleTextColor)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: titleTextColor),
          decoration: inputFieldDecoration(lable: title, icon: Icons.edit),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: bodyTextColor)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text('Save', style: TextStyle(color: primaryButtonColor)),
          ),
        ],
      ),
    );

    if (value == null || value.isEmpty) return;

    try {
      await _auth.updateUserData({key: value});
      if (!mounted) return;
      setState(() => _profile = {...?_profile, key: value});
    } catch (e) {
      _showError(e);
    }
  }

  String _classOf(double gpa, int credits) {
    if (credits == 0) return 'No GPA yet';
    if (gpa >= 3.7) return 'First Class';
    if (gpa >= 3.3) return 'Second Class Upper';
    if (gpa >= 3.0) return 'Second Class Lower';
    if (gpa >= 2.0) return 'General Pass';
    return 'Below Pass';
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }

  Future<void> _addSemester(List<Semester> existing) async {
    try {
      await _semesterService.addNextSemester(existing);
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _deleteSemester(Semester s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: primaryBackgroundColor,
        title: Text(
          'Delete ${s.name}?',
          style: TextStyle(color: titleTextColor),
        ),
        content: Text(
          'All modules in this semester will be deleted.',
          style: TextStyle(color: bodyTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: TextStyle(color: bodyTextColor)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: errorTextColor)),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await _semesterService.deleteSemester(s.id);
    } catch (e) {
      _showError(e);
    }
  }

  Future<void> _exportPdf() async {
    try {
      final semesters = await _semesterService.getSemesters();
      final bytes = await buildGpaPdf(profile: _profile, semesters: semesters);
      await Printing.sharePdf(bytes: bytes, filename: 'GPAPRO_report.pdf');
    } catch (e) {
      _showError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _profile?['name'] as String? ?? '';
    final email = _profile?['email'] as String? ?? '';
    final university = _profile?['university'] as String? ?? '';
    final degree = _profile?['degree'] as String? ?? '';

    return Scaffold(
      backgroundColor: primaryBackgroundColor,
      appBar: AppBar(
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: Icon(Icons.menu, color: titleTextColor),
              onPressed: () {
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: Text(
          'GPAPRO',
          style: TextStyle(color: titleTextColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: headerBackgroundColor,
        centerTitle: true,
      ),
      body: SafeArea(
        minimum: const EdgeInsets.all(16.0),
        child: StreamBuilder<List<Semester>>(
          stream: _semesterService.watchSemesters(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Text(
                  snapshot.error.toString(),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: errorTextColor),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final semesters = snapshot.data!;
            final summary = GpaSummary.from(semesters);

            return Column(
              children: [
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  decoration: tileDecoration,
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              summary.gpa.toStringAsFixed(2),
                              style: TextStyle(
                                color: secondUpperGpaTextColor,
                                fontSize: 48,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                _classOf(summary.gpa, summary.totalCredits),
                                textAlign: TextAlign.end,
                                style: TextStyle(
                                  color: secondUpperGpaTextColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              width: 150,
                              alignment: Alignment.center,
                              decoration: secondTileDecoration,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Total Credits",
                                      style: TextStyle(
                                        color: titleTextColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${summary.totalCredits}',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: titleTextColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Container(
                              width: 150,
                              alignment: Alignment.center,
                              decoration: secondTileDecoration,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      "Total Modules",
                                      style: TextStyle(
                                        color: titleTextColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      '${summary.totalModules}',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: titleTextColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Semesters",
                      style: TextStyle(
                        color: titleTextColor,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () => _addSemester(semesters),
                      child: Icon(Icons.add, size: 24, color: titleTextColor),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: semesters.isEmpty
                      ? Center(
                          child: Text(
                            'No semesters yet. Tap + to add one.',
                            style: TextStyle(color: bodyTextColor),
                          ),
                        )
                      : ListView.builder(
                          itemCount: semesters.length,
                          itemBuilder: (context, i) {
                            final s = semesters[i];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => SemesterPage(semester: s),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: double.infinity,
                                  decoration: tileDecoration,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16.0),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          s.name,
                                          style: TextStyle(
                                            color: titleTextColor,
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              s.gpa.toStringAsFixed(2),
                                              style: TextStyle(
                                                color: secondUpperGpaTextColor,
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () =>
                                                  _deleteSemester(s),
                                              icon: Icon(
                                                Icons.delete,
                                                color: errorTextColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
      drawer: Drawer(
        backgroundColor: primaryBackgroundColor,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              color: headerBackgroundColor,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.of(context).padding.top + 16,
                20,
                16,
              ),
              child: Text(
                'GPAPRO',
                style: TextStyle(
                  color: titleTextColor,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 32),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    leading: Icon(Icons.person, color: titleTextColor),
                    title: Text(
                      name.isEmpty ? '-' : name,
                      style: TextStyle(color: titleTextColor),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.email, color: titleTextColor),
                    title: Text(
                      email.isEmpty ? '-' : email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: titleTextColor, fontSize: 14),
                    ),
                  ),
                  ListTile(
                    leading: Icon(Icons.school, color: titleTextColor),
                    title: Text(
                      university.isEmpty ? 'Add your university' : university,
                      style: TextStyle(
                        color: university.isEmpty
                            ? bodyTextColor
                            : titleTextColor,
                      ),
                    ),
                    trailing: Icon(Icons.edit, size: 18, color: bodyTextColor),
                    onTap: () =>
                        _editField(title: 'University', key: 'university'),
                  ),
                  ListTile(
                    leading: Icon(Icons.book, color: titleTextColor),
                    title: Text(
                      degree.isEmpty ? 'Add your degree' : degree,
                      style: TextStyle(
                        color: degree.isEmpty ? bodyTextColor : titleTextColor,
                      ),
                    ),
                    trailing: Icon(Icons.edit, size: 18, color: bodyTextColor),
                    onTap: () => _editField(title: 'Degree', key: 'degree'),
                  ),
                ],
              ),
            ),
            Divider(color: titleTextColor.withAlpha(40), height: 1),
            ListTile(
              leading: Icon(Icons.picture_as_pdf, color: titleTextColor),
              title: Text(
                'Export PDF',
                style: TextStyle(color: titleTextColor),
              ),
              onTap: () {
                Navigator.pop(context);
                _exportPdf();
              },
            ),
            ListTile(
              leading: Icon(Icons.logout, color: titleTextColor),
              title: Text('Logout', style: TextStyle(color: titleTextColor)),
              onTap: () async {
                await _auth.logOut();
              },
            ),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
          ],
        ),
      ),
    );
  }
}
