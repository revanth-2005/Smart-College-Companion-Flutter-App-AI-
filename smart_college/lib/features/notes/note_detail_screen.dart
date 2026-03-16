import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_college/core/constants/app_colors.dart';
import 'package:smart_college/core/constants/api_constants.dart';
import 'package:smart_college/core/services/api_service.dart';
import 'package:smart_college/core/services/gemini_service.dart';
import 'package:smart_college/core/widgets/glass_container.dart';

class NoteDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? note;
  const NoteDetailScreen({super.key, this.note});

  @override
  ConsumerState<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends ConsumerState<NoteDetailScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  bool _isSummarizing = false;
  bool _isSaving = false;
  String? _summary;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!['title'] ?? '';
      _contentController.text = widget.note!['content'] ?? '';
      _subjectController.text = widget.note!['subject'] ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _subjectController.dispose();
    super.dispose();
  }

  void _summarizeNote() async {
    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter some content to summarize")),
      );
      return;
    }

    setState(() => _isSummarizing = true);

    final prompt =
        "Summarize the following study notes in bullet points:\n\n$content";
    final response = await ref.read(geminiServiceProvider).sendMessage(prompt);

    setState(() {
      _isSummarizing = false;
      _summary = response;
    });
  }

  void _saveNote() async {
    if (_titleController.text.isEmpty ||
        _contentController.text.isEmpty ||
        _subjectController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    setState(() => _isSaving = true);

    try {
      final body = {
        'title': _titleController.text.trim(),
        'content': _contentController.text.trim(),
        'subject': _subjectController.text.trim(),
        'color': '#FFFFFF', // Default color for now
      };

      if (widget.note == null) {
        // Create
        final res = await ApiService().post(ApiConstants.notes, body: body);
        if (res.statusCode == 201) {
          if (mounted) context.pop(true);
        } else {
          throw Exception(
            'Failed to create: ${jsonDecode(res.body)["message"]}',
          );
        }
      } else {
        // Update
        final id = widget.note!['_id'];
        final res = await ApiService().put(
          '${ApiConstants.notes}/$id',
          body: body,
        );
        if (res.statusCode == 200) {
          if (mounted) context.pop(true);
        } else {
          throw Exception(
            'Failed to update: ${jsonDecode(res.body)["message"]}',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          widget.note == null ? "New Note" : "Edit Note",
          style: const TextStyle(color: Colors.white),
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
        actions: [
          IconButton(
            onPressed: _summarizeNote,
            icon: const Icon(Icons.auto_awesome),
            tooltip: "Summarize with AI",
          ),
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              ),
            )
          else
            IconButton(onPressed: _saveNote, icon: const Icon(Icons.check)),
        ],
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  GlassContainer(
                    color: Colors.white,
                    opacity: 0.9,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        TextField(
                          controller: _subjectController,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                          decoration: InputDecoration(
                            hintText: "Add Subject...",
                            hintStyle: TextStyle(color: Colors.grey[500]),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                        const Divider(height: 16),
                        TextField(
                          controller: _titleController,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryLight,
                          ),
                          decoration: InputDecoration(
                            hintText: "Note Title",
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                        const Divider(height: 16),
                        TextField(
                          controller: _contentController,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 1.5,
                            color: AppColors.textPrimaryLight,
                          ),
                          maxLines: null,
                          minLines: 10,
                          decoration: InputDecoration(
                            hintText: "Start typing your notes here...",
                            hintStyle: TextStyle(color: Colors.grey[400]),
                            border: InputBorder.none,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_isSummarizing)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: CircularProgressIndicator(),
                    ),

                  if (_summary != null) ...[
                    const SizedBox(height: 24),
                    GlassContainer(
                      color: AppColors.secondary.withOpacity(0.1),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.stars,
                                color: AppColors.secondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "AI Summary",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.secondaryDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _summary!,
                            style: const TextStyle(fontSize: 15, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
