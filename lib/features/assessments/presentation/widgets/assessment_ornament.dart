import 'package:flutter/material.dart';

import '../refactor/assessment_design.dart';

class AssessmentOrnament extends StatelessWidget {
  const AssessmentOrnament({
    this.tall = false,
    this.subjectHeader = false,
    super.key,
  });

  final bool tall;
  final bool subjectHeader;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final asset = AssessmentDesign.asset('ornament.png');
    final rightWidth = subjectHeader
        ? 94.6
        : tall
        ? 178.5
        : 142.4;

    return IgnorePointer(
      child: Opacity(
        opacity: design.dark ? .16 : .30,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            PositionedDirectional(
              end: tall ? -60.4 : -52,
              top: tall ? 19 : 8,
              width: tall ? 132.7 : 116,
              height: tall ? 165.9 : 145,
              child: Image.asset(
                asset,
                fit: BoxFit.cover,
                color: design.sand,
                colorBlendMode: BlendMode.multiply,
                excludeFromSemantics: true,
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              width: subjectHeader ? 51 : 138.6,
              height: subjectHeader
                  ? 84
                  : tall
                  ? 110
                  : 70,
              child: Stack(
                children: [
                  PositionedDirectional(
                    start: subjectHeader
                        ? -42
                        : tall
                        ? -89.5
                        : -71.5,
                    top: subjectHeader
                        ? -16.6
                        : tall
                        ? -55.9
                        : -53.6,
                    width: rightWidth,
                    height: rightWidth * 1.25,
                    child: Image.asset(
                      asset,
                      fit: BoxFit.cover,
                      color: design.sand,
                      colorBlendMode: BlendMode.multiply,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
