// Complaint Model — standalone (no Firebase dependency)

enum ComplaintStatus { pending, inProgress, resolved, rejected }
enum ComplaintPriority { low, medium, high, critical }

class ComplaintModel {
  final String id;
  final String userId;
  final String userDisplayName;
  final String originalText;
  final String translatedText;
  final String detectedLanguage;
  final String summary;
  final String issueType;
  final String location;
  final String department;
  final String? imageUrl;
  final String? voiceUrl;
  final String? transcribedVoice;
  final ComplaintPriority priority;
  final ComplaintStatus status;
  final int upvoteCount;
  final List<String> upvotedBy;
  final String? clusterGroupId;
  final bool isMasterComplaint;
  final List<String> mergedFrom;
  final DateTime createdAt;
  final DateTime updatedAt;

  ComplaintModel({
    required this.id,
    required this.userId,
    required this.userDisplayName,
    required this.originalText,
    required this.translatedText,
    required this.detectedLanguage,
    required this.summary,
    required this.issueType,
    required this.location,
    required this.department,
    this.imageUrl,
    this.voiceUrl,
    this.transcribedVoice,
    this.priority = ComplaintPriority.low,
    this.status = ComplaintStatus.pending,
    this.upvoteCount = 1,
    this.upvotedBy = const [],
    this.clusterGroupId,
    this.isMasterComplaint = true,
    this.mergedFrom = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  String get priorityLabel {
    switch (priority) {
      case ComplaintPriority.critical: return 'CRITICAL';
      case ComplaintPriority.high: return 'HIGH';
      case ComplaintPriority.medium: return 'MEDIUM';
      case ComplaintPriority.low: return 'LOW';
    }
  }

  static ComplaintPriority computePriority(int upvotes) {
    if (upvotes >= 50) return ComplaintPriority.critical;
    if (upvotes >= 20) return ComplaintPriority.high;
    if (upvotes >= 5) return ComplaintPriority.medium;
    return ComplaintPriority.low;
  }
}
