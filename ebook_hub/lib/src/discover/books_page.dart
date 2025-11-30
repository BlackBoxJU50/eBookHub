import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../widgets/app_scaffold.dart';
import 'package:go_router/go_router.dart';

class BooksPage extends StatelessWidget {
  final String courseId;
  const BooksPage({super.key, required this.courseId});

  Future<List<Map<String, dynamic>>> _loadBooks() async {
    final raw = await rootBundle.loadString('lib/src/assets/data/books.json');
    final List data = json.decode(raw);
    return data.cast<Map<String, dynamic>>().where((b) {
      return b['courseId'] == courseId;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: 'Books',
      body: FutureBuilder(
        future: _loadBooks(),
        builder: (context, snap) {
          if (!snap.hasData)
            return const Center(child: CircularProgressIndicator());
          final books = snap.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: books.length,
            itemBuilder: (_, i) {
              final b = books[i];
              return Card(
                child: ListTile(
                  title: Text(b['title']),
                  subtitle: Text(b['author']),
                  trailing: const Icon(Icons.picture_as_pdf),
                  onTap: () => context.push('/reader?bookId=${b['id']}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
