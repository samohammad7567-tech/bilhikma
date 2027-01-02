import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../data/models/assessment_summary.dart';
import '../cubit/assessments_cubit.dart';
import '../widgets/assessment_card.dart';
import '../widgets/assessment_search_bar.dart';
import 'assessment_routes_args.dart';
import 'assessment_design.dart';

class AssessmentsBody extends StatelessWidget {
  const AssessmentsBody({required this.args, this.header, super.key});

  final AssessmentsArgs args;
  final Widget? header;

  @override
  Widget build(BuildContext context) => BlocProvider<AssessmentsCubit>(
    key: ValueKey(args.categorySubjectId),
    create: (_) =>
        getIt<AssessmentsCubit>(param1: args.categorySubjectId)..refresh(),
    child: BlocBuilder<AssessmentsCubit, AssessmentsState>(
      builder: (context, state) {
        final cubit = context.read<AssessmentsCubit>();
        final double near = AssessmentDesign.gutter(context, 37);
        final double far = AssessmentDesign.gutter(context, 44);
        final bool scoped = header != null;

        return RefreshIndicator(
          onRefresh: cubit.refresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: <Widget>[
              if (header != null) SliverToBoxAdapter(child: header),
              if (!scoped)
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(near, 0, near, 34),
                  sliver: const SliverToBoxAdapter(
                    child: AssessmentSearchBar(),
                  ),
                ),
              if (state.isLoading && state.items.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.isLoading)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
              if (state.errorKey != null &&
                  state.items.isNotEmpty &&
                  !state.failedToLoadMore)
                SliverToBoxAdapter(
                  child: _ListError(
                    errorKey: state.errorKey!,
                    onRetry: cubit.refresh,
                  ),
                ),
              if (state.items.isEmpty && !state.isLoading)
                SliverToBoxAdapter(
                  child: state.errorKey == null
                      ? const AppEmptyView(
                          icon: Icons.quiz_outlined,
                          messageKey: LangKeys.assessmentEmpty,
                        )
                      : AppErrorView(
                          errorKey: state.errorKey,
                          onRetry: cubit.refresh,
                        ),
                ),
              if (state.items.isNotEmpty)
                SliverPadding(
                  padding: EdgeInsetsDirectional.only(
                    start: scoped ? far : near,
                    end: scoped ? near : far,
                  ),
                  sliver: SliverList.separated(
                    itemCount: state.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 20),
                    itemBuilder: (context, index) {
                      final AssessmentSummary assessment = state.items[index];
                      return AssessmentCard(
                        assessment: assessment,
                        onTap: () => _openDetails(context, cubit, assessment),
                      );
                    },
                  ),
                ),
              SliverToBoxAdapter(
                child: _ListFooter(state: state, cubit: cubit),
              ),
            ],
          ),
        );
      },
    ),
  );

  Future<void> _openDetails(
    BuildContext context,
    AssessmentsCubit cubit,
    AssessmentSummary assessment,
  ) async {
    FocusManager.instance.primaryFocus?.unfocus();
    await Navigator.of(context).pushNamed(
      AppRoutes.assessmentDetail,
      arguments: AssessmentDetailArgs(assessment: assessment),
    );
    if (!cubit.isClosed && assessment.canOpenQuiz) await cubit.refresh();
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state, required this.cubit});

  final AssessmentsState state;
  final AssessmentsCubit cubit;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.all(16),
    child: Column(
      children: <Widget>[
        if (state.isLoadingMore)
          const CircularProgressIndicator()
        else if (state.failedToLoadMore && state.errorKey != null)
          _ListError(errorKey: state.errorKey!, onRetry: cubit.loadMore)
        else if (state.nextPage != null && !state.isLoading)
          OutlinedButton(
            onPressed: cubit.loadMore,
            child: Text(LangKeys.assessmentLoadMore.tr()),
          ),
      ],
    ),
  );
}

class _ListError extends StatelessWidget {
  const _ListError({required this.errorKey, required this.onRetry});

  final String errorKey;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: <Widget>[
        Text(errorKey.tr(), textAlign: TextAlign.center),
        TextButton(onPressed: onRetry, child: Text(LangKeys.retry.tr())),
      ],
    ),
  );
}
