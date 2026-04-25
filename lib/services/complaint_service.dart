import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../models/complaint_model.dart';
import 'translation_service.dart';

/// Core service: submitting complaints, clustering, upvoting, routing
class ComplaintService {
  static const String _geminiApiKey = 'YOUR_GEMINI_API_KEY';
  static const String _geminiBase =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final TranslationService _translator = TranslationService();
  final Uuid _uuid = const Uuid();

  // ──────────────────────────────────────────────────────────────
  // SUBMIT a new complaint (full pipeline)
  // ──────────────────────────────────────────────────────────────
  Future<String> submitComplaint({
    required String rawText,
    String? imageUrl,
    String? voiceUrl,
    String? transcribedVoice,
    String? imageAnalysis,
  }) async {
    final user = FirebaseAuth.instance.currentUser!;

    // Combine all inputs
    final combinedText = [
      rawText,
      if (transcribedVoice != null && transcribedVoice.isNotEmpty)
        'Voice: $transcribedVoice',
      if (imageAnalysis != null && imageAnalysis.isNotEmpty)
        'Image shows: $imageAnalysis',
    ].join('. ');

    // Step 1: Detect language
    final lang = await _translator.detectLanguage(rawText);

    // Step 2: Translate to English
    final englishText = await _translator.translateToEnglish(combinedText, lang);

    // Step 3: Generate structured summary
    final summary = await _translator.generateComplaintSummary(englishText);

    // Step 4: Check for similar complaints (clustering)
    final clusterResult = await _findSimilarComplaint(
      summary['summary']!,
      summary['issueType']!,
      summary['department']!,
    );

    String complaintId;

    if (clusterResult != null) {
      // Duplicate found → upvote the existing master complaint
      complaintId = clusterResult;
      await upvoteComplaint(complaintId, user.uid);
    } else {
      // New complaint
      complaintId = _uuid.v4();
      final now = DateTime.now();

      final complaint = ComplaintModel(
        id: complaintId,
        userId: user.uid,
        userDisplayName: user.displayName ?? 'Anonymous',
        originalText: rawText,
        translatedText: englishText,
        detectedLanguage: lang,
        summary: summary['summary']!,
        issueType: summary['issueType']!,
        location: summary['location']!,
        department: summary['department']!,
        imageUrl: imageUrl,
        voiceUrl: voiceUrl,
        transcribedVoice: transcribedVoice,
        priority: ComplaintPriority.low,
        status: ComplaintStatus.pending,
        upvoteCount: 1,
        upvotedBy: [user.uid],
        isMasterComplaint: true,
        createdAt: now,
        updatedAt: now,
      );

      await _db.collection('complaints').doc(complaintId).set(complaint.toFirestore());
    }

    return complaintId;
  }

  // ──────────────────────────────────────────────────────────────
  // CLUSTERING: Find similar existing complaint
  // ──────────────────────────────────────────────────────────────
  Future<String?> _findSimilarComplaint(
    String summary,
    String issueType,
    String department,
  ) async {
    // Query same department + issue type, last 7 days, pending/in-progress
    final cutoff = DateTime.now().subtract(const Duration(days: 7));
    final snapshot = await _db.collection('complaints')
        .where('department', isEqualTo: department)
        .where('issueType', isEqualTo: issueType)
        .where('isMasterComplaint', isEqualTo: true)
        .where('createdAt', isGreaterThan: Timestamp.fromDate(cutoff))
        .limit(20)
        .get();

    if (snapshot.docs.isEmpty) return null;

    // Use Gemini to check semantic similarity
    final candidates = snapshot.docs.map((d) {
      return '${d.id}: ${d['summary']}';
    }).join('\n');

    final prompt = '''
Given these existing complaints:
$candidates

Is the following new complaint semantically similar (same location + same issue) to any of the above?
New complaint: "$summary"

If similar, return ONLY the complaint ID from the list above.
If not similar, return "NONE".
''';

    final uri = Uri.parse('$_geminiBase?key=$_geminiApiKey');
    final res = await http.post(uri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [{'parts': [{'text': prompt}]}]
        }));

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      final result = (data['candidates'][0]['content']['parts'][0]['text'] as String).trim();
      if (result != 'NONE' && result.length > 5) {
        // Validate it's an actual complaint ID
        final matchId = result.replaceAll(RegExp(r'[^a-z0-9\-]'), '');
        if (snapshot.docs.any((d) => d.id == matchId)) return matchId;
      }
    }
    return null;
  }

  // ──────────────────────────────────────────────────────────────
  // UPVOTE a complaint
  // ──────────────────────────────────────────────────────────────
  Future<void> upvoteComplaint(String complaintId, String userId) async {
    final ref = _db.collection('complaints').doc(complaintId);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final upvotedBy = List<String>.from(snap['upvotedBy'] ?? []);

      if (upvotedBy.contains(userId)) return; // Already upvoted

      upvotedBy.add(userId);
      final newCount = upvotedBy.length;
      final newPriority = ComplaintModel.computePriority(newCount);

      tx.update(ref, {
        'upvotedBy': upvotedBy,
        'upvoteCount': newCount,
        'priority': newPriority.name,
        'updatedAt': Timestamp.now(),
      });
    });
  }

  // ──────────────────────────────────────────────────────────────
  // GET complaints stream (sorted by upvotes)
  // ──────────────────────────────────────────────────────────────
  Stream<List<ComplaintModel>> getComplaintsStream({String? department}) {
    Query query = _db.collection('complaints')
        .where('isMasterComplaint', isEqualTo: true)
        .orderBy('upvoteCount', descending: true);

    if (department != null) {
      query = query.where('department', isEqualTo: department);
    }

    return query.snapshots().map((snap) =>
        snap.docs.map((d) => ComplaintModel.fromFirestore(d)).toList());
  }

  // ──────────────────────────────────────────────────────────────
  // GET department summary (for department dashboard)
  // ──────────────────────────────────────────────────────────────
  Stream<Map<String, int>> getDepartmentStats() {
    return _db.collection('complaints')
        .where('isMasterComplaint', isEqualTo: true)
        .snapshots()
        .map((snap) {
      final stats = <String, int>{};
      for (final doc in snap.docs) {
        final dept = doc['department'] as String? ?? 'Other';
        stats[dept] = (stats[dept] ?? 0) + 1;
      }
      return stats;
    });
  }

  // ──────────────────────────────────────────────────────────────
  // UPDATE complaint status (admin)
  // ──────────────────────────────────────────────────────────────
  Future<void> updateStatus(String complaintId, ComplaintStatus status) async {
    await _db.collection('complaints').doc(complaintId).update({
      'status': status.name,
      'updatedAt': Timestamp.now(),
    });
  }
}
