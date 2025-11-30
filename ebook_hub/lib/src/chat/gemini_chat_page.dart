// lib/src/chat/gemini_chat_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GeminiChatPage extends StatefulWidget {
  const GeminiChatPage({super.key});
  @override
  State<GeminiChatPage> createState() => _GeminiChatPageState();
}

class _GeminiChatPageState extends State<GeminiChatPage> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<Map<String, String>> _messages = [];
  late GenerativeModel _model;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    // Ensure dotenv is loaded in main.dart: await dotenv.load(fileName: ".env");
    final key = dotenv.env['GEMINI_API_KEY'];
    if (key == null || key.isEmpty) {
      throw Exception('GEMINI_API_KEY not found in .env');
    }

    // Use the supported model for the Dart SDK.
    // If you later get access to 1.5 models, switch to 'gemini-1.5-pro' or 'gemini-1.5-flash'.
    _model = GenerativeModel(model: 'gemini-pro', apiKey: key);
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({'role': 'user', 'text': text});
      _loading = true;
    });
    _controller.clear();

    String dept = '', yr = '', sem = '';
    try {
      final user = FirebaseAuth.instance.currentUser;
      final uid = user?.uid;
      if (uid != null) {
        final profile =
            await FirebaseFirestore.instance.collection('users').doc(uid).get();
        final data = profile.data();
        if (data != null) {
          dept = (data['department'] ?? '').toString();
          yr = (data['year'] ?? '').toString();
          sem = (data['sem'] ?? '').toString();
        }
      }
    } catch (e) {
      debugPrint('Error fetching profile: $e');
    }

    final prompt = """
You are the eBOOK Hub assistant for Jahangirnagar University students.
User context: department=$dept, year=$yr, semester=$sem.
Be concise, cite relevant course names if known, and suggest study steps.
Question: $text
""";

    try {
      // Minimal test when debugging issues:
      // final resp = await _model.generateContent([Content.text('Hello Gemini')]);
      final resp = await _model.generateContent([Content.text(prompt)]);
      final reply = resp.text ?? 'No response';
      setState(() {
        _messages.add({'role': 'assistant', 'text': reply});
        _loading = false;
      });
      await Future.delayed(const Duration(milliseconds: 100));
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      setState(() {
        _messages.add({
          'role': 'assistant',
          'text':
              'Error contacting Gemini: ${e.toString()}\nPlease verify your API key, package version, and model access.'
        });
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gemini Chat')),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (_, i) {
                final m = _messages[i];
                final isUser = m['role'] == 'user';
                return Align(
                  alignment:
                      isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(12),
                    constraints: const BoxConstraints(maxWidth: 480),
                    decoration: BoxDecoration(
                      color: isUser
                          ? const Color(0xFF3B82F6)
                          : const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      m['text']!,
                      style: TextStyle(
                        color: isUser ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: InputDecoration(
                        hintText: 'Ask about courses, books, tutorials...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                      ),
                      onSubmitted: (_) => _loading ? null : _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _loading ? null : _send,
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(12),
                    ),
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
