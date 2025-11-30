import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_scaffold.dart';

class DepartmentsPage extends StatelessWidget {
  const DepartmentsPage({super.key});

  Future<List<Map<String, dynamic>>> _loadDepartments() async {
    final raw =
        await rootBundle.loadString('lib/src/assets/data/departments.json');
    final List data = json.decode(raw);
    return data.cast<Map<String, dynamic>>();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Departments',
      body: FutureBuilder(
        future: _loadDepartments(),
        builder: (context, snap) {
          if (!snap.hasData)
            return const Center(child: CircularProgressIndicator());
          final deps = snap.data!;
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: deps.length,
            itemBuilder: (_, i) {
              final d = deps[i];
              return _DeptCard(
                name: d['name'],
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    builder: (_) =>
                        _YearPicker(deptId: d['id'], data: d['years'] ?? []),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _DeptCard extends StatelessWidget {
  final String name;
  final VoidCallback onTap;
  const _DeptCard({required this.name, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF22C55E), Color(0xFF06B6D4)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 20,
            ),
          ),
        ),
      ),
    );
  }
}

class _YearPicker extends StatelessWidget {
  final String deptId;
  final List<dynamic> data;
  const _YearPicker({required this.deptId, required this.data});
  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text("No year/semester data available"),
      );
    }
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Select year/semester',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          const SizedBox(height: 12),
          ...data.map(
            (y) => ListTile(
              title: Text(y['label']),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                GoRouter.of(context)
                    .push('/courses?dept=$deptId&year=${y['code']}');
              },
            ),
          ),
        ],
      ),
    );
  }
}
