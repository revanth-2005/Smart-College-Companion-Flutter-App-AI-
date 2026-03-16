import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_college/core/constants/app_colors.dart';
import 'package:smart_college/core/widgets/glass_container.dart';
import 'package:smart_college/core/services/api_service.dart';
import 'package:smart_college/core/constants/api_constants.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  List<dynamic> _assignments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAssignments();
  }

  Future<void> _fetchAssignments() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService().get(ApiConstants.assignments);
      if (res.statusCode == 200) {
        setState(() {
          _assignments = jsonDecode(res.body);
        });
      }
    } catch (e) {
      debugPrint("Error fetching assignments: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteAssignment(String id) async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService().delete('${ApiConstants.assignments}/$id');
      if (res.statusCode == 200) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Assignment deleted')));
          _fetchAssignments();
        }
      } else {
        throw Exception('Failed to delete assignment');
      }
    } catch (e) {
      debugPrint("Error deleting assignment: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingAssignments = _assignments
        .where((a) => a['status'] != 'completed')
        .toList();
    final completedAssignments = _assignments
        .where((a) => a['status'] == 'completed')
        .toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Assignments",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
      ),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFE3F2FD), Colors.white],
              ),
            ),
          ),
          SafeArea(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      _buildSectionTitle("Pending"),
                      const SizedBox(height: 12),
                      if (pendingAssignments.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: Text(
                            "No pending assignments! 🎉",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ...pendingAssignments.map((assignment) {
                        return _buildAssignmentCard(
                          assignment,
                          priority: assignment['status'] == 'overdue'
                              ? 'High'
                              : 'Medium',
                          color: assignment['status'] == 'overdue'
                              ? AppColors.error
                              : AppColors.warning,
                        );
                      }),

                      const SizedBox(height: 24),
                      _buildSectionTitle("Completed"),
                      const SizedBox(height: 12),
                      if (completedAssignments.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: Text(
                            "No completed assignments yet.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ...completedAssignments.map((assignment) {
                        return _buildAssignmentCard(
                          assignment,
                          priority: "Done",
                          color: Colors.grey,
                          isCompleted: true,
                        );
                      }),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await context.push('/assignment-detail');
          if (result == true) {
            _fetchAssignments();
          }
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return "No due date";
    try {
      final date = DateTime.parse(dateStr);
      return "${date.day}/${date.month}/${date.year}";
    } catch (e) {
      return dateStr;
    }
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimaryLight,
      ),
    ).animate().fadeIn().slideX(begin: -0.1);
  }

  Widget _buildAssignmentCard(
    Map<String, dynamic> assignment, {
    required String priority,
    required Color color,
    bool isCompleted = false,
  }) {
    final title = assignment['title'] ?? 'No Title';
    final subject = assignment['subject'] ?? 'No Subject';
    final dueDate = _formatDate(assignment['dueDate']);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: GestureDetector(
        onTap: () async {
          final result = await context.push(
            '/assignment-detail',
            extra: assignment,
          );
          if (result == true) {
            _fetchAssignments();
          }
        },
        child: GlassContainer(
          color: Colors.white,
          opacity: isCompleted ? 0.5 : 0.8,
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: color.withOpacity(0.5)),
                    ),
                    child: Text(
                      priority,
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_horiz, color: Colors.grey[400]),
                    onSelected: (value) {
                      if (value == 'delete') {
                        _deleteAssignment(assignment['_id']);
                      }
                    },
                    itemBuilder: (BuildContext context) => [
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isCompleted ? Colors.grey : AppColors.textPrimaryLight,
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subject,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    dueDate,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ).animate().fadeIn().slideY(begin: 0.1),
    );
  }
}
