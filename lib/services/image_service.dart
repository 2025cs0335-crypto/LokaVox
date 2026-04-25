import 'dart:io';
import 'dart:convert';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

class ImageService {
  static const String _geminiApiKey = 'YOUR_GEMINI_API_KEY';
  static const String _geminiBase =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  final FirebaseStorage _storage = FirebaseStorage.instance;
  final Uuid _uuid = const Uuid();

  // ──────────────────────────────────────────────────────────────
  // Upload image to Firebase Storage
  // ──────────────────────────────────────────────────────────────
  Future<String?> uploadImage(File imageFile, String userId) async {
    try {
      final fileName = '${_uuid.v4()}.jpg';
      final ref = _storage.ref().child('complaints/$userId/$fileName');
      final task = await ref.putFile(
        imageFile,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      return await task.ref.getDownloadURL();
    } catch (e) {
      print('Image upload error: $e');
      return null;
    }
  }

  // ──────────────────────────────────────────────────────────────
  // Analyze image using Gemini Vision
  // ──────────────────────────────────────────────────────────────
  Future<String> analyzeComplaintImage(File imageFile) async {
    final bytes = await imageFile.readAsBytes();
    final base64Image = base64Encode(bytes);

    final uri = Uri.parse('$_geminiBase?key=$_geminiApiKey');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': '''You are a civic complaint analyzer. 
Look at this image and describe the civic issue visible. 
Provide a concise description in 1-2 sentences mentioning:
- What the problem is (pothole, garbage, flooding, broken pipe, etc.)
- Severity (minor/moderate/severe)
Return plain text, no markdown.'''
                },
                {
                  'inline_data': {
                    'mime_type': 'image/jpeg',
                    'data': base64Image,
                  }
                }
              ]
            }
          ]
        }));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['candidates'][0]['content']['parts'][0]['text'] ?? 
             'Unable to analyze image';
    }
    return 'Image uploaded successfully';
  }
}
