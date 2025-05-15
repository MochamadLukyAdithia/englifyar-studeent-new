import 'package:avatar_glow/avatar_glow.dart';
import 'package:englifyar/constants/respnsive.dart';
import 'package:englifyar/core/services/conversation_models.dart';
import 'package:englifyar/core/theme/pallete.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:translator/translator.dart';
import 'dart:async';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final  speechToText = stt.SpeechToText();
  String hintEng = '';
  String hintInd = '';
  String responseText = "Hallo Luky What want to learn today";
  bool isTap = false;
  bool showHint = false;
  bool isProcessing = false;
  final translator = GoogleTranslator();
  final  flutterTts = FlutterTts();
  Timer? _debounceTimer;
  String _lastProcessedText = '';

  @override
  void initState() {
    super.initState();
    _initSpeechToText();
    _speak(responseText);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  Future<void> _speak(String text) async {
    await flutterTts.speak(text);
  }

  void _initSpeechToText() async {
    bool available = await speechToText.initialize();
    if (!available) {
      print("Speech to text is not available");
    }
  }

  Future<void> _processSpokenText(String spokenText) async {
    if (isProcessing || spokenText.isEmpty || spokenText == _lastProcessedText) {
      return;
    }

    setState(() {
      isProcessing = true;
      showHint = false;
    });

    try {
      _lastProcessedText = spokenText;
      final response = await ConversationModels().modelTrain(spokenText);
      await _speak(response);
      
      final suggestion = await ConversationModels().getSugestion(response);
      final translatedText = await translator.translate(suggestion, from: 'en', to: 'id');
      
      if (mounted) {
        setState(() {
          hintEng = suggestion;
          hintInd = translatedText.text;
          showHint = true;
        });
      }
    } catch (e) {
      print("Error processing speech: $e");
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  void _startListening() async {
    if (!speechToText.isAvailable) {
      print("Speech recognition is not available.");
      return;
    } 

    setState(() {
      isTap = true;
      showHint = false;
    });

    await speechToText.listen(
      onResult: (result) {
        if (result.finalResult && result.recognizedWords.isNotEmpty) {
          // Cancel any existing timer
          _debounceTimer?.cancel();
          
          // Set a new timer
          _debounceTimer = Timer(const Duration(milliseconds: 1000), () {
            _processSpokenText(result.recognizedWords);
          });
        }
      },
      listenMode: stt.ListenMode.confirmation,
      pauseFor: const Duration(seconds: 3),
      cancelOnError: true,
    );
  }

  void toggleMicrophone() {
    if (isTap) {
      setState(() {
        isTap = false;
        showHint = false;
      });
      _debounceTimer?.cancel();
      speechToText.stop();
    } else {
      _startListening();
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: AppPallete.secondaryColor,
      body: SafeArea(
        child: Container(
          height: height,
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                height: height / 3,
                width: width,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: DecorationImage(
                    image: AssetImage("assets/animation/fire2.gif"),
                  ),
                ),
              ),
              SizedBox(height: width / 10),
              if (showHint)
                Container(
                  height: height / 3,
                  width: width / 1.1,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white,
                      width: 1,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: 20),
                        Text(
                          'Hints',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          hintEng,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            letterSpacing: 1,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          hintInd,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 50),
        child: AvatarGlow(
          duration: Duration(seconds: 1),
          animate: isTap,
          child: FloatingActionButton(
            onPressed: isProcessing ? null : toggleMicrophone,
            child: Icon(
              isTap ? Icons.mic : Icons.mic_none,
              color: Colors.black,
            ),
            tooltip: 'mic',
            heroTag: 'microphone',
            backgroundColor: isProcessing 
                ? AppPallete.primaryColor.withOpacity(0.5)
                : AppPallete.primaryColor,
            shape: CircleBorder(),
            elevation: 8,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}