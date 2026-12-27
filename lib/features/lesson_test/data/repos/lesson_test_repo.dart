import '../data_source/lesson_test_data_source.dart';
import '../models/lesson_test_model.dart';
import '../models/question_start_model.dart';
import '../models/quiz_attempt_model.dart';
import '../models/quiz_save_result_model.dart';

class LessonTestRepo {
  const LessonTestRepo({this.dataSource = const LessonTestDataSource()});

  final LessonTestDataSource dataSource;

  Future<LessonTestModel> fetchQuiz(int contentId) =>
      dataSource.fetchQuiz(contentId);

  Future<LessonTestModel> fetchAssessment(int assessmentId) =>
      dataSource.fetchAssessment(assessmentId);

  Future<QuizAttemptModel> startAttempt(int quizId) =>
      dataSource.startAttempt(quizId);

  Future<QuestionStartModel> startQuestion(int attemptId, String questionId) =>
      dataSource.startQuestion(attemptId, questionId);

  Future<QuizSaveResultModel> saveAnswers(
    int attemptId,
    Map<String, Map<String, dynamic>> answers,
  ) => dataSource.saveAnswers(attemptId, answers);

  Future<QuizAttemptModel> submitAttempt(
    int attemptId,
    Map<String, Map<String, dynamic>> answers,
  ) => dataSource.submitAttempt(attemptId, answers);

  Future<QuizAttemptModel> fetchAttempt(int attemptId) =>
      dataSource.fetchAttempt(attemptId);

  Future<List<QuizAttemptModel>> fetchMyAttempts(int quizId) =>
      dataSource.fetchMyAttempts(quizId);

  Future<int> fetchCategorySubjectId(int contentId) =>
      dataSource.fetchCategorySubjectId(contentId);
}
