import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/screen_scale.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../data/models/lesson_test_model.dart';
import '../../data/models/quiz_attempt_model.dart';
import '../cubit/lesson_test_cubit.dart';
import '../widgets/assessment_unsupported_view.dart';
import '../widgets/lesson_test_result_view.dart';
import '../widgets/test_time_up_view.dart';
import 'lesson_test_intro_body.dart';
import 'lesson_test_question_body.dart';

class LessonTestBody extends StatelessWidget {
  const LessonTestBody({
    required this.onBackToLesson,
    this.introOverview,
    this.resultBackLabel,
    super.key,
  });

  final VoidCallback onBackToLesson;
  final Widget Function(LessonTestModel)? introOverview;
  final String? resultBackLabel;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LessonTestCubit, LessonTestState>(
      builder: (BuildContext context, LessonTestState state) {
        final LessonTestCubit cubit = context.read<LessonTestCubit>();

        if (state.hasFailed) {
          return AppErrorView(
            errorKey: state.errorKey,
            message: state.errorMessage,
            onRetry: cubit.retry,
          );
        }

        if (state.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final LessonTestState viewState = state;

        return Padding(
          padding: state.isResult
              ? EdgeInsets.zero
              : introOverview != null && !state.isRunning
              ? const EdgeInsets.fromLTRB(24, 0, 24, 16)
              : EdgeInsets.fromLTRB(
                  (16).w(context),
                  (4).h(context),
                  (16).w(context),
                  (16).h(context),
                ),
          child: _body(cubit, viewState),
        );
      },
    );
  }

  Widget _body(LessonTestCubit cubit, LessonTestState state) {
    switch (state.status) {
      case LessonTestStatus.initial:
      case LessonTestStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case LessonTestStatus.failure:
        return AppErrorView(
          errorKey: state.errorKey,
          message: state.errorMessage,
          onRetry: cubit.retry,
        );

      case LessonTestStatus.ready:
      case LessonTestStatus.starting:
        if (state.isUnsupportedAssessment) {
          return const AssessmentUnsupportedView();
        }
        if ((state.quiz?.questionCount ?? 0) == 0) return _empty;

        return SingleChildScrollView(
          child: LessonTestIntroBody(
            cubit: cubit,
            state: state,
            onStart: cubit.startAttempt,
            overview: introOverview?.call(state.quiz!),
          ),
        );

      case LessonTestStatus.running:
      case LessonTestStatus.submitting:
        if (state.didTimeOut) {
          return TestTimeUpView(cubit: cubit, state: state);
        }
        if (!state.hasQuestions) return _empty;

        return LessonTestQuestionBody(
          cubit: cubit,
          state: state,
          question: state.currentQuestion!,
        );

      case LessonTestStatus.result:
        final QuizAttemptModel? result = state.result;
        if (result == null) return _empty;

        return LessonTestResultView(
          result: result,
          showReview:
              !result.isPendingReview &&
              ((state.quiz?.showCorrectAnswers ?? false) ||
                  result.hasSolutions),
          onBackToLesson: onBackToLesson,
          backLabel: resultBackLabel,
        );
    }
  }

  Widget get _empty => const Center(
    child: AppEmptyView(
      icon: Icons.quiz_outlined,
      messageKey: 'no_test_questions',
    ),
  );
}
