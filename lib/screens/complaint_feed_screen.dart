import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/complaint_model.dart';
import '../utils/theme.dart';
import '../widgets/complaint_card.dart';

class ComplaintFeedScreen extends StatefulWidget {
  const ComplaintFeedScreen({super.key});

  @override
  State<ComplaintFeedScreen> createState() => _ComplaintFeedScreenState();
}

class _ComplaintFeedScreenState extends State<ComplaintFeedScreen> {
  String _selectedDepartment = 'All';

  static const List<String> _departments = [
    'All',
    'Roads & Infrastructure',
    'Water Supply',
    'Electricity Board',
    'Sanitation',
    'Public Works',
  ];

  // Demo complaints for showing the UI
  final List<ComplaintModel> _demoComplaints = [
    ComplaintModel(
      id: '1',
      userId: 'demo',
      userDisplayName: 'Rajesh Kumar',
      originalText: 'Anna road la romba periya pothole iruku',
      translatedText: 'There is a very big pothole on Anna Road',
      detectedLanguage: 'tanglish',
      summary: 'Large pothole on Anna Road causing vehicle damage and accidents',
      issueType: 'Pothole',
      location: 'Anna Salai, near Central Bus Stop',
      department: 'Roads & Infrastructure',
      priority: ComplaintPriority.critical,
      status: ComplaintStatus.pending,
      upvoteCount: 52,
      upvotedBy: List.generate(52, (i) => 'user_$i'),
      isMasterComplaint: true,
      mergedFrom: ['dup_1', 'dup_2', 'dup_3'],
      createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      updatedAt: DateTime.now(),
    ),
    ComplaintModel(
      id: '2',
      userId: 'demo',
      userDisplayName: 'Priya Sharma',
      originalText: 'Yahan pe paani 3 din se nahi aaya hai bhai',
      translatedText: 'Water has not come here for 3 days',
      detectedLanguage: 'hinglish',
      summary: 'No water supply for 3 consecutive days in residential area',
      issueType: 'Water Shortage',
      location: 'Block C, Nehru Nagar Colony',
      department: 'Water Supply',
      priority: ComplaintPriority.high,
      status: ComplaintStatus.inProgress,
      upvoteCount: 28,
      upvotedBy: List.generate(28, (i) => 'user_$i'),
      isMasterComplaint: true,
      mergedFrom: ['dup_4'],
      createdAt: DateTime.now().subtract(const Duration(hours: 12)),
      updatedAt: DateTime.now(),
    ),
    ComplaintModel(
      id: '3',
      userId: 'demo',
      userDisplayName: 'Anitha Devi',
      originalText: 'தெரு விளக்கு 2 வாரமாக எரியவில்லை',
      translatedText: 'Street light has not been working for 2 weeks',
      detectedLanguage: 'ta',
      summary: 'Street light not working for 2 weeks, safety concern at night',
      issueType: 'Street Light',
      location: 'Kamarajar Street, T. Nagar',
      department: 'Electricity Board',
      priority: ComplaintPriority.medium,
      status: ComplaintStatus.pending,
      upvoteCount: 14,
      upvotedBy: List.generate(14, (i) => 'user_$i'),
      isMasterComplaint: true,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      updatedAt: DateTime.now(),
    ),
    ComplaintModel(
      id: '4',
      userId: 'demo',
      userDisplayName: 'Vikram Singh',
      originalText: 'सड़क पर कूड़े का ढेर लगा हुआ है',
      translatedText: 'There is a pile of garbage on the road',
      detectedLanguage: 'hi',
      summary: 'Large garbage pile on main road, causing health hazard',
      issueType: 'Garbage',
      location: 'MG Road, opposite Government Hospital',
      department: 'Sanitation',
      priority: ComplaintPriority.high,
      status: ComplaintStatus.pending,
      upvoteCount: 35,
      upvotedBy: List.generate(35, (i) => 'user_$i'),
      isMasterComplaint: true,
      mergedFrom: ['dup_5', 'dup_6'],
      createdAt: DateTime.now().subtract(const Duration(hours: 18)),
      updatedAt: DateTime.now(),
    ),
    ComplaintModel(
      id: '5',
      userId: 'demo',
      userDisplayName: 'Meena R',
      originalText: 'Drainage overflow aagiduchu, road ellam water',
      translatedText: 'Drainage overflow happened, entire road is flooded',
      detectedLanguage: 'tanglish',
      summary: 'Drainage overflow flooding residential road',
      issueType: 'Drainage',
      location: 'Valluvar Street, Adyar',
      department: 'Public Works',
      priority: ComplaintPriority.medium,
      status: ComplaintStatus.pending,
      upvoteCount: 8,
      upvotedBy: List.generate(8, (i) => 'user_$i'),
      isMasterComplaint: true,
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now(),
    ),
  ];

  List<ComplaintModel> get _filteredComplaints {
    if (_selectedDepartment == 'All') return _demoComplaints;
    return _demoComplaints
        .where((c) => c.department == _selectedDepartment)
        .toList();
  }

  void _handleUpvote(String id) {
    setState(() {
      // In demo: just show a message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Upvoted! In live mode this syncs in real-time via Firebase.'),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final complaints = _filteredComplaints;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🏙️ Complaint Feed'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: _DepartmentFilterBar(
            departments: _departments,
            selected: _selectedDepartment,
            onSelect: (d) => setState(() => _selectedDepartment = d),
          ),
        ),
      ),
      body: complaints.isEmpty
          ? const _EmptyState()
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: complaints.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) {
                return ComplaintCard(
                  complaint: complaints[i],
                  currentUserId: 'demo_user',
                  onUpvote: () => _handleUpvote(complaints[i].id),
                ).animate().fadeIn(delay: (i * 80).ms).slideY(begin: 0.1);
              },
            ),
    );
  }
}

class _DepartmentFilterBar extends StatelessWidget {
  final List<String> departments;
  final String selected;
  final Function(String) onSelect;

  const _DepartmentFilterBar({
    required this.departments,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: departments.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final dept = departments[i];
          final isSelected = dept == selected;
          return GestureDetector(
            onTap: () => onSelect(dept),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : AppTheme.bgCard,
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: isSelected ? AppTheme.primary : const Color(0xFF2A2A4A)),
              ),
              child: Center(
                child: Text(
                  dept,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 72, color: AppTheme.textSecondary),
          const SizedBox(height: 16),
          const Text('No complaints in this department',
            style: TextStyle(color: AppTheme.textPrimary,
              fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          const Text('Select "All" to see all complaints',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
        ],
      ).animate().fadeIn(),
    );
  }
}
