import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/gemini/gemini_service.dart';

typedef AskFn = Future<String> Function(String question);

const defaultQuestion =
    'What should I pack for a three-night hotel stay in Kuching?';

class GeminiPage extends StatefulWidget {
  const GeminiPage({super.key, this.ask = askGemini});

  final AskFn ask;

  @override
  State<GeminiPage> createState() => _GeminiPageState();
}

class _GeminiPageState extends State<GeminiPage> {
  final _question = TextEditingController(text: defaultQuestion);
  String? _answer;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final q = _question.text.trim();
    if (q.isEmpty) {
      setState(() => _error = 'Type a question first.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _answer = null;
    });
    try {
      final a = await widget.ask(q);
      _answer = a.isEmpty ? 'Gemini gave no answer. Try again.' : a;
    } catch (e) {
      debugPrint('Gemini error: $e');
      final detail = e.toString();
      _error = 'Could not reach Gemini. Check your internet and try again.\n'
          '${detail.length > 200 ? '${detail.substring(0, 200)}...' : detail}';
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final answer = _answer;
    final error = _error;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ask Gemini'),
        centerTitle: true,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _question,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: 'Your question',
              prefixIcon: const Icon(Icons.question_answer),
              filled: true,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 12),
          Tooltip(
            message: 'Send your question to Gemini',
            child: FilledButton.icon(
              onPressed: _busy ? null : _ask,
              icon: const Icon(Icons.auto_awesome),
              label: Text(_busy ? 'Thinking...' : 'Ask'),
            ),
          ),
          const SizedBox(height: 16),
          if (_busy) const Center(child: CircularProgressIndicator()),
          if (error != null) Text(error, style: TextStyle(color: scheme.error)),
          if (answer != null)
            Card(
              color: scheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Gemini says',
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(answer, key: const ValueKey('gemini-answer')),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
