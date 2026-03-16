import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000/api';
  static String get authLogin => '$baseUrl/auth/login';
  static String get authRegister => '$baseUrl/auth/register';
  static String get authMe => '$baseUrl/auth/me';

  static String get notes => '$baseUrl/notes';
  static String get assignments => '$baseUrl/assignments';
  static String get attendance => '$baseUrl/attendance';
  static String get chat => '$baseUrl/chat';
}
