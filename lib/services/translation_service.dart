import 'dart:convert';
import 'package:http/http.dart' as http;

/// Handles:
/// 1. Language detection (English, Tamil, Hindi, Tanglish, Hinglish)
/// 2. Translation to English
/// 3. AI summary generation via Gemini
class TranslationService {
  // Replace with your actual keys
  static const String _translateApiKey = 'YOUR_GOOGLE_TRANSLATE_API_KEY';
  static const String _geminiApiKey = 'YOUR_GEMINI_API_KEY';

  static const String _translateBase =
      'https://translation.googleapis.com/language/translate/v2';
  static const String _geminiBase =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  // ──────────────────────────────────────────────────────────────
  // 1. Detect language
  // ──────────────────────────────────────────────────────────────
  Future<String> detectLanguage(String text) async {
    // Heuristic pre-pass: Tanglish / Hinglish detection
    // (Latin script but contains common Tamil/Hindi root words)
    if (_isTanglish(text)) return 'tanglish';
    if (_isHinglish(text)) return 'hinglish';

    final uri = Uri.parse('$_translateBase/detect?key=$_translateApiKey');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'q': text}));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['data']['detections'][0][0]['language'] ?? 'en';
    }
    return 'en';
  }

  bool _isTanglish(String text) {
    final tanglishWords = [
      'vaanga', 'porom', 'sollu', 'theriyuma', 'seri', 'enna', 'yenna',
      'namma', 'eppa', 'epdi', 'romba', 'konjam', 'paaru', 'mudiyala',
    ];
    final lower = text.toLowerCase();
    return tanglishWords.any((w) => lower.contains(w));
  }

  bool _isHinglish(String text) {
    final hinglishWords = [
      'yaar', 'kya', 'nahi', 'hua', 'hai', 'bohot', 'acha', 'theek',
      'abhi', 'toh', 'bhai', 'mera', 'tumhara', 'ghar', 'sab', 'main',
    ];
    final lower = text.toLowerCase();
    return hinglishWords.any((w) => lower.contains(w));
  }

  // ──────────────────────────────────────────────────────────────
  // 2. Translate to English
  // ──────────────────────────────────────────────────────────────
  Future<String> translateToEnglish(String text, String sourceLang) async {
    // Already English
    if (sourceLang == 'en') return text;

    // For Tanglish/Hinglish, use Gemini for better understanding
    if (sourceLang == 'tanglish' || sourceLang == 'hinglish') {
      return await _geminiTranslate(text, sourceLang);
    }

    final uri = Uri.parse('$_translateBase?key=$_translateApiKey');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'q': text,
          'source': sourceLang,
          'target': 'en',
          'format': 'text',
        }));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['data']['translations'][0]['translatedText'] ?? text;
    }
    return text;
  }

  Future<String> _geminiTranslate(String text, String variant) async {
    final prompt = variant == 'tanglish'
        ? 'This is Tamil written in English (Tanglish). Translate to standard English, preserving the complaint meaning:\n"$text"'
        : 'This is Hindi written in English (Hinglish). Translate to standard English:\n"$text"';

    return await _callGemini(prompt);
  }

  // ──────────────────────────────────────────────────────────────
  // 3. Generate structured summary using Gemini
  // ──────────────────────────────────────────────────────────────
  Future<Map<String, String>> generateComplaintSummary(String englishText) async {
    final prompt = '''
Analyze this civic complaint and return a JSON object with these fields:
- "summary": one clear sentence describing the issue (max 20 words)
- "issueType": one of [Pothole, Road Damage, Water Leak, Water Shortage, Power Cut, Street Light, Garbage, Drainage, Sewage, Noise, Construction, Other]
- "location": extracted location/landmark if mentioned, else "Not specified"
- "department": one of [Roads & Infrastructure, Water Supply, Electricity Board, Sanitation, Public Works, General Administration]
- "urgency": one of [low, medium, high, critical]

Complaint: "$englishText"

Return ONLY valid JSON, no markdown.
''';

    final response = await _callGemini(prompt);
    try {
      final cleaned = response.replaceAll('```json', '').replaceAll('```', '').trim();
      final parsed = jsonDecode(cleaned) as Map<String, dynamic>;
      return {
        'summary': parsed['summary'] ?? englishText,
        'issueType': parsed['issueType'] ?? 'Other',
        'location': parsed['location'] ?? 'Not specified',
        'department': parsed['department'] ?? 'General Administration',
        'urgency': parsed['urgency'] ?? 'low',
      };
    } catch (_) {
      return {
        'summary': englishText.length > 100 ? englishText.substring(0, 100) : englishText,
        'issueType': 'Other',
        'location': 'Not specified',
        'department': 'General Administration',
        'urgency': 'low',
      };
    }
  }

  // ──────────────────────────────────────────────────────────────
  // Shared Gemini caller
  // ──────────────────────────────────────────────────────────────
  Future<String> _callGemini(String prompt) async {
    final uri = Uri.parse('$_geminiBase?key=$_geminiApiKey');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {'parts': [{'text': prompt}]}
          ]
        }));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['candidates'][0]['content']['parts'][0]['text'] ?? '';
    }
    throw Exception('Gemini API error: ${res.statusCode}');
  }
}
