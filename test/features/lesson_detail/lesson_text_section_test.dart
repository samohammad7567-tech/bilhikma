import 'package:bilhikma/core/themes/app_theme.dart';
import 'package:bilhikma/features/lesson_detail/presentation/widgets/lesson_text_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';

Future<void> _pump(WidgetTester tester, String body) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(
      body: LessonTextSection(headingKey: 'article_body_heading', body: body),
    ),
  ),
);

void main() {
  test('detects HTML markup only when present', () {
    expect(LessonTextSection.hasMarkup('<p>نص المقالة</p>'), isTrue);
    expect(LessonTextSection.hasMarkup('a &amp; b'), isTrue);
    expect(LessonTextSection.hasMarkup('2 < 3 and 4 > 1'), isFalse);
    expect(LessonTextSection.hasMarkup('وصف'), isFalse);
  });

  testWidgets('renders an HTML article body without showing its tags', (
    tester,
  ) async {
    const String body =
        '<p>نص المقالة</p><p>نص المقالة</p><p>نص المقالة</p>';
    await _pump(tester, body);
    await tester.pumpAndSettle();

    expect(find.byType(HtmlWidget), findsOneWidget);
    expect(find.textContaining('<p>'), findsNothing);
    expect(find.textContaining('نص المقالة', findRichText: true), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  test('unescapes entity-encoded tags', () {
    expect(
      LessonTextSection.normalize('&lt;p&gt;وصف &amp; وصف&lt;/p&gt;'),
      '<p>وصف & وصف</p>',
    );
    expect(LessonTextSection.normalize(' a &amp; b '), 'a &amp; b');
  });

  testWidgets('renders an entity-escaped HTML body without showing tags', (
    tester,
  ) async {
    await _pump(tester, '&lt;p&gt;وصف وصف&lt;/p&gt;');
    await tester.pumpAndSettle();

    expect(find.byType(HtmlWidget), findsOneWidget);
    expect(find.textContaining('<p>', findRichText: true), findsNothing);
    expect(find.textContaining('وصف وصف', findRichText: true), findsWidgets);
  });

  testWidgets('keeps plain bodies as plain text', (tester) async {
    await _pump(tester, 'wasef');
    await tester.pumpAndSettle();

    expect(find.byType(HtmlWidget), findsNothing);
    expect(find.text('wasef'), findsOneWidget);
  });
}
