import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/calculator_provider.dart';
import '../widgets/history_tile.dart';
import 'subscription_page.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _controller = TextEditingController();
  late stt.SpeechToText _speech;
  late FlutterTts _tts;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _tts = FlutterTts();
  }

  void _onSubmit(CalculatorProvider calc) async {
    if (!calc.isSubscribed && calc.usageCount >= 20) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SubscriptionPage()),
      );
      return;
    }

    await calc.calculateFromInput(_controller.text);
    _speakResult(calc.resultText);
    _controller.clear();
  }

  void _speakResult(String text) async {
    await _tts.setLanguage('en-IN');
    await _tts.speak(text);
    await _tts.setLanguage('ta-IN');
    await _tts.speak(text);
  }

  Future<void> _listen(CalculatorProvider calc) async {
    bool available = await _speech.initialize();
    if (available) {
      setState(() => _isListening = true);
      _speech.listen(
        localeId: 'en_IN',
        onResult: (result) {
          _controller.text = result.recognizedWords;
        },
        listenMode: stt.ListenMode.confirmation,
      );
    }
  }

  void _stopListening(CalculatorProvider calc) {
    _speech.stop();
    setState(() => _isListening = false);
    _onSubmit(calc);
  }

  Widget _buildButton(String label, CalculatorProvider calc) {
    Color bgColor;
    if ('0123456789.'.contains(label)) {
      bgColor = Colors.blue.shade300;
    } else if ('/*-+'.contains(label)) {
      bgColor = Colors.orange.shade400;
    } else if (label == '=' || label == 'AC' || label == 'C') {
      bgColor = Colors.redAccent.shade200;
    } else {
      bgColor = Colors.grey.shade300;
    }

    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: bgColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () {
        if (label == 'AC') {
          calc.clearAllResultOnly();
        } else if (label == 'C') {
          calc.clearAll();
        } else if (label == '=') {
          _onSubmit(calc);
        } else {
          _controller.text += label;
        }
      },
      child: Text(label, style: const TextStyle(fontSize: 20, color: Colors.white)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final calc = context.watch<CalculatorProvider>();

    return Scaffold(
      backgroundColor: Colors.purple.shade50,
      appBar: AppBar(
        title: const Text('Smart Calculator'),
        backgroundColor: Colors.purple,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple.shade100,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            width: double.infinity,
            child: Text(calc.resultText,
                textAlign: TextAlign.right,
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.black87)),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      hintText: 'Enter calculation or use mic',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: _isListening ? Colors.redAccent : Colors.blue,
                  child: IconButton(
                    icon: Icon(_isListening ? Icons.mic : Icons.mic_none, color: Colors.white),
                    onPressed: () {
                      if (_isListening) {
                        _stopListening(calc);
                      } else {
                        _listen(calc);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: GridView.count(
                crossAxisCount: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                children: ['7','8','9','/','AC','4','5','6','*','C','1','2','3','-','0','.','+','=']
                    .map((e) => _buildButton(e, calc))
                    .toList(),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            child: const Text('History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
          ),
          Expanded(
            flex: 1,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white70,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
              child: ListView.builder(
                itemCount: calc.history.length,
                itemBuilder: (_, index) => HistoryTile(text: calc.history[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
