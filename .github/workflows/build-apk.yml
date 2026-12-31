import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BongoshriApp());
}

class BongoshriApp extends StatelessWidget {
  const BongoshriApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bongoshri AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const AssistantHomePage(),
    );
  }
}

class AssistantHomePage extends StatefulWidget {
  const AssistantHomePage({super.key});

  @override
  State<AssistantHomePage> createState() => _AssistantHomePageState();
}

class _AssistantHomePageState extends State<AssistantHomePage> {
  final SpeechToText _speech = SpeechToText();
  final FlutterTts _tts = FlutterTts();

  bool _speechAvailable = false;
  bool _isListening = false;
  String _lastWords = '';
  String _replyText = 'নমস্কার! আমি বংশশ্রী। কথা বলতে মাইক্রোফোনে চাপুন।';
  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _initServices();
  }

  Future<void> _initServices() async {
    _speechAvailable = await _speech.initialize();
    await _tts.setLanguage('bn-BD');
    await _tts.setSpeechRate(0.95);
    await _loadLogs();
    if (mounted) setState(() {});
  }

  Future<void> _loadLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('bongoshri_logs');
    if (raw == null || raw.isEmpty) return;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _logs
          ..clear()
          ..addAll(decoded.map((e) => e.toString()));
      }
    } catch (_) {
      _logs.clear();
    }
  }

  Future<void> _saveLogs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('bongoshri_logs', jsonEncode(_logs));
  }

  Future<void> _toggleListening() async {
    if (!_speechAvailable) {
      _speechAvailable = await _speech.initialize();
    }
    if (!_speechAvailable) {
      setState(() {
        _replyText = 'মাইক্রোফোন বা স্পিচ সার্ভিস চালু করা যায়নি।';
      });
      return;
    }

    if (_isListening) {
      await _speech.stop();
      setState(() => _isListening = false);
      return;
    }

    setState(() {
      _isListening = true;
      _lastWords = '';
    });

    await _speech.listen(
      localeId: 'bn_IN',
      onResult: (result) {
        setState(() {
          _lastWords = result.recognizedWords;
        });
        if (result.finalResult) {
          _handleCommand(_lastWords);
        }
      },
    );
  }

  Future<void> _handleCommand(String input) async {
    final text = input.trim();
    if (text.isEmpty) return;

    String response;
    if (text.contains('সময়') || text.toLowerCase().contains('time')) {
      final now = TimeOfDay.now().format(context);
      response = 'এখন সময় $now।';
    } else if (text.contains('নাম') || text.toLowerCase().contains('who')) {
      response = 'আমি বংশশ্রী, আপনার ভয়েস অ্যাসিস্ট্যান্ট।';
    } else {
      response = 'আপনি বলেছেন: "$text"';
    }

    setState(() {
      _isListening = false;
      _replyText = response;
      _logs.insert(0, '$text -> $response');
    });

    await _saveLogs();
    await _tts.speak(response);
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('বংশশ্রী AI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              setState(() => _logs.clear());
              await _saveLogs();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_lastWords.isNotEmpty)
                  Text(
                    'আপনি: $_lastWords',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                const SizedBox(height: 8),
                Text(_replyText, style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                return ListTile(title: Text(_logs[index]));
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.large(
        onPressed: _toggleListening,
        child: Icon(_isListening ? Icons.stop : Icons.mic),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
