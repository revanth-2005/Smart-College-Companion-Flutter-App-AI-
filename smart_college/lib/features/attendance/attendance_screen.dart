import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_college/core/constants/app_colors.dart';
import 'package:smart_college/core/widgets/glass_container.dart';
import 'package:smart_college/core/services/api_service.dart';
import 'package:smart_college/core/constants/api_constants.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  List<dynamic> _attendanceList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAttendance();
  }

  Future<void> _fetchAttendance() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService().get(ApiConstants.attendance);
      if (res.statusCode == 200) {
        setState(() {
          _attendanceList = jsonDecode(res.body);
        });
      }
    } catch (e) {
      debugPrint("Error fetching attendance: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("Attendance Tracker"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE3F2FD), Colors.white],
              ),
            ),
          ),

          // Content
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _attendanceList.isEmpty
                ? const Center(
                    child: Text(
                      "No attendance records to show.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    children: [
                      _buildSummaryHeader(),
                      const SizedBox(height: 24),

                      Text(
                        "Detailed Breakdown",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimaryLight,
                        ),
                      ).animate().fadeIn(),
                      const SizedBox(height: 16),

                      ..._attendanceList.asMap().entries.map((entry) {
                        int idx = entry.key;
                        var record = entry.value;

                        int attended = record['classesAttended'] ?? 0;
                        int total = record['totalClasses'] ?? 0;
                        int percentage = total > 0
                            ? ((attended / total) * 100).round()
                            : 0;
                        String subject = record['subject'] ?? 'Unknown';

                        Color color = AppColors.success;
                        if (percentage < 75)
                          color = AppColors.error;
                        else if (percentage < 85)
                          color = AppColors.warning;

                        return _buildAttendanceItem(
                          subject,
                          percentage,
                          attended,
                          total,
                          color,
                          idx + 1,
                        );
                      }).toList(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryHeader() {
    int totalAttended = 0;
    int totalOverall = 0;

    for (var record in _attendanceList) {
      totalAttended += (record['classesAttended'] ?? 0) as int;
      totalOverall += (record['totalClasses'] ?? 0) as int;
    }

    double overallPercentage = totalOverall > 0
        ? (totalAttended / totalOverall) * 100
        : 0;

    return GlassContainer(
      color: AppColors.primary,
      opacity: 0.9,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const Text(
            "Overall Attendance",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "${overallPercentage.toStringAsFixed(1)}%",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
              letterSpacing: -1,
            ),
          ).animate().fadeIn().scale(),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              overallPercentage >= 75
                  ? "You are doing great! 🎉"
                  : "Need to improve! ⚠️",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.2);
  }

  Widget _buildAttendanceItem(
    String subject,
    int percentage,
    int attended,
    int total,
    Color color,
    int index,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        color: Colors.white,
        opacity: 0.7,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimaryLight,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$attended/$total Classes Attended",
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: color.withOpacity(0.2), width: 3),
                  ),
                  child: Center(
                    child: Text(
                      "$percentage%",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: color,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: percentage / 100,
                backgroundColor: color.withOpacity(0.1),
                color: color,
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(
      begin: 0.1,
      delay: Duration(milliseconds: 100 * index), // Safe value now
    );
  }
}
