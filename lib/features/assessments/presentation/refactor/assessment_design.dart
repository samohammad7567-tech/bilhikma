import 'package:flutter/material.dart';

import '../../../../core/themes/app_colors.dart';

class AssessmentDesign {
  const AssessmentDesign(this.context);

  final BuildContext context;

  ColorScheme get colors => Theme.of(context).colorScheme;
  bool get dark => colors.brightness == Brightness.dark;
  Color get canvas => colors.surface;
  Color get paper =>
      dark ? colors.surfaceContainerHighest : const Color(0xffF7F4ED);
  Color get ink => dark ? colors.onSurface : const Color(0xff2B3B2B);
  Color get accent => dark ? colors.onSurfaceVariant : AppColors.green;
  Color get action => dark ? colors.secondary : AppColors.green;
  Color get sand => dark ? colors.tertiaryContainer : AppColors.sand;
  Color get outline =>
      dark ? colors.outline.withValues(alpha: .45) : const Color(0xffD2BB93);

  TextStyle text(
    double size, {
    double? line,
    Color? color,
    FontWeight weight = FontWeight.w700,
  }) => TextStyle(
    fontFamily: 'Cairo',
    fontSize: size,
    height: line == null ? null : line / size,
    color: color ?? ink,
    fontWeight: weight,
    letterSpacing: .1,
  );

  static String asset(String name) => 'assets/assessments/assessment_$name';

  static double gutter(BuildContext context, double atDesignWidth) =>
      (MediaQuery.sizeOf(context).width * atDesignWidth / 412)
          .clamp(16, atDesignWidth)
          .toDouble();
}
