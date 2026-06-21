import 'package:flutter/foundation.dart';

import '../models/ai_health.dart';
import '../models/ai_models.dart';
import '../models/auth_session.dart';
import '../models/course_models.dart';
import '../models/exam_models.dart';
import '../models/recommendation.dart';
import 'hango_api.dart';
import 'secure_session_store.dart';

class AppState extends ChangeNotifier {
  final SecureSessionStore _store = SecureSessionStore();

  AuthSession? session;
  bool isBooting = true;
  String baseUrl = 'http://localhost:8080';

  late HangoApi api = HangoApi(baseUrl: baseUrl);

  bool get isAuthenticated => session?.token.isNotEmpty == true;

  Future<void> restoreSession() async {
    baseUrl = await _store.readBaseUrl() ?? baseUrl;
    session = await _store.readSession();
    api = HangoApi(baseUrl: baseUrl, token: session?.token);
    isBooting = false;
    notifyListeners();
  }

  Future<void> setBaseUrl(String value) async {
    final normalized =
        value.trim().isEmpty ? 'http://localhost:8080' : value.trim();
    baseUrl = normalized;
    api.baseUrl = normalized;
    await _store.saveBaseUrl(normalized);
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final next = await api.login(email: email.trim(), password: password);
    await _acceptSession(next);
  }

  Future<void> register(String fullName, String email, String password) async {
    final next = await api.register(
      fullName: fullName.trim(),
      email: email.trim(),
      password: password,
    );
    await _acceptSession(next);
  }

  Future<void> _acceptSession(AuthSession next) async {
    session = next;
    api.token = next.token;
    await _store.saveSession(next);
    notifyListeners();
  }

  Future<void> logout() async {
    session = null;
    api.token = null;
    await _store.clearSession();
    notifyListeners();
  }

  Future<List<Exam>> fetchExams() => api.listExams();
  Future<List<CourseSummary>> fetchCourses() => api.listCourses();
  Future<CourseDetail> fetchCourseDetail(int courseId) =>
      api.courseDetail(courseId);
  Future<ExamAttempt> startExam(int examId) => api.startExam(examId);
  Future<ExamResult> submitExam(int attemptId, Map<int, String?> answers) {
    return api.submitExam(attemptId: attemptId, answers: answers);
  }

  Future<List<ExamAttempt>> fetchHistory() => api.history();
  Future<List<CourseRecommendation>> fetchRecommendations() =>
      api.recommendations();
  Future<List<AiConversation>> fetchConversations() => api.conversations();
  Future<AiHealth> checkAiStatus() => api.aiStatus();

  Future<SendMessageResponse> sendAiMessage({
    required int lessonId,
    required String message,
    int? conversationId,
  }) {
    return api.sendMessage(
      lessonId: lessonId,
      message: message,
      conversationId: conversationId,
    );
  }
}
