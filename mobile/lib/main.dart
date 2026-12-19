import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

void main() => runApp(const EflatunApp());

const cyan = Color(0xFF55C8FF);
const bg = Color(0xFF070B13);

class EflatunApp extends StatelessWidget {
  const EflatunApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ƏFLATUN',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(primary: cyan, secondary: cyan),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF111A28),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const AssistantHome(),
    );
  }
}

class AssistantHome extends StatefulWidget {
  const AssistantHome({super.key});
  @override
  State<AssistantHome> createState() => _AssistantHomeState();
}

class _AssistantHomeState extends State<AssistantHome>
    with SingleTickerProviderStateMixin {
  final input = TextEditingController();
  final speech = stt.SpeechToText();
  final tts = FlutterTts();
  final scroll = ScrollController();
  late final AnimationController pulse;
  final List<Map<String, String>> messages = [
    {'role': 'assistant', 'text': 'Привет. Я Əflatun. Чем займёмся?'}
  ];
  bool listening = false;
  bool busy = false;
  bool speakReplies = true;
  String apiUrl = 'http://10.0.2.2:8000';

  @override
  void initState() {
    super.initState();
    pulse = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _loadSettings();
    tts.setLanguage('ru-RU');
    tts.setSpeechRate(0.48);
  }

  Future<void> _loadSettings() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      apiUrl = p.getString('apiUrl') ?? apiUrl;
      speakReplies = p.getBool('speakReplies') ?? true;
    });
  }

  Future<void> _saveSettings() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('apiUrl', apiUrl);
    await p.setBool('speakReplies', speakReplies);
  }

  Future<void> _listen() async {
    if (listening) {
      await speech.stop();
      setState(() => listening = false);
      return;
    }
    final available = await speech.initialize(
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') {
          if (mounted) setState(() => listening = false);
        }
      },
      onError: (_) {
        if (mounted) setState(() => listening = false);
      },
    );
    if (!available) {
      _add('assistant', 'Не удалось запустить распознавание речи. Проверь разрешение микрофона.');
      return;
    }
    setState(() => listening = true);
    await speech.listen(
      localeId: 'ru_RU',
      listenMode: stt.ListenMode.dictation,
      onResult: (r) {
        setState(() => input.text = r.recognizedWords);
        if (r.finalResult) setState(() => listening = false);
      },
    );
  }

  void _add(String role, String text) {
    setState(() => messages.add({'role': role, 'text': text}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) {
        scroll.animateTo(scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _send() async {
    final prompt = input.text.trim();
    if (prompt.isEmpty || busy) return;
    input.clear();
    _add('user', prompt);
    setState(() => busy = true);
    try {
      final res = await http
          .post(
            Uri.parse('$apiUrl/chat'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': prompt}),
          )
          .timeout(const Duration(seconds: 45));
      if (res.statusCode != 200) {
        throw Exception('Сервер вернул ${res.statusCode}');
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final answer = (data['reply'] ?? 'Пустой ответ от сервера.').toString();
      _add('assistant', answer);
      if (speakReplies) await tts.speak(answer);
    } catch (e) {
      _add('assistant',
          'Пока не удалось связаться с AI-сервером. Проверь адрес сервера и подключение. Детали: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _settings() async {
    final url = TextEditingController(text: apiUrl);
    bool voice = speakReplies;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, refresh) => AlertDialog(
          backgroundColor: const Color(0xFF111A28),
          title: const Text('Настройки Əflatun'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: url,
                decoration: const InputDecoration(
                  labelText: 'Адрес AI-сервера',
                  hintText: 'http://192.168.1.20:8000',
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Озвучивать ответы'),
                value: voice,
                onChanged: (v) => refresh(() => voice = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Отмена'),
            ),
            FilledButton(
              onPressed: () {
                setState(() {
                  apiUrl = url.text.trim().replaceAll(RegExp(r'/$'), '');
                  speakReplies = voice;
                });
                _saveSettings();
                Navigator.pop(ctx);
              },
              child: const Text('Сохранить'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    input.dispose();
    scroll.dispose();
    pulse.dispose();
    speech.stop();
    tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: bg,
        titleSpacing: 20,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ƏFLATUN', style: TextStyle(letterSpacing: 3, fontWeight: FontWeight.w800)),
            Text('PERSONAL AI', style: TextStyle(fontSize: 10, color: cyan, letterSpacing: 2)),
          ],
        ),
        actions: [
          IconButton(onPressed: _settings, icon: const Icon(Icons.tune_rounded)),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: pulse,
            builder: (_, __) {
              final scale = 0.96 + pulse.value * 0.06;
              return Transform.scale(
                scale: scale,
                child: Container(
                  width: 132,
                  height: 132,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                      colors: [Color(0xFF4CCBFF), Color(0xFF123D69), Color(0xFF091321)],
                    ),
                    boxShadow: [
                      BoxShadow(color: cyan.withOpacity(0.25), blurRadius: 28, spreadRadius: 4),
                    ],
                    border: Border.all(color: cyan.withOpacity(0.65), width: 1.2),
                  ),
                  child: const Icon(Icons.graphic_eq_rounded, size: 54, color: Colors.white),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(listening ? 'СЛУШАЮ...' : busy ? 'ДУМАЮ...' : 'ƏFLATUN НА СВЯЗИ',
              style: const TextStyle(color: cyan, letterSpacing: 2, fontSize: 11)),
          const SizedBox(height: 12),
          Expanded(
            child: ListView.builder(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];
                final mine = m['role'] == 'user';
                return Align(
                  alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(13),
                    decoration: BoxDecoration(
                      color: mine ? const Color(0xFF123B5B) : const Color(0xFF111A28),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: mine ? cyan.withOpacity(.25) : Colors.white10),
                    ),
                    child: Text(m['text'] ?? '', style: const TextStyle(height: 1.35)),
                  ),
                );
              },
            ),
          ),
          if (busy) const LinearProgressIndicator(minHeight: 2, color: cyan, backgroundColor: bg),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    onPressed: _listen,
                    icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded),
                    color: listening ? Colors.redAccent : cyan,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: input,
                      minLines: 1,
                      maxLines: 4,
                      onSubmitted: (_) => _send(),
                      decoration: const InputDecoration(
                        hintText: 'Скажи или напиши Əflatun...',
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: busy ? null : _send,
                    icon: const Icon(Icons.arrow_upward_rounded),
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
