import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/material.dart';

class AIScreen extends StatefulWidget {
  const AIScreen({super.key});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  final _question = TextEditingController(
    text: 'Suggest me the places I can visit during my trip to Kuching',
  );
  String? _answer;
  bool _loading = false;

  // Model name
  final _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-3.5-flash-lite',
  );

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final questionnaire = _question.text.trim();
    if (questionnaire.isEmpty) return;

    setState(() {
      _loading = true;
      _answer = null;
    });

    try {
      final response = await _model.generateContent([Content.text(questionnaire)]);
        setState(() => _answer = response.text ?? 'No answer returned.');
      } 
      catch (e) {
        setState(() => _answer = 'Could not get an answer: $e. Please try again.');
      } 
      finally {
        if (mounted) setState(() => _loading = false);
      } 
    }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Ask Gemini')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _question,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Ask gemini'),
            ),
            const SizedBox(height: 15),
            FilledButton(onPressed: _loading ? null : _ask, 
            child: _loading ? const SizedBox(
              height: 18,
              width: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
            : const Text('Ask'),
          ),
          const SizedBox(height: 15),
          if (_answer != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Text (_answer!),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
