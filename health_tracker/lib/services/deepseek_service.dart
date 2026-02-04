import 'dart:convert';
import 'dart:async';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

import '../model/ai_tips.dart';

class DeepSeekService {
  Future<AiTips> generateHealthTips({
    required String weight,
    required String heartRate,
    required String waterIntake,
    required String sleepHours,
    required String heightCm,
    required String calorieIntake,
    required String bmi, // we sturen bmi als string mee (computed)
  }) async {
    final apiKey = dotenv.env['DEEPSEEK_API_KEY'];
    final apiUrl = dotenv.env['DEEPSEEK_API_URL'];

    if (apiKey == null || apiKey.isEmpty) {
      throw Exception("DEEPSEEK_API_KEY ontbreekt in .env");
    }
    if (apiUrl == null || apiUrl.isEmpty) {
      throw Exception("DEEPSEEK_API_URL ontbreekt in .env");
    }

    final prompt =
        """
You are a helpful health coach.

User data:
- Weight (kg): $weight
- Height (cm): $heightCm
- BMI: $bmi
- Heart rate (bpm): $heartRate
- Water intake (L): $waterIntake
- Sleep (hours): $sleepHours
- Calorie intake goal (kcal/day): $calorieIntake

Return ONLY valid JSON with exactly these keys:
{"heart":"...","weight":"...","water":"...","sleep":"...","bmi":"...","calories":"..."}

Rules:
- 1 short practical tip per key (max 1-2 sentences)
- Safe general advice only (no diagnosis)
- Friendly + motivating tone
- Do not mention that you are an AI
""";

    http.Response res;
    try {
      res = await http
          .post(
            Uri.parse(apiUrl),
            headers: {
              "Authorization": "Bearer $apiKey",
              "Content-Type": "application/json",
            },
            body: jsonEncode({
              "model": "deepseek-chat",
              "messages": [
                {
                  "role": "system",
                  "content": "You give safe, practical health tips.",
                },
                {"role": "user", "content": prompt},
              ],
              "temperature": 0.4,
            }),
          )
          .timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw Exception("DeepSeek timeout: geen antwoord binnen 20s.");
    }

    if (res.statusCode != 200) {
      throw Exception("DeepSeek error ${res.statusCode}: ${res.body}");
    }

    final data = jsonDecode(res.body);
    final content = (data["choices"]?[0]?["message"]?["content"] ?? "")
        .toString()
        .trim();

    if (content.isEmpty) {
      throw Exception("DeepSeek gaf een lege response terug.");
    }

    final tipsMap = _extractJsonObject(content);

    String pick(String key, {String fallback = "No tip available yet."}) {
      final v = tipsMap[key];
      if (v == null) return fallback;
      final s = v.toString().trim();
      return s.isEmpty ? fallback : s;
    }

    return AiTips(
      heart: pick("heart"),
      weight: pick("weight"),
      water: pick("water"),
      sleep: pick("sleep"),
      bmi: pick("bmi"),
      calorie: pick("calories"),
    );
  }

  Map<String, dynamic> _extractJsonObject(String content) {
    var cleaned = content
        .replaceAll("```json", "")
        .replaceAll("```", "")
        .trim();

    try {
      final direct = jsonDecode(cleaned);
      if (direct is Map<String, dynamic>) return direct;
    } catch (_) {}

    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start == -1 || end == -1 || end <= start) {
      throw Exception("Kon geen JSON object vinden in AI output:\n$cleaned");
    }

    final jsonPart = cleaned.substring(start, end + 1);

    final decoded = jsonDecode(jsonPart);
    if (decoded is! Map<String, dynamic>) {
      throw Exception("JSON was geen object:\n$jsonPart");
    }
    return decoded;
  }
}
