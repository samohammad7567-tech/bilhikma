import 'package:flutter/material.dart';

import '../../../../core/utils/screen_scale.dart';
import '../../../../core/widgets/app_icon.dart';
import '../refactor/assessment_design.dart';

class AssessmentPageHeader extends StatelessWidget {
  const AssessmentPageHeader({
    required this.title,
    required this.onBack,
    this.detail = false,
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final bool detail;

  @override
  Widget build(BuildContext context) {
    final design = AssessmentDesign(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // The parent already applies SafeArea, so only the app's standard
    // top-bar spacing is added here (same as AppSectionScaffold's header).
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AssessmentDesign.gutter(context, 37) - 4,
        (12).h(context),
        AssessmentDesign.gutter(context, 37) - 4,
        (detail ? 16 : 12).h(context),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 54),
              child: Center(
                heightFactor: 1,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: design.text(
                    detail ? 24 : 20,
                    line: 28,
                    color: design.dark ? design.ink : Colors.black,
                  ),
                ),
              ),
            ),
          ),
          // Back sits on the reading-start side: right in Arabic, left in
          // English. The PNG points left, so it is mirrored for RTL (its
          // baked-in shadow mirrors with it, hence the flipped offset).
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Transform.translate(
              offset: Offset(rtl ? -4 : 4, 4),
              child: IconButton(
                padding: EdgeInsets.zero,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
                icon: Transform.flip(
                  flipX: rtl,
                  child: AppIcon(
                    asset: AssessmentDesign.asset('back.png'),
                    size: 48,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
