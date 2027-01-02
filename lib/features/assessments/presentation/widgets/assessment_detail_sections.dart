import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/lang_keys.dart';
import '../../../../core/themes/app_colors.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../data/models/assessment_summary.dart';
import '../refactor/assessment_design.dart';
import '../refactor/assessment_labels.dart';

class AssessmentMetrics extends StatelessWidget {
  const AssessmentMetrics({
    this.questionCount,
    this.maximumScore,
    this.passPercent,
    super.key,
  });

  final int? questionCount;
  final double? maximumScore;
  final double? passPercent;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final metrics = <(String, String, String)>[
      if (questionCount case final count?)
        (
          LangKeys.questionsCount.tr(),
          assessmentNumber(context, count),
          'numbered.svg',
        ),
      if (maximumScore case final maximum?)
        (
          LangKeys.quizTotalScore.tr(),
          assessmentNumber(context, maximum),
          'total.svg',
        ),
      if (passPercent case final percent?)
        (
          LangKeys.passThreshold.tr(),
          NumberFormat.percentPattern(
            context.locale.toLanguageTag(),
          ).format(percent / 100),
          'verified.svg',
        ),
    ];
    if (metrics.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (_, constraints) {
        final minWidth = MediaQuery.textScalerOf(context).scale(98);
        final columns = ((constraints.maxWidth + 8) / (minWidth + 8))
            .floor()
            .clamp(1, metrics.length);
        final width = (constraints.maxWidth - 8 * (columns - 1)) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (label, value, icon) in metrics)
              Container(
                width: width,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
                decoration: BoxDecoration(
                  color: design.paper,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 32),
                      child: Text(
                        value,
                        textAlign: TextAlign.center,
                        style: design.text(20, line: 26),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 4,
                      children: [
                        AppIcon(
                          asset: AssessmentDesign.asset(icon),
                          size: 20,
                          color: design.accent,
                        ),
                        Flexible(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: design.text(
                              10,
                              line: 18,
                              color: design.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class AssessmentDetailPanel extends StatelessWidget {
  const AssessmentDetailPanel({
    required this.icon,
    required this.title,
    required this.child,
    this.isInstructions = false,
    this.iconSize = 20,
    super.key,
  });

  final String icon;
  final String title;
  final Widget child;
  final bool isInstructions;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isInstructions && !design.dark
            ? const Color(0xffECE4D5)
            : design.paper,
        border: isInstructions
            ? Border.all(
                color: design.dark ? design.outline : const Color(0x80C0A572),
              )
            : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: isInstructions
                ? const EdgeInsets.fromLTRB(14, 9, 14, 3)
                : const EdgeInsets.fromLTRB(14, 10, 14, 4),
            child: Row(
              spacing: isInstructions ? 3 : 10,
              children: [
                AppIcon(
                  asset: AssessmentDesign.asset(icon),
                  size: iconSize,
                  color: design.accent,
                ),
                Expanded(
                  child: Text(
                    title,
                    style: design.text(16, line: isInstructions ? 23 : 24),
                  ),
                ),
              ],
            ),
          ),
          if (!isInstructions)
            Divider(
              height: 1,
              thickness: 1,
              color: design.outline.withValues(alpha: .65),
            ),
          Padding(
            padding: isInstructions
                ? const EdgeInsets.fromLTRB(14, 0, 14, 9)
                : const EdgeInsets.fromLTRB(14, 4, 14, 10),
            child: child,
          ),
        ],
      ),
    );
  }
}

class AssessmentDetailRow extends StatelessWidget {
  const AssessmentDetailRow({
    required this.label,
    required this.value,
    super.key,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Expanded(
          child: Text(
            label,
            style: design.text(13, line: 22, weight: FontWeight.w400),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: design.text(13, line: 22, color: design.accent),
          ),
        ),
      ],
    );
  }
}

class AssessmentSchedule extends StatelessWidget {
  const AssessmentSchedule({
    required this.assessment,
    this.durationMinutes,
    super.key,
  });

  final AssessmentSummary assessment;
  final int? durationMinutes;

  @override
  Widget build(BuildContext context) {
    final duration = durationMinutes ?? assessment.durationMinutes;
    final opens = assessment.opensAt;
    final closes = assessment.closesAt;
    return AssessmentDetailPanel(
      icon: 'timelapse.svg',
      iconSize: 24,
      title: LangKeys.assessmentSchedule.tr(),
      child: Column(
        spacing: 8,
        children: [
          if (duration != null)
            _ScheduleEntry(
              icon: 'schedule_clock.svg',
              rows: [
                AssessmentDetailRow(
                  label: LangKeys.assessmentDuration.tr(),
                  value: LangKeys.minuteCount.tr(
                    namedArgs: {'count': assessmentNumber(context, duration)},
                  ),
                ),
              ],
            ),
          if (duration != null && (opens != null || closes != null))
            Divider(
              height: 1,
              thickness: 1,
              color: AssessmentDesign(context).outline.withValues(alpha: .65),
            ),
          if (opens != null || closes != null)
            _ScheduleEntry(
              icon: 'timer.svg',
              rows: [
                if (opens != null)
                  AssessmentDetailRow(
                    label: LangKeys.assessmentOpensAt.tr(),
                    value: _scheduleDateTime(context, opens),
                  ),
                if (closes != null)
                  AssessmentDetailRow(
                    label: LangKeys.assessmentClosesAt.tr(),
                    value: _scheduleDateTime(context, closes),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  String _scheduleDateTime(BuildContext context, DateTime date) {
    final locale = context.locale.toLanguageTag();
    final local = date.toLocal();
    final time = MediaQuery.alwaysUse24HourFormatOf(context)
        ? DateFormat('HH:mm', locale).format(local)
        : DateFormat('hh:mm a', locale).format(local);
    if (DateUtils.isSameDay(local, DateTime.now())) return _latin(time);
    final day = '${local.day} ${DateFormat.MMMM(locale).format(local)}';
    return _latin('$day · $time');
  }

  /// The design uses Latin digits throughout, matching [assessmentNumber].
  static String _latin(String value) => value.replaceAllMapped(
    RegExp('[٠-٩]'),
    (m) => '${m[0]!.codeUnitAt(0) - 0x0660}',
  );
}

class AssessmentInstructions extends StatelessWidget {
  const AssessmentInstructions({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final lines = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    final bodyStyle = design.text(13, line: 20, weight: FontWeight.w400);
    final alreadyNumbered = RegExp(r'^(?:[0-9٠-٩]+[.)-]|[-•])\s*');
    if (lines.length < 2 || lines.any(alreadyNumbered.hasMatch))
      return Text(text, style: bodyStyle);
    return Column(
      spacing: 3,
      children: [
        for (var i = 0; i < lines.length; i++)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 7,
            children: [
              Text(
                assessmentNumber(context, i + 1),
                style: design.text(12, line: 20, color: design.accent),
              ),
              Expanded(child: Text(lines[i], style: bodyStyle)),
            ],
          ),
      ],
    );
  }
}

class _ScheduleEntry extends StatelessWidget {
  const _ScheduleEntry({required this.icon, required this.rows});

  final String icon;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 10,
    children: [
      Container(
        width: 32,
        height: 32,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.actionGreen,
          borderRadius: BorderRadius.circular(8),
        ),
        child: AppIcon(asset: AssessmentDesign.asset(icon), size: 20),
      ),
      Expanded(child: Column(spacing: 4, children: rows)),
    ],
  );
}
