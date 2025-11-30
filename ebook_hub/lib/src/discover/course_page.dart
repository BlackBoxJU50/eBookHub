import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/app_scaffold.dart';
import 'package:go_router/go_router.dart';

class CoursesPage extends StatelessWidget {
  final String deptId;
  final String yearCode;
  const CoursesPage({super.key, required this.deptId, required this.yearCode});

  Future<Map<String, List<Map<String, dynamic>>>> _loadData() async {
    final rawCourses =
        await rootBundle.loadString('lib/src/assets/data/courses.json');
    final List coursesData = json.decode(rawCourses);
    final courses = coursesData.cast<Map<String, dynamic>>().where((c) {
      return c['departmentId'] == deptId && c['yearCode'] == yearCode;
    }).toList();

    final rawTutorials =
        await rootBundle.loadString('lib/src/assets/data/tutorials.json');
    final List tutorialsData = json.decode(rawTutorials);
    final tutorials = tutorialsData.cast<Map<String, dynamic>>().where((t) {
      return t['departmentId'] == deptId && t['yearCode'] == yearCode;
    }).toList();

    return {
      'courses': courses,
      'tutorials': tutorials,
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Courses & Tutorials',
      body: FutureBuilder(
        future: _loadData(),
        builder: (context, snap) {
          if (!snap.hasData)
            return const Center(child: CircularProgressIndicator());
          final data = snap.data!;
          final courses = data['courses']!;
          final tutorials = data['tutorials']!;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Courses',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              const SizedBox(height: 12),
              ...courses.map((c) => Card(
                    child: ListTile(
                      title: Text(c['title']),
                      subtitle: Text(c['code']),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => context.push('/books?course=${c['id']}'),
                    ),
                  )),
              const SizedBox(height: 24),
              const Text('Tutorial Questions',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20)),
              const SizedBox(height: 12),
              ...tutorials.map((t) => Card(
                    child: ListTile(
                      title: Text(t['title']),
                      subtitle: Text('Semester: ${t['sem']}'),
                      trailing: const Icon(Icons.picture_as_pdf),
                      onTap: () =>
                          context.push('/reader?tutorialId=${t['id']}'),
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }
}
