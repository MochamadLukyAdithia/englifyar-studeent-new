import 'package:englifyar/core/services/conversation_models.dart';
import 'package:englifyar/core/services/gemini_service.dart';
import 'package:flutter/material.dart';

class TestModels extends StatefulWidget {
  const TestModels({super.key});

  @override
  State<TestModels> createState() => _TestModelsState();
}

class _TestModelsState extends State<TestModels> {
  TextEditingController input = new TextEditingController();
  String text = '';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          child: TextField(
            controller: input,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          setState(() {
            text = input.text;
          });
          input.clear();
          final respon = await ConversationModels().modelTrain(text);
          final sugestion = await ConversationModels().getSugestion(respon);

          print(respon);
          print(sugestion);
        },
      ),
    );
  }
}
