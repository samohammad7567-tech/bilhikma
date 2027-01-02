import '../../../../core/enums/assessment_type_enum.dart';
import '../../../../core/network/json_reader.dart';
import 'assessment_status.dart';

class AssessmentSummary {
  const AssessmentSummary._({
    required this.id,
    required this.type,
    required this.status,
    required this.isElectronic,
    this.categorySubjectId,
    this.contentId,
    this.attemptId,
    this.subjectName,
    this.lessonTitle,
    this.title,
    this.statusLabel,
    this.durationMinutes,
    this.maximumScore,
    this.passPercent,
    this.awardedScore,
    this.passed,
    this.locked = false,
    this.opensAt,
    this.closesAt,
  });

  final int id;
  final AssessmentType type;
  final AssessmentStatus status;
  final bool isElectronic;
  final int? categorySubjectId;
  final int? contentId;
  final int? attemptId;
  final String? subjectName;
  final String? lessonTitle;
  final String? title;
  final String? statusLabel;
  final int? durationMinutes;
  final double? maximumScore;
  final double? passPercent;
  final double? awardedScore;
  final bool? passed;
  final bool locked;
  final DateTime? opensAt;
  final DateTime? closesAt;

  AssessmentStatus get displayStatus {
    if (locked) return AssessmentStatus.locked;
    if (isUpcoming) return AssessmentStatus.upcoming;
    return status;
  }

  /// Not open yet: either the server says so or [opensAt] is still ahead.
  bool get isUpcoming =>
      status == AssessmentStatus.upcoming ||
      (_isStartable && (opensAt?.isAfter(DateTime.now()) ?? false));

  /// The window has closed and the student never took this assessment.
  bool get isExpiredUnsubmitted =>
      (closesAt?.isBefore(DateTime.now()) ?? false) &&
      attemptId == null &&
      awardedScore == null &&
      _isStartable;

  bool get _isStartable => switch (status) {
    AssessmentStatus.available ||
    AssessmentStatus.open ||
    AssessmentStatus.inProgress => true,
    _ => false,
  };

  /// Midterm and practice are not bound to a lesson; a lesson quiz needs one.
  bool get _canUseAttemptFlow =>
      type.isSupported &&
      isElectronic &&
      !locked &&
      (!type.isLessonQuiz || contentId != null);

  bool get canOpenQuiz =>
      _canUseAttemptFlow &&
      _isStartable &&
      !isUpcoming &&
      !(closesAt?.isBefore(DateTime.now()) ?? false);

  bool get canViewResult =>
      _canUseAttemptFlow && awardedScore != null && attemptId != null;

  factory AssessmentSummary.fromJson(Map<String, dynamic> json) {
    final int? id = _positiveInt(json['id']);
    if (id == null) throw const FormatException('Invalid assessment ID');

    final AssessmentType type = AssessmentType.fromJson(
      json['type'],
      fallback: AssessmentType.unknown,
    );
    final AssessmentStatus status = AssessmentStatus.fromJson(json['status']);
    final bool locked =
        status == AssessmentStatus.locked || Json.asBool(json['is_locked']);
    final bool showGrade = status == AssessmentStatus.graded && !locked;
    final Map<String, dynamic> subject = Json.asMap(json['subject']);
    final Map<String, dynamic> lesson = Json.asMap(json['lesson']);
    final double? maximum = _score(json['max_score']);
    final double? score = showGrade ? _score(json['my_score']) : null;
    final double? passPercent = _score(json['pass_score']);
    final double? awarded =
        score != null && (maximum == null || score <= maximum) ? score : null;

    return AssessmentSummary._(
      id: id,
      type: type,
      status: status,
      isElectronic: json['kind'] == 'electronic',
      categorySubjectId: _positiveInt(subject['category_subject_id']),
      contentId: type.isLessonQuiz ? _positiveInt(lesson['id']) : null,
      attemptId: _positiveInt(json['attempt_id']),
      subjectName: Json.asOptionalLocalizedString(subject['name']),
      lessonTitle: type.isLessonQuiz
          ? Json.asOptionalLocalizedString(lesson['title'])
          : null,
      title: Json.asOptionalLocalizedString(json['title']),
      statusLabel: Json.asOptionalLocalizedString(json['status_label']),
      durationMinutes: _positiveInt(json['duration_minutes']),
      maximumScore: maximum,
      passPercent: passPercent != null && passPercent <= 100
          ? passPercent
          : null,
      awardedScore: awarded,
      passed: awarded == null ? null : Json.asOptionalBool(json['is_passed']),
      locked: locked,
      opensAt: Json.asDateTime(json['opens_at']),
      closesAt: Json.asDateTime(json['closes_at']),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    if (isElectronic) 'kind': 'electronic',
    'type': type.key,
    'status': status.key,
    'subject': {'category_subject_id': categorySubjectId, 'name': subjectName},
    'lesson': contentId == null
        ? null
        : {'id': contentId, 'title': lessonTitle},
    'attempt_id': attemptId,
    'title': title,
    'status_label': statusLabel,
    'duration_minutes': durationMinutes,
    'max_score': maximumScore,
    'pass_score': passPercent,
    'my_score': awardedScore,
    'is_passed': passed,
    'is_locked': locked,
    'opens_at': opensAt?.toUtc().toIso8601String(),
    'closes_at': closesAt?.toUtc().toIso8601String(),
  };

  static int? _positiveInt(Object? value) {
    final int? number = int.tryParse(Json.asString(value));
    return number != null && number > 0 ? number : null;
  }

  static double? _score(Object? value) {
    final double? number = double.tryParse(Json.asString(value));
    return number != null && number.isFinite && number >= 0 ? number : null;
  }
}
