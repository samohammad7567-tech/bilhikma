import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../enums/password_requirement_enum.dart';
import '../themes/app_theme.dart';
import 'password_requirement_row.dart';
import 'package:bilhikma/core/utils/screen_scale.dart';

class PasswordRequirementsChecklist extends StatelessWidget {
  const PasswordRequirementsChecklist({required this.password, super.key});

  final String password;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: (12).w(context),
        vertical: (10).h(context),
      ),
      decoration: BoxDecoration(
        // Sand tint that blends with the beige page instead of a white card.
        color: colors.tertiaryContainer.withValues(alpha: 0.35),
        border: Border.all(color: colors.outline.withValues(alpha: 0.15)),
        borderRadius: BorderRadius.circular((10).r(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'password_requirements_title'.tr(),
            textAlign: TextAlign.start,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTheme.styles(context).labelMedium,
          ),

          SizedBox(height: (4).h(context)),

          for (final PasswordRequirement requirement
              in PasswordRequirement.values)
            PasswordRequirementRow(
              requirement: requirement,
              isSatisfied: requirement.isSatisfiedBy(password),
            ),
        ],
      ),
    );
  }
}
