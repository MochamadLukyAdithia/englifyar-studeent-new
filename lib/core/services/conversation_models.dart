import 'dart:convert';

import 'package:englifyar/core/secret/secret.dart';
import 'package:http/http.dart' as http;

class ConversationModels {
  String? currentConversation = '';
  String? lastConversation = '';
  String apiKey = AppSecret.apiKeyGemini;

  Future<String> modelTrain(String text) async {
    if (apiKey.isEmpty) return "API key missing. Check configuration";

    final Uri url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey");

    try {
      final body = jsonEncode({
        "system_instruction": {
          "parts": {
            "text":
                "You are a teacher for 5th grade elementary school children who want to teach them how to speak and listen to English properly and correctly by communicating response just 20 words"
          }
        },
        "contents": [
          {
            "parts": {"text": "${text}"}
          }
        ]
      });
      print("Request body: $body");

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      // Check for response status
      if (response.statusCode != 200) {
        print("Response Body: ${response.body}");
        return "Request failed with status: ${response.statusCode}";
      }

      final Map<String, dynamic> data = jsonDecode(response.body);

      // Log the response data for debugging
      print("Response data: $data");

      // Safely access the first candidate (index 0)
      if (data["candidates"]?.isNotEmpty ?? false) {
        String? responseText =
            data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"];
        currentConversation = responseText?.trim();
        
        return responseText?.trim() ?? "Unexpected response format.";
        
      } else {
        return "No candidates found in the response.";
      }
    } catch (e) {
      return "Error occurred: $e";
    }
  }

  Future<String> getSugestion(String text) async {
    if (apiKey.isEmpty) return "API key missing. Check configuration";

    final Uri url = Uri.parse(
        "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=$apiKey");

    try {
      final body = jsonEncode({
        "system_instruction": {
          "parts": {
            "text":
                "You are a 5th grade elementary school student who wants to learn how to speak and listen to English properly and correctly by communicating"
          }
        },
        "contents": [
          {
            "parts": {
              "text":
                  "${text} From your teacher's response above, what is the appropriate answer as a 5th grade elementary school student so you can learn better to learn English? Answer according to your teacher's response in just 10 words."
            }
          }
        ]
      });
      print("Request body: $body");

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      // Check for response status
      if (response.statusCode != 200) {
        print("Response Body: ${response.body}");
        return "Request failed with status: ${response.statusCode}";
      }

      final Map<String, dynamic> data = jsonDecode(response.body);

      // Log the response data for debugging
      print("Response data: $data");

      // Safely access the first candidate (index 0)
      if (data["candidates"]?.isNotEmpty ?? false) {
        String? responseText =
            data["candidates"]?[0]?["content"]?["parts"]?[0]?["text"];
        currentConversation = responseText?.trim();
        return responseText?.trim() ?? "Unexpected response format.";
      } else {
        return "No candidates found in the response.";
      }
    } catch (e) {
      return "Error occurred: $e";
    }
  }
}
