import 'package:flutter/material.dart';
import 'package:gpa_pro/models/semester.dart';
import 'package:gpa_pro/service/semester_service.dart';
import 'package:gpa_pro/theme/app_colors.dart';

class SemesterPage extends StatefulWidget {
  final Semester semester;

  const SemesterPage({super.key, required this.semester});

  @override
  State<SemesterPage> createState() => _SemesterPageState();
}

class _SemesterPageState extends State<SemesterPage> {
  final SemesterService _service = SemesterService();
  late List<Module> _modules;

  @override
  void initState() {
    super.initState();
    _modules = widget.semester.modules
        .map((m) => Module(name: m.name, credits: m.credits, grade: m.grade))
        .toList();
  }

  int get _totalCredits => _modules.fold(0, (sum, m) => sum + m.credits);
  double get _gpa => _totalCredits == 0
      ? 0
      : _modules.fold(0.0, (sum, m) => sum + m.points) / _totalCredits;

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }

  // Update the screen first, then save. If saving fails, go back to the old list.
  Future<void> _save(List<Module> newList) async {
    final old = _modules;
    setState(() => _modules = newList);
    try {
      await _service.saveModules(widget.semester.id, newList);
    } catch (e) {
      if (!mounted) return;
      setState(() => _modules = old);
      _showError(e);
    }
  }

  Future<void> _openModuleDialog({int? index}) async {
    final existing = index == null ? null : _modules[index];
    final nameController = TextEditingController(text: existing?.name ?? '');
    int credits = existing?.credits ?? 3;
    String grade = existing?.grade ?? 'A';
    final formKey = GlobalKey<FormState>();

    // 1 idan 6 dakwa. Kalin save karapu credits eka ehema nathnam (8 wage) eka ekathu karanawa.
    final creditOptions = <int>{1, 2, 3, 4, 5, 6, credits}.toList()..sort();

    final result = await showDialog<Module>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: primaryBackgroundColor,
        title: Text(
          existing == null ? 'Add Module' : 'Edit Module',
          style: TextStyle(color: titleTextColor),
        ),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  autofocus: true,
                  style: TextStyle(color: titleTextColor),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Enter module name'
                      : null,
                  decoration: inputFieldDecoration(
                    lable: 'Module name',
                    icon: Icons.menu_book,
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  initialValue: credits,
                  dropdownColor: primaryBackgroundColor,
                  style: TextStyle(color: titleTextColor),
                  decoration: inputFieldDecoration(
                    lable: 'Credits',
                    icon: Icons.numbers,
                  ),
                  items: creditOptions
                      .map((c) => DropdownMenuItem(value: c, child: Text('$c')))
                      .toList(),
                  onChanged: (v) => credits = v ?? credits,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: grade,
                  dropdownColor: primaryBackgroundColor,
                  style: TextStyle(color: titleTextColor),
                  decoration: inputFieldDecoration(
                    lable: 'Result (Grade)',
                    icon: Icons.grade,
                  ),
                  items: gradePoints.keys
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => grade = v ?? grade,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: bodyTextColor)),
          ),
          TextButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(
                context,
                Module(
                  name: nameController.text.trim(),
                  credits: credits,
                  grade: grade,
                ),
              );
            },
            child: Text('Save', style: TextStyle(color: primaryButtonColor)),
          ),
        ],
      ),
    );

    if (result == null) return;

    final newList = List<Module>.from(_modules);
    if (index == null) {
      newList.add(result);
    } else {
      newList[index] = result;
    }
    await _save(newList);
  }

  Future<void> _deleteModule(int index) async {
    final newList = List<Module>.from(_modules)..removeAt(index);
    await _save(newList);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryBackgroundColor,
      appBar: AppBar(
        iconTheme: IconThemeData(color: titleTextColor),
        title: Text(
          widget.semester.name,
          style: TextStyle(color: titleTextColor, fontWeight: FontWeight.bold),
        ),
        backgroundColor: headerBackgroundColor,
        centerTitle: true,
      ),
      body: SafeArea(
        minimum: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              decoration: tileDecoration,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _gpa.toStringAsFixed(2),
                          style: TextStyle(
                            color: secondUpperGpaTextColor,
                            fontSize: 48,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Semester GPA',
                          style: TextStyle(
                            color: secondUpperGpaTextColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _statBox('Total Credits', '$_totalCredits'),
                        _statBox('Total Modules', '${_modules.length}'),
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
                  'Modules',
                  style: TextStyle(
                    color: titleTextColor,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () => _openModuleDialog(),
                  child: Icon(Icons.add, size: 24, color: titleTextColor),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _modules.isEmpty
                  ? Center(
                      child: Text(
                        'No modules yet. Tap + to add one.',
                        style: TextStyle(color: bodyTextColor),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _modules.length,
                      itemBuilder: (context, i) {
                        final m = _modules[i];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: GestureDetector(
                            onTap: () => _openModuleDialog(index: i),
                            child: Container(
                              width: double.infinity,
                              decoration: tileDecoration,
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            m.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: titleTextColor,
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${m.credits} credits',
                                            style: TextStyle(
                                              color: bodyTextColor,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      m.grade,
                                      style: TextStyle(
                                        color: secondUpperGpaTextColor,
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _deleteModule(i),
                                      icon: Icon(
                                        Icons.delete,
                                        color: errorTextColor,
                                      ),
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
        ),
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Container(
      width: 150,
      alignment: Alignment.center,
      decoration: secondTileDecoration,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: titleTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                color: titleTextColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
