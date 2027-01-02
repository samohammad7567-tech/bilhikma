import 'dart:convert';
import 'dart:io';

import 'package:bilhikma/core/app/cubit/app_preferences_cubit.dart';
import 'package:bilhikma/core/di/service_locator.dart';
import 'package:bilhikma/core/drawer/presentation/refactor/drawer_navigation.dart';
import 'package:bilhikma/core/drawer/presentation/widgets/drawer_menu_list.dart';
import 'package:bilhikma/core/enums/assessment_type_enum.dart';
import 'package:bilhikma/core/models/lesson_model.dart';
import 'package:bilhikma/core/models/lessons_filter.dart';
import 'package:bilhikma/core/models/subject_content_model.dart';
import 'package:bilhikma/core/network/paginated_result.dart';
import 'package:bilhikma/core/routing/app_router.dart';
import 'package:bilhikma/core/themes/app_theme.dart';
import 'package:bilhikma/features/assessments/data/models/assessment_filters.dart';
import 'package:bilhikma/features/assessments/data/models/assessment_summary.dart';
import 'package:bilhikma/features/assessments/data/repos/assessments_repo.dart';
import 'package:bilhikma/features/assessments/presentation/cubit/assessments_cubit.dart';
import 'package:bilhikma/features/assessments/presentation/screens/assessment_detail_screen.dart';
import 'package:bilhikma/features/assessments/presentation/screens/assessments_screen.dart';
import 'package:bilhikma/features/lessons/data/repos/lessons_repo.dart';
import 'package:bilhikma/features/subject_content/data/repos/subject_content_repo.dart';
import 'package:bilhikma/features/subject_content/presentation/cubit/subject_content_cubit.dart';
import 'package:bilhikma/features/subject_content/presentation/widgets/subject_content_content.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  late _AssessmentRepo repo;
  late GlobalKey<NavigatorState> navigator;

  setUp(() {
    repo = _AssessmentRepo();
    navigator = GlobalKey<NavigatorState>();
    getIt.registerSingleton(navigator);
    getIt.registerFactoryParam<AssessmentsCubit, int?, void>(
      (scope, _) => AssessmentsCubit(repo: repo, categorySubjectId: scope),
    );
  });
  tearDown(() async => getIt.reset());

  testWidgets(
    'drawer opens the global list, filters apply and reset, and locked details open',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 780);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _testApp(
          navigator: navigator,
          locale: const Locale('ar'),
          scale: 1.5,
          home: Scaffold(
            drawer: Drawer(
              child: Builder(
                builder: (context) => DrawerMenuList(
                  onDestinationTap: (destination) =>
                      DrawerNavigation.open(context, destination),
                ),
              ),
            ),
            body: Builder(
              builder: (context) => IconButton(
                onPressed: Scaffold.of(context).openDrawer,
                icon: const Icon(Icons.menu),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.menu));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تقييمات'));
      await tester.pumpAndSettle();

      expect(find.byType(AssessmentsScreen), findsOneWidget);
      expect(repo.lastScope, isNull);
      expect(
        Directionality.of(tester.element(find.byType(AssessmentsScreen))),
        TextDirection.rtl,
      );
      expect(find.text('مغلقة'), findsOneWidget);

      await tester.tap(find.byTooltip('تصفية المحتوى'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButton<AssessmentType>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اختبارات').last);
      await tester.pumpAndSettle();
      expect(find.text('اختر المادة أولاً'), findsOneWidget);
      await tester.ensureVisible(find.text('تطبيق الفلتر'));
      await tester.tap(find.text('تطبيق الفلتر'));
      await tester.pumpAndSettle();
      expect(repo.lastFilters, (
        type: AssessmentType.lessonQuiz,
        status: null,
        subjectId: null,
        lessonId: null,
      ));

      await tester.tap(find.byTooltip('تصفية المحتوى'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('إعادة ضبط'));
      await tester.tap(find.text('إعادة ضبط'));
      await tester.tap(find.text('تطبيق الفلتر'));
      await tester.pumpAndSettle();
      expect(repo.lastFilters, noAssessmentFilters);

      await tester.tap(find.text('مغلقة'));
      await tester.pumpAndSettle();
      expect(find.byType(AssessmentDetailScreen), findsOneWidget);
      await tester.scrollUntilVisible(find.text('هذا التقييم مغلق.'), 100);
      expect(find.text('هذا التقييم مغلق.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('subject category sends category subject ID on an LTR tablet', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1000);
    addTearDown(tester.view.reset);
    final cubit = SubjectContentCubit(
      categorySubjectId: 103,
      repo: const _SubjectRepo(),
      lessonsRepo: const _LessonsRepo(),
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      _testApp(
        navigator: navigator,
        locale: const Locale('en'),
        dark: true,
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: BlocBuilder<SubjectContentCubit, SubjectContentState>(
              builder: (context, state) => SubjectContentContent(
                state: state,
                onLessonTap: (_) {},
                onWatchLive: (_) {},
                onRemindLive: (_) {},
                onDownloadBook: (_) {},
                onCancelBookDownload: (_) {},
                onPreviewBook: (_) {},
                onOpenBook: (_) {},
                onAlbumTap: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Assessments'));
    await tester.pumpAndSettle();
    expect(repo.lastScope, 103);
    expect(find.text('Locked'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _testApp({
  required GlobalKey<NavigatorState> navigator,
  required Locale locale,
  required Widget home,
  double scale = 1,
  bool dark = false,
}) => EasyLocalization(
  supportedLocales: const [Locale('ar'), Locale('en')],
  startLocale: locale,
  saveLocale: false,
  path: 'assets/translations',
  assetLoader: const _TestTranslations(),
  child: BlocProvider(
    create: (_) => AppPreferencesCubit(),
    child: Builder(
      builder: (context) => MaterialApp(
        navigatorKey: navigator,
        onGenerateRoute: AppRouter.onGenerateRoute,
        home: home,
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        locale: context.locale,
        supportedLocales: context.supportedLocales,
        localizationsDelegates: context.localizationDelegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
      ),
    ),
  ),
);

class _TestTranslations extends AssetLoader {
  const _TestTranslations();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(File('$path/${locale.languageCode}.json').readAsStringSync())
          as Map<String, dynamic>;
}

class _AssessmentRepo extends AssessmentsRepo {
  int? lastScope;
  AssessmentFilters? lastFilters;

  @override
  Future<PaginatedResult<AssessmentSummary>> fetchPage({
    required int page,
    required String search,
    required AssessmentFilters filters,
    int? categorySubjectId,
  }) async {
    lastScope = categorySubjectId;
    lastFilters = filters;
    if (filters != noAssessmentFilters) return const PaginatedResult.empty();

    return PaginatedResult(
      items: [
        AssessmentSummary.fromJson({
          'id': 49,
          'kind': 'electronic',
          'type': 'lesson_quiz',
          'status': 'available',
          'is_locked': true,
          'title': 'A long assessment title at a larger text size',
          'subject': {
            'category_subject_id': 103,
            'name': 'A long subject name',
          },
          'lesson': {'id': 214, 'title': 'The first lesson'},
          'max_score': 4,
          'pass_score': 30,
        }),
      ],
    );
  }
}

class _SubjectRepo extends SubjectContentRepo {
  const _SubjectRepo();

  @override
  Future<SubjectContentModel> fetchSubject(int categorySubjectId) async =>
      SubjectContentModel(
        categorySubjectId: categorySubjectId,
        name: 'The subject',
      );
}

class _LessonsRepo extends LessonsRepo {
  const _LessonsRepo();

  @override
  Future<PaginatedResult<LessonModel>> fetchLessons([
    LessonsFilter filter = const LessonsFilter(),
  ]) async => const PaginatedResult.empty();
}
