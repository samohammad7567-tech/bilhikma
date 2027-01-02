import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/enums/assessment_type_enum.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../data/models/assessment_status.dart';
import '../refactor/assessment_design.dart';
import '../refactor/assessment_labels.dart';

class AssessmentBadge extends StatelessWidget {
  const AssessmentBadge.type(this.type, {this.onHero = false, super.key})
    : status = null,
      fallbackLabel = null;

  const AssessmentBadge.status(this.status, {this.fallbackLabel, super.key})
    : type = null,
      onHero = false;

  final AssessmentType? type;
  final AssessmentStatus? status;
  final String? fallbackLabel;
  final bool onHero;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final (Color background, Color foreground) = switch ((type, status)) {
      (final type?, _) => _typeColors(type, design),
      (_, AssessmentStatus.pendingReview) => (
        const Color(0xff805212),
        Colors.white,
      ),
      (_, AssessmentStatus.graded) => (const Color(0xff184F59), Colors.white),
      (
        _,
        AssessmentStatus.available ||
            AssessmentStatus.locked ||
            AssessmentStatus.open ||
            AssessmentStatus.inProgress,
      ) =>
        (design.dark ? design.action : const Color(0xff89A989), Colors.white),
      _ => (design.paper, design.ink),
    };
    final label =
        status == AssessmentStatus.unknown &&
            fallbackLabel != null &&
            context.locale.languageCode == 'ar'
        ? fallbackLabel!
        : (type?.labelKey ?? status!.labelKey).tr();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(type == null ? 4 : 50),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 5,
          children: [
            if (status == AssessmentStatus.locked)
              AppIcon(
                asset: AssessmentDesign.asset('lock.svg'),
                size: 12,
                color: foreground,
              ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: design.text(8, line: 15, color: foreground),
            ),
          ],
        ),
      ),
    );
  }

  (Color, Color) _typeColors(AssessmentType type, AssessmentDesign design) {
    final hue = switch (type) {
      AssessmentType.practice => const Color(0xff4F2C2C),
      AssessmentType.lessonQuiz => const Color(0xff405948),
      AssessmentType.midterm => const Color(0xff184F59),
      AssessmentType.finalExam => const Color(0xff006460),
      AssessmentType.unknown => const Color(0xff2B3B2B),
    };
    final base = onHero || design.dark
        ? Colors.white
        : Color.alphaBlend(Colors.white60, design.sand);
    return (Color.alphaBlend(hue.withValues(alpha: .2), base), hue);
  }
}
