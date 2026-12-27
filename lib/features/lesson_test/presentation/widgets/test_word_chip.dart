import 'package:flutter/material.dart';

import '../../../../core/themes/app_theme.dart';
import 'test_html_text.dart';
import 'package:bilhikma/core/utils/screen_scale.dart';

class TestWordChip extends StatelessWidget {
  const TestWordChip({
    required this.label,
    required this.isUsed,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool isUsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Opacity(
      opacity: isUsed ? 0.45 : 1,
      child: Material(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular((8).r(context)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isUsed ? null : onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: (14).w(context),
              vertical: (10).h(context),
            ),
            child: TestHtmlText(
              label,
              maxLines: 1,
              style: AppTheme.styles(context).labelStrong,
            ),
          ),
        ),
      ),
    );
  }
}
