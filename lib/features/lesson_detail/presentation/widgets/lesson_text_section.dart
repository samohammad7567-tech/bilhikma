import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

import '../../../../core/themes/app_theme.dart';
import 'package:bilhikma/core/utils/screen_scale.dart';

class LessonTextSection extends StatelessWidget {
  const LessonTextSection({
    required this.headingKey,
    required this.body,
    super.key,
  });
  final String headingKey;

  /// Plain text or HTML (the API sends article bodies as HTML, e.g. `<p>…</p>`).
  final String body;

  static final RegExp _tag = RegExp(r'</?[a-zA-Z][^>]*>');
  static final RegExp _entity = RegExp(
    r'&(?:[a-zA-Z][a-zA-Z0-9]*|#\d+|#x[0-9a-fA-F]+);',
  );

  static bool hasMarkup(String value) =>
      _tag.hasMatch(value) || _entity.hasMatch(value);

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppTheme.styles(context).cardBlurb;
    final String value = body.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          headingKey.tr(),
          textAlign: TextAlign.start,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTheme.styles(context).groupTitle,
        ),

        SizedBox(height: (8).h(context)),
        if (hasMarkup(value))
          HtmlWidget(
            value,
            textStyle: style,
            customStylesBuilder: (element) => switch (element.localName) {
              // Keep paragraphs apart without leading/trailing page margins.
              'p' => <String, String>{'margin': '0 0 0.5em 0'},
              'body' || 'div' => <String, String>{'margin': '0'},
              _ => null,
            },
          )
        else
          Text(value, textAlign: TextAlign.start, style: style),
      ],
    );
  }
}
