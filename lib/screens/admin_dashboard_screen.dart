import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/complaint_model.dart';
import '../utils/theme.dart';
import 'package:fl_chart/fl_chart.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  static const Map<String, Color> _deptColors = {
    'Roads & Infrastructure': Color(0xFF6C63FF),
    'Water Supply': Color(0xFF03DAC6),
    'Electricity Board': Color(0xFFFFB74D),
    'Sanitation': Color(0xFF69F0AE),
    'Public Works': Color(0xFFFF6B6B),
  };

  static const Map<String, int> _deptStats = {
    'Roads & Infrastructure': 18,
    'Water Supply': 12,
    'Electricity Board': 8,
    'Sanitation': 15,
    'Public Works': 6,
  };

  final List<_PriorityItem> _topIssues = [
    _PriorityItem('Large pothole causing accidents', 'Anna Salai, Central', 52, 'CRITICAL', 'Pothole', 'pending'),
    _PriorityItem('Garbage pile on main road', 'MG Road, opp Hospital', 35, 'HIGH', 'Garbage', 'pending'),
    _PriorityItem('No water supply for 3 days', 'Block C, Nehru Nagar', 28, 'HIGH', 'Water Shortage', 'inProgress'),
    _PriorityItem('Street light not working', 'Kamarajar St, T.Nagar', 14, 'MEDIUM', 'Street Light', 'pending'),
    _PriorityItem('Drainage overflow flooding road', 'Valluvar St, Adyar', 8, 'MEDIUM', 'Drainage', 'pending'),
  ];

  @override
  Widget build(BuildContext context) {
    final total = _deptStats.values.fold(0, (a, b) => a + b);

    return Scaffold(
      appBar: AppBar(title: const Text('📊 Department Dashboard')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Row
            Row(
              children: [
                _StatCard(label: 'Total', value: '$total',
                  icon: Icons.campaign, color: AppTheme.primary),
                const SizedBox(width: 10),
                _StatCard(label: 'Pending', value: '42',
                  icon: Icons.hourglass_empty, color: AppTheme.priorityMedium),
                const SizedBox(width: 10),
                _StatCard(label: 'Resolved', value: '17',
                  icon: Icons.check_circle, color: AppTheme.priorityLow),
                const SizedBox(width: 10),
                _StatCard(label: 'Critical', value: '3',
                  icon: Icons.warning, color: AppTheme.priorityHigh),
              ],
            ).animate().fadeIn(),

            const SizedBox(height: 28),
            const Text('Complaints by Department',
              style: TextStyle(color: AppTheme.textPrimary,
                fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),

            // Pie Chart
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: 200,
                    child: PieChart(PieChartData(
                      sections: _deptStats.entries.map((e) {
                        final color = _deptColors[e.key] ?? AppTheme.primary;
                        return PieChartSectionData(
                          value: e.value.toDouble(),
                          color: color,
                          radius: 60,
                          title: '${((e.value / total) * 100).round()}%',
                          titleStyle: const TextStyle(
                            color: Colors.white, fontSize: 12,
                            fontWeight: FontWeight.bold),
                        );
                      }).toList(),
                      centerSpaceRadius: 40,
                      sectionsSpace: 3,
                    )),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: _deptStats.entries.map((e) {
                      final color = _deptColors[e.key] ?? AppTheme.primary;
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 10, height: 10,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Text('${e.key} (${e.value})',
                            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms),

            const SizedBox(height: 28),
            const Text('Top Priority Issues',
              style: TextStyle(color: AppTheme.textPrimary,
                fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),

            // Priority List
            ...List.generate(_topIssues.length, (i) {
              final item = _topIssues[i];
              return _PriorityListTile(item: item)
                  .animate().fadeIn(delay: (i * 80).ms);
            }),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _PriorityItem {
  final String summary;
  final String location;
  final int reporters;
  final String priority;
  final String issueType;
  final String status;
  _PriorityItem(this.summary, this.location, this.reporters, this.priority, this.issueType, this.status);
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(
              color: color, fontSize: 20, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(
              color: AppTheme.textSecondary, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

class _PriorityListTile extends StatelessWidget {
  final _PriorityItem item;
  const _PriorityListTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final pColor = item.priority == 'CRITICAL'
        ? AppTheme.priorityHigh
        : item.priority == 'HIGH'
            ? const Color(0xFFFF8C42)
            : AppTheme.priorityMedium;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: pColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(item.priority,
                  style: TextStyle(color: pColor,
                    fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(item.issueType,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 13, fontWeight: FontWeight.w600)),
              ),
              const Icon(Icons.people, color: AppTheme.textSecondary, size: 14),
              const SizedBox(width: 4),
              Text('${item.reporters}',
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 8),
          Text(item.summary,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.4)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: AppTheme.textSecondary, size: 13),
              const SizedBox(width: 4),
              Expanded(
                child: Text(item.location,
                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: item.status == 'inProgress'
                      ? AppTheme.primary.withOpacity(0.15)
                      : AppTheme.priorityMedium.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.status == 'inProgress' ? 'IN PROGRESS' : 'PENDING',
                  style: TextStyle(
                    color: item.status == 'inProgress' ? AppTheme.primary : AppTheme.priorityMedium,
                    fontSize: 10, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
