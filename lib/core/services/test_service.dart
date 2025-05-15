import 'package:englifyar/core/services/gemini_service.dart';
import 'package:englifyar/core/services/openai_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'dart:async';

class TestService extends StatefulWidget {
  const TestService({super.key});

  @override
  State<TestService> createState() => _TestServiceState();
}

class _TestServiceState extends State<TestService> {
  final TextEditingController messageController = TextEditingController();
  final OpenaiService geminiService = OpenaiService();
  final FlutterTts flutterTts = FlutterTts();
  final stt.SpeechToText speechToText = stt.SpeechToText();

  Future<String>? responseFuture;
  String suggestion = '';
  bool isListening = false;

  @override
  void initState() {
    super.initState();
    _initSpeechToText();
  }

  void _initSpeechToText() async {
    bool available = await speechToText.initialize();
    if (!available) {
      debugPrint("Speech recognition not available");
    }
  }

  void sendMessage() {
    final message = messageController.text.trim();
    if (message.isNotEmpty) {
      setState(() {
        responseFuture = geminiService.gptPrompt(message).then((response) {
          final parts = response.split("\n\nSuggestion:");
          String reply = parts[0].trim();
          suggestion = parts.length > 1 ? parts[1].trim() : '';
          _speak(reply);

          Future.delayed(const Duration(seconds: 3), () {
            if (suggestion.isNotEmpty) {
              _speak(suggestion);
              setState(() {});
            }
          });
          return reply;
        });
        messageController.clear();
      });
    }
  }

  void startListening() async {
    if (!isListening) {
      setState(() => isListening = true);
      await speechToText.listen(onResult: (result) {
        if (result.recognizedWords.isNotEmpty) {
          messageController.text = result.recognizedWords;
        }
      });
    } else {
      setState(() => isListening = false);
      await speechToText.stop();
    }
  }

  Future<void> _speak(String text) async {
    await flutterTts.speak(text);
  }

  void refreshPage() {
    setState(() {
      responseFuture = null;
      suggestion = '';
      messageController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text("AI Chat",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        elevation: 3,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: refreshPage,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: FutureBuilder<String>(
                future: responseFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: Colors.blueAccent),
                          SizedBox(height: 10),
                          Text("AI sedang berpikir...",
                              style: TextStyle(fontSize: 16)),
                        ],
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Center(
                        child: Text("Error: ${snapshot.error}",
                            style: const TextStyle(color: Colors.red)));
                  } else if (snapshot.hasData) {
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _chatBubble(snapshot.data ?? "Tidak ada respons",
                              isAI: true),
                          if (suggestion.isNotEmpty)
                            _chatBubble("💡 Saran: $suggestion",
                                isAI: true, isSuggestion: true),
                        ],
                      ),
                    );
                  } else {
                    return _chatBubble("👋 Hai Luky! Mau belajar apa hari ini?",
                        isAI: true);
                  }
                },
              ),
            ),
            _inputArea(),
          ],
        ),
      ),
    );
  }

  Widget _chatBubble(String text,
      {required bool isAI, bool isSuggestion = false}) {
    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isAI
              ? (isSuggestion ? Colors.yellow[200] : Colors.blueAccent)
              : Colors.deepPurpleAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
      ),
    );
  }

  Widget _inputArea() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Row(
        children: [
          IconButton(
            icon: Icon(isListening ? Icons.mic : Icons.mic_none),
            onPressed: startListening,
          ),
          Expanded(
            child: TextField(
              controller: messageController,
              decoration: InputDecoration(
                hintText: "Ketik atau ucapkan pesan...",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide.none),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            onPressed: sendMessage,
            backgroundColor: Colors.blueAccent,
            child: const Icon(Icons.send, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    speechToText.stop();
    super.dispose();
  }
}
