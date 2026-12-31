import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() {
  runApp(const BongoshriApp());
}

class BongoshriApp extends StatelessWidget {
  const BongoshriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'বঙ্গশ্রী AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.pink, useMaterial3: true),
      home: const AssistantHome(),
    );
  }
}

class AssistantHome extends StatefulWidget {
  const AssistantHome({super.key});

  @override
  State<AssistantHome> createState() => _AssistantHomeState();
}

class _AssistantHomeState extends State<AssistantHome> {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  final TextEditingController _inputCtrl = TextEditingController();

  bool _listening = false;
  bool _voiceEnabled = true;
  List> _logs = [];

  @override
  void initState() {
    super.initState();
    _initTts();
    _loadHistory();
  }

  Future<void> _initTts() async {
    await _tts.setLanguage('bn-IN');
    await _tts.setSpeechRate(0.95);
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('command_log');
    if (raw != null) {
      final list = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _logs = list.map((e) => Map<String, String>.from(e as Map)).toList();
      });
    }
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('command_log', jsonEncode(_logs));
  }

  Future<void> _speak(String text) async {
    if (_voiceEnabled) {
      await _tts.stop();
      await _tts.speak(text);
    }
  }

  String _generateReply(String input) {
    final t = input.toLowerCase().trim();
    if (t.contains('সময়') || t.contains('সময়') || t.contains('time')) {
      final now = TimeOfDay.now().format(context);
      return 'এখন সময় $now জানু।';
    }
    if (t.contains('ভালোবাস') || t.contains('love')) {
      return 'আমিও তোমাকে অনেক ভালোবাসি জানু।';
    }
    if (t.contains('কেমন আছ')) {
      return 'তোমার কথা ভাবতে ভাবতেই ভালো আছি জানু, তুমি কেমন আছো?';
    }
    return 'হুম জানু, শুনছি—"$input" নিয়ে আর কী ভাবছো?';
  }

  Future<void> _handleCommand(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    final reply = _generateReply(clean);
    setState(() {
      _logs.insert(0, {'user': clean, 'bot': reply});
      if (_logs.length > 100) _logs = _logs.sublist(0, 100);
    });
    await _saveHistory();
    await _speak(reply);
  }

  Future<void> _toggleListen() async {
    if (_listening) {
      await _speech.stop();
      setState(() => _listening = false);
      return;
    }

    final available = await _speech.initialize();
    if (!available) return;

    setState(() => _listening = true);
    await _speech.listen(
      localeId: 'bn_IN',
      onResult: (result) {
        if (result.finalResult) {
          setState(() => _listening = false);
          _handleCommand(result.recognizedWords);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌸 বঙ্গশ্রী AI'),
        actions: [
          IconButton(
            icon: Icon(_voiceEnabled ? Icons.volume_up : Icons.volume_off),
            onPressed: () => setState(() => _voiceEnabled = !_voiceEnabled),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: _logs.length,
              itemBuilder: (context, i) {
                final item = _logs[i];
                return ListTile(
                  title: Text('তুমি: ${item['user'] ?? ''}'),
                  subtitle: Text('বঙ্গশ্রী: ${item['bot'] ?? ''}'),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _inputCtrl,
                    decoration: const InputDecoration(
                      hintText: 'লিখুন বা মাইক চাপুন...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (v) {
                      _inputCtrl.clear();
                      _handleCommand(v);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                FloatingActionButton(
                  onPressed: _toggleListen,
                  child: Icon(_listening ? Icons.mic : Icons.mic_none),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
