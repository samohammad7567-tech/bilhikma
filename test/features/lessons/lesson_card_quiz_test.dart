import 'dart:convert';
import 'dart:io';

import 'package:bilhikma/core/enums/content_type_enum.dart';
import 'package:bilhikma/core/models/lesson_model.dart';
import 'package:bilhikma/core/themes/app_theme.dart';
import 'package:bilhikma/core/widgets/lesson_card_details.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Item shape returned by `GET /user/content`.
Map<String, dynamic> _item({Map<String, dynamic>? quiz}) => <String, dynamic>{
  'id': 183,
  'category_subject_id': 109,
  'subject_name': 'فحص شامل للاختبارات',
  'title': 'اختبار أنواع الأسئلة وحقولها',
  'type': 'article',
  'type_label': 'مقال',
  'description': null,
  'checkpoints': <int>[],
  'is_locked': false,
  'thumbnail_url': null,
  'duration_seconds': null,
  'order': 1,
  'is_protected_media': false,
  'published_at': '2026-11-04T08:13:02+00:00',
  'progress': <String, dynamic>{
    'progress_percent': 100,
    'is_completed': true,
    'max_position_seconds': 0,
  },
  'quiz': quiz,
};

class _Translations extends AssetLoader {
  const _Translations();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync())
          as Map<String, dynamic>;
}

Future<void> _pumpCard(WidgetTester tester, LessonModel lesson) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const <Locale>[Locale('ar'), Locale('en')],
      startLocale: const Locale('en'),
      saveLocale: false,
      path: 'assets/translations',
      assetLoader: const _Translations(),
      child: Builder(
        builder: (context) => MaterialApp(
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          theme: AppTheme.light(),
          home: Scaffold(body: LessonCardDetails(lesson: lesson)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await EasyLocalization.ensureInitialized();
  });

  test('parses the lesson quiz summary from /user/content', () {
    final LessonModel lesson = LessonModel.fromJson(
      _item(
        quiz: <String, dynamic>{
          'id': 17,
          'is_blocking': false,
          'has_passed': false,
        },
      ),
    );

    expect(lesson.id, 183);
    expect(lesson.categorySubjectId, 109);
    expect(lesson.type, ContentType.article);
    expect(lesson.durationSeconds, 0);
    expect(lesson.progress.isCompleted, isTrue);
    expect(lesson.hasQuiz, isTrue);
    expect(lesson.quiz!.id, 17);
    expect(lesson.quiz!.isBlocking, isFalse);
    expect(lesson.quiz!.hasPassed, isFalse);
    expect(LessonModel.fromJson(_item()).hasQuiz, isFalse);
  });

  for (final (Map<String, dynamic> quiz, String label) in <(
    Map<String, dynamic>,
    String,
  )>[
    (<String, dynamic>{'id': 17, 'is_blocking': false}, 'Optional Quiz'),
    (<String, dynamic>{'id': 17, 'is_blocking': true}, 'Mandatory Quiz'),
    (<String, dynamic>{'id': 17, 'has_passed': true}, 'Quiz Passed'),
  ]) {
    testWidgets('lesson card shows the "$label" badge at full height', (
      tester,
    ) async {
      await _pumpCard(tester, LessonModel.fromJson(_item(quiz: quiz)));

      final Finder badge = find.text(label);
      expect(badge, findsOneWidget);
      // A 9px label must not be squashed by a screen-scaled line height.
      expect(tester.getSize(badge).height, greaterThanOrEqualTo(9));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('lesson card has no quiz badge without a quiz', (tester) async {
    await _pumpCard(tester, LessonModel.fromJson(_item()));

    expect(find.text('Optional Quiz'), findsNothing);
  });
}
