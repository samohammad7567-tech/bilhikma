import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_section_scaffold.dart';
import '../../data/models/lesson_test_model.dart';
import '../cubit/lesson_test_cubit.dart';
import '../refactor/lesson_test_args.dart';
import '../refactor/lesson_test_body.dart';
import '../refactor/lesson_test_navigation.dart';

class LessonTestScreen extends StatefulWidget {
  const LessonTestScreen({
    required this.args,
    this.introTitle,
    this.runningTitle,
    this.introHeader,
    this.introOverview,
    super.key,
  });

  final LessonTestArgs args;
  final String? introTitle;

  /// Title while the test runs; defaults to the lesson test title.
  final String? runningTitle;
  final Widget Function(VoidCallback onBack)? introHeader;
  final Widget Function(LessonTestModel)? introOverview;

  @override
  State<LessonTestScreen> createState() => _LessonTestScreenState();
}

class _LessonTestScreenState extends State<LessonTestScreen>
    with WidgetsBindingObserver, LessonTestNavigation {
  @override
  late final LessonTestCubit lessonTestCubit;

  @override
  void initState() {
    super.initState();
    lessonTestCubit = LessonTestCubit(
      lessonId: widget.args.lessonId,
      resultOnly: widget.args.openResult,
      initialQuizId: widget.args.quizId,
      initialAttemptId: widget.args.attemptId,
      requireMatchingAssessment: widget.args.requireMatchingAssessment,
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    unawaited(lessonTestCubit.close());
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final LessonTestCubit cubit = lessonTestCubit;

    if (state == AppLifecycleState.resumed) {
      if (cubit.state.isRunning) {
        unawaited(cubit.reopenCurrentQuestion());
        unawaited(cubit.flushAnswers());
      }
      return;
    }

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      unawaited(cubit.flushAnswers());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LessonTestCubit>.value(
      value: lessonTestCubit,
      child: BlocListener<LessonTestCubit, LessonTestState>(
        listenWhen: (LessonTestState previous, LessonTestState current) =>
            (current.didTimeOut && !previous.didTimeOut) ||
            (current.messageKey != null &&
                current.messageKey != previous.messageKey),
        listener: handleState,
        child: BlocBuilder<LessonTestCubit, LessonTestState>(
          builder: (BuildContext context, LessonTestState state) {
            final LessonTestCubit cubit = context.read<LessonTestCubit>();

            return PopScope(
              canPop: !state.isRunning && !state.isResult,
              onPopInvokedWithResult: (bool didPop, Object? _) async {
                if (didPop) return;
                await handlePop(cubit, state);
              },
              child: AppSectionScaffold(
                title: titleOf(state),
                onBack: () => handleBack(cubit, state),
                header: state.isRunning || state.isResult
                    ? null
                    : widget.introHeader?.call(() => handleBack(cubit, state)),
                child: LessonTestBody(
                  onBackToLesson: () => backToLesson(context),
                  introOverview: widget.introOverview,
                  resultBackLabel: widget.args.requireMatchingAssessment
                      ? MaterialLocalizations.of(context).backButtonTooltip
                      : null,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
