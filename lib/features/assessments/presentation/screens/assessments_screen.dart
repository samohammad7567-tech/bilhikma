import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/widgets/app_section_scaffold.dart';
import '../refactor/assessment_routes_args.dart';
import '../refactor/assessments_body.dart';
import '../widgets/assessment_page_header.dart';

class AssessmentsScreen extends StatelessWidget {
  const AssessmentsScreen({required this.args, super.key});

  final AssessmentsArgs args;

  @override
  Widget build(BuildContext context) {
    return AppSectionScaffold(
      title: LangKeys.assessments.tr(),
      header: AssessmentPageHeader(
        title: LangKeys.assessments.tr(),
        onBack: () => Navigator.of(context).pop(),
      ),
      child: AssessmentsBody(args: args),
    );
  }
}
