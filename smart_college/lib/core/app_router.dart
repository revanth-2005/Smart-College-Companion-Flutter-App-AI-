import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_college/features/auth/login_screen.dart';
import 'package:smart_college/features/auth/register_screen.dart';
import 'package:smart_college/features/dashboard/dashboard_screen.dart';
import 'package:smart_college/features/dashboard/main_screen.dart';
import 'package:smart_college/features/attendance/attendance_screen.dart';
import 'package:smart_college/features/chatbot/chat_screen.dart';
import 'package:smart_college/features/profile/profile_screen.dart';
import 'package:smart_college/features/assignments/assignments_screen.dart';
import 'package:smart_college/features/notes/notes_screen.dart';
import 'package:smart_college/features/notes/note_detail_screen.dart';
import 'package:smart_college/features/assignments/assignment_detail_screen.dart';

class AppRouter {
  // Private navigator keys
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login', // Start at login
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainScreen(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/attendance',
            builder: (context, state) => const AttendanceScreen(),
          ),
          GoRoute(
            path: '/chat',
            builder: (context, state) => const ChatScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/assignments',
        builder: (context, state) => const AssignmentsScreen(),
      ),
      GoRoute(path: '/notes', builder: (context, state) => const NotesScreen()),
      GoRoute(
        path: '/note-detail',
        builder: (context, state) => const NoteDetailScreen(),
      ),
      GoRoute(
        path: '/assignment-detail',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AssignmentDetailScreen(assignment: extra);
        },
      ),
    ],
  );
}
