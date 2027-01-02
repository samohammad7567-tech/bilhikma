import '../../../../core/network/json_reader.dart';

enum AssessmentStatus {
  available('available'),
  inProgress('in_progress'),
  pendingReview('pending_review'),
  graded('graded'),
  upcoming('upcoming'),
  open('open'),
  locked('locked'),
  unknown('');

  const AssessmentStatus(this.key);

  final String key;

  static AssessmentStatus fromJson(Object? value) =>
      switch (Json.asOptionalString(value)?.toLowerCase()) {
        final String key => values.firstWhere(
          (AssessmentStatus status) => status.key == key,
          orElse: () => unknown,
        ),
        null => unknown,
      };
}
