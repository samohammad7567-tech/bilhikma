import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../enums/drawer_destination_enum.dart';
import '../../../themes/app_theme.dart';
import '../../../widgets/app_icon.dart';
import 'package:bilhikma/core/utils/screen_scale.dart';

class DrawerMenuItem extends StatelessWidget {
  const DrawerMenuItem({
    required this.destination,
    required this.onTap,
    super.key,
  });

  final DrawerDestination destination;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    final bool isAssessment = destination == DrawerDestination.assessments;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isAssessment ? 15 : (16).w(context),
          vertical: isAssessment ? 10 : (14).h(context),
        ),
        child: Row(
          children: <Widget>[
            if (destination.asset case final asset?)
              AppIcon(
                asset: asset,
                size: isAssessment ? 24 : (22).r(context),
                color: colors.secondary,
              )
            else
              Icon(
                destination.icon,
                size: (22).r(context),
                color: colors.secondary,
              ),

            SizedBox(width: (16).w(context)),

            Expanded(
              child: Text(
                destination.label.tr(),
                textAlign: TextAlign.start,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isAssessment
                    ? AppTheme.styles(context).rowTitle.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      )
                    : AppTheme.styles(context).rowTitle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
