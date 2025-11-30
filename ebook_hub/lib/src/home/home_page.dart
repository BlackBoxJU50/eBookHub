import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/gemini_ask.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool isDarkMode = false;

  @override
  Widget build(BuildContext context) {
    final theme = isDarkMode ? ThemeData.dark() : ThemeData.light();

    return Theme(
      data: theme.copyWith(
        textTheme: theme.textTheme.apply(
          fontFamily: 'Inter',
          bodyColor: isDarkMode ? Colors.white : const Color(0xFF0F172A),
          displayColor: isDarkMode ? Colors.white : const Color(0xFF0F172A),
        ),
        colorScheme: theme.colorScheme.copyWith(
          primary: const Color(0xFF3B82F6),
          secondary: const Color(0xFF22C55E),
        ),
      ),
      child: AppShell(
        title: 'JU eBOOK Hub',
        body: SingleChildScrollView(
          child: Column(
            children: [
              // 🔹 Hero section
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDarkMode
                        ? [Colors.grey.shade900, Colors.grey.shade800]
                        : [const Color(0xFF3B82F6), const Color(0xFF06B6D4)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome to JU eBOOK Hub',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Your digital companion for accessing course books, tutorials, and AI-powered study help.',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => context.go('/discover'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF3B82F6),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Get Started',
                          style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 🔹 Informative content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: const [
                    _InfoBlock(
                      title: '📚 Organized Learning',
                      description:
                          'Browse departments, select your semester, and access curated course materials instantly.',
                    ),
                    _InfoBlock(
                      title: '📝 Past Tutorials',
                      description:
                          'Practice with real tutorial questions from previous semesters to boost your preparation.',
                    ),
                    _InfoBlock(
                      title: '🤖 Gemini Assistant',
                      description:
                          'Ask questions and get smart, personalized answers based on your department and semester.',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 🔹 Theme toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wb_sunny_outlined),
                  Switch(
                    value: isDarkMode,
                    onChanged: (val) => setState(() => isDarkMode = val),
                  ),
                  const Icon(Icons.nightlight_round),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        floating: const GeminiAsk(),
      ),
    );
  }
}

// 🔹 Informative block widget
class _InfoBlock extends StatelessWidget {
  final String title;
  final String description;
  const _InfoBlock({required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(description,
                style: const TextStyle(fontSize: 14, color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}
