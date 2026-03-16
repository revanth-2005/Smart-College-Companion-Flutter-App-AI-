import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_college/core/constants/api_constants.dart';
import 'package:smart_college/core/constants/app_colors.dart';
import 'package:smart_college/core/services/api_service.dart';
import 'package:smart_college/core/widgets/glass_container.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _userName = "Student";
  List<dynamic> _attendanceRecords = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    setState(() => _isLoading = true);
    try {
      final userRes = await ApiService().get('${ApiConstants.baseUrl}/auth/me');
      if (userRes.statusCode == 200) {
        final userData = jsonDecode(userRes.body);
        _userName = userData['name'] ?? "Student";
      }

      final attendanceRes = await ApiService().get(ApiConstants.attendance);
      if (attendanceRes.statusCode == 200) {
        _attendanceRecords = jsonDecode(attendanceRes.body);
      }
    } catch (e) {
      debugPrint("Error fetching dashboard data: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Dynamic Background
          _buildBackground(context),

          // Main Content
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        _buildHeader(context),
                        const SizedBox(height: 24),

                        // Quote of the Day (Glass Card)
                        _buildQuoteCard(context),
                        const SizedBox(height: 24),

                        // Section Title
                        Text(
                          "Overview",
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimaryLight,
                              ),
                        ).animate().fadeIn().slideX(begin: -0.1),
                        const SizedBox(height: 16),

                        // Dynamic Attendance Records
                        if (_attendanceRecords.isNotEmpty)
                          SizedBox(
                            height: 160,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: _attendanceRecords.length,
                              itemBuilder: (context, index) {
                                final record = _attendanceRecords[index];
                                final int attended =
                                    record['classesAttended'] ?? 0;
                                final int total = record['totalClasses'] ?? 0;
                                final int percentage = total > 0
                                    ? ((attended / total) * 100).round()
                                    : 0;

                                Color cardColor = AppColors.success;
                                if (percentage < 75)
                                  cardColor = AppColors.error;
                                else if (percentage < 85)
                                  cardColor = AppColors.warning;

                                return Padding(
                                  padding: const EdgeInsets.only(right: 16),
                                  child: SizedBox(
                                    width: 160,
                                    child: _buildAttendanceCard(
                                      context,
                                      record['subject'] ?? "Subject",
                                      percentage,
                                      cardColor,
                                      Icons.book,
                                    ),
                                  ),
                                );
                              },
                            ),
                          )
                        else
                          const Text(
                            "No attendance records found. Focus on your classes!",
                            style: TextStyle(color: Colors.grey),
                          ),

                        const SizedBox(height: 16),

                        // Action Cards Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionCard(
                                context,
                                "Assignments",
                                Icons.assignment_turned_in,
                                const Color(0xFF6C63FF),
                                route: '/assignments',
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildActionCard(
                                context,
                                "Smart Notes",
                                Icons.note_alt_outlined,
                                AppColors.secondary,
                                route: '/notes',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // AI Assistant Teaser
                        _buildAIChatTeaser(context),

                        const SizedBox(
                          height: 100,
                        ), // Bottom padding for nav bar
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackground(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4F7FF), Color(0xFFFFFFFF)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withOpacity(0.05),
              ),
            ),
          ),
          Positioned(
            top: 100,
            left: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withOpacity(0.05),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // get first name
    final firstName = _userName.split(" ").first;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hello, $firstName",
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryLight,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Welcome Back",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 24,
            foregroundImage: const NetworkImage(
              'https://i.pravatar.cc/150?img=12', // Placeholder avatar
            ),
            backgroundColor: Colors.white,
            child: const Icon(Icons.person, color: AppColors.primary),
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: -0.2);
  }

  Widget _buildQuoteCard(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(24),
      color: AppColors.primary, // Base tint
      opacity: 0.85, // Stronger opacity for readability
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.amber,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "Daily Motivation",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            "\"The only way to do great work is to love what you do.\"",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "- Steve Jobs",
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale(delay: 200.ms);
  }

  Widget _buildAttendanceCard(
    BuildContext context,
    String subject,
    int percentage,
    Color color,
    IconData icon,
  ) {
    return GlassContainer(
      opacity: 0.6,
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (percentage < 75)
                Icon(Icons.warning_amber_rounded, color: color, size: 18),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            subject,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: AppColors.textPrimaryLight,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$percentage%",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                  height: 1,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                "att",
                style: TextStyle(fontSize: 12, color: Colors.grey, height: 1.5),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: color.withOpacity(0.1),
              color: color,
              minHeight: 6,
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: 0.1, delay: 300.ms);
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color, {
    String? route,
  }) {
    return GestureDetector(
      onTap: () {
        if (route != null) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          context.push(route).then((_) {
            _fetchDashboardData();
          });
        }
      },
      child: GlassContainer(
        opacity: 0.6,
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: color,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ).animate().fadeIn().slideY(begin: 0.1, delay: 400.ms),
    );
  }

  Widget _buildAIChatTeaser(BuildContext context) {
    return GestureDetector(
      onTap: () => context.go('/chat'),
      child: Container(
        height: 140,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF2E3192), Color(0xFF1BFFFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2E3192).withOpacity(0.4),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Decorative circles
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.1),
                ),
              ),
            ),
            Positioned(
              left: 20, // Content
              top: 20,
              bottom: 20,
              right: 120, // Leave space for robot image
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "NEW FEATURES",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Try AI Assistant",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Smart answers for your studies",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            // Robot Icon / Image
            Positioned(
              right: 20,
              bottom: 10,
              child: Icon(
                Icons.smart_toy_rounded,
                size: 80,
                color: Colors.white.withOpacity(0.2),
              ),
            ),
            Positioned(
              right: 30,
              bottom: 20,
              child: Icon(
                Icons.smart_toy_outlined,
                size: 80,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ).animate().fadeIn().slideY(begin: 0.2, delay: 500.ms),
    );
  }
}
