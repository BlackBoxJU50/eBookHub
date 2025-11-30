import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'auth/auth_gate.dart';
import 'auth/login_page.dart';
import 'auth/signup_page.dart';
import 'home/home_page.dart';
import 'home/dashboard_page.dart';
import 'discover/departments_page.dart';
import 'discover/course_page.dart';
import 'discover/books_page.dart';
import 'chat/gemini_chat_page.dart';
import 'reader/pdf_reader_page.dart';

final _router = GoRouter(
  initialLocation: '/gate',
  routes: [
    GoRoute(path: '/gate', builder: (_, __) => const AuthGate()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/signup', builder: (_, __) => const SignupPage()),
    GoRoute(path: '/home', builder: (_, __) => const HomePage()),
    GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
    GoRoute(path: '/discover', builder: (_, __) => const DepartmentsPage()),
    GoRoute(
      path: '/courses',
      builder: (_, state) => CoursesPage(
        deptId: state.uri.queryParameters['dept']!,
        yearCode: state.uri.queryParameters['year']!,
      ),
    ),
    GoRoute(
      path: '/books',
      builder: (_, state) =>
          BooksPage(courseId: state.uri.queryParameters['course']!),
    ),
    GoRoute(path: '/chat', builder: (_, __) => const GeminiChatPage()),
    GoRoute(
      path: '/reader',
      builder: (_, state) => PdfReaderPage(
        bookId: state.uri.queryParameters['bookId'] ?? '',
        tutorialId: state.uri.queryParameters['tutorialId'],
      ),
    ),
  ],
);

class EbookHubApp extends StatelessWidget {
  const EbookHubApp({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData(useMaterial3: true, brightness: Brightness.light);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'eBOOK Hub',
      theme: base.copyWith(
        colorScheme: base.colorScheme.copyWith(
          primary: const Color(0xFF3B82F6),
          secondary: const Color(0xFF22C55E),
          surfaceTint: Colors.transparent,
        ),
        textTheme: base.textTheme.apply(
          fontFamily: 'Inter',
          bodyColor: const Color(0xFF0F172A),
          displayColor: const Color(0xFF0F172A),
        ),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          titleTextStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
        ),
      ),
      routerConfig: _router,
    );
  }
}
