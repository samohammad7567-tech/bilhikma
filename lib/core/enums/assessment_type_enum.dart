import '../network/json_reader.dart';

enum AssessmentType {
  lessonQuiz('lesson_quiz'),
  practice('practice'),
  midterm('midterm'),
  finalExam('final_exam'),
  unknown('');

  const AssessmentType(this.key);

  final String key;

  bool get isLessonQuiz => this == AssessmentType.lessonQuiz;

  /// Types a student can sit in the app. They all share the lesson quiz
  /// attempt flow; only lesson quizzes are bound to a lesson.
  bool get isSupported => switch (this) {
    AssessmentType.lessonQuiz ||
    AssessmentType.practice ||
    AssessmentType.midterm => true,
    AssessmentType.finalExam || AssessmentType.unknown => false,
  };

  static AssessmentType fromJson(
    Object? value, {
    AssessmentType fallback = AssessmentType.lessonQuiz,
  }) {
    final String? raw = Json.asOptionalString(value)?.toLowerCase();
    if (raw == null) return fallback;

    return AssessmentType.values.firstWhere(
      (AssessmentType type) => type.key == raw,
      orElse: () => AssessmentType.unknown,
    );
  }
}
