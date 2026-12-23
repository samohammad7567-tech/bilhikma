import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_content_width.dart';
import '../../../../core/enums/lesson_category_enum.dart';
import '../../../../core/models/lesson_model.dart';
import '../../../../core/models/subject_content_model.dart';
import '../../../../core/widgets/lesson_category_chips.dart';
import '../../../../core/widgets/lesson_subject_header.dart';
import '../../../../core/models/textbook_model.dart';
import '../../../gallery/data/models/media_album_model.dart';
import '../../../../core/models/live_session_model.dart';
import '../cubit/subject_content_cubit.dart';
import '../refactor/subject_content_sections.dart';
import 'package:bilhikma/core/utils/screen_scale.dart';
import '../../../assessments/presentation/refactor/assessment_routes_args.dart';
import '../../../assessments/presentation/refactor/assessments_body.dart';
import '../../../assessments/presentation/widgets/subject_assessment_header.dart';

class SubjectContentContent extends StatelessWidget {
  const SubjectContentContent({
    required this.state,
    required this.onLessonTap,
    required this.onWatchLive,
    required this.onRemindLive,
    required this.onDownloadBook,
    required this.onCancelBookDownload,
    required this.onPreviewBook,
    required this.onOpenBook,
    required this.onAlbumTap,
    super.key,
  });

  final SubjectContentState state;
  final ValueChanged<LessonModel> onLessonTap;
  final ValueChanged<LiveSessionModel> onWatchLive;
  final ValueChanged<LiveSessionModel> onRemindLive;
  final ValueChanged<TextbookModel> onDownloadBook;
  final ValueChanged<TextbookModel> onCancelBookDownload;
  final ValueChanged<TextbookModel> onPreviewBook;
  final ValueChanged<TextbookModel> onOpenBook;
  final ValueChanged<MediaAlbumModel> onAlbumTap;

  @override
  Widget build(BuildContext context) {
    if (state.isFirstLoad) {
      return const Center(child: CircularProgressIndicator());
    }

    final SubjectContentModel? subject = state.subject;
    if (subject == null) {
      return AppErrorView(
        errorKey: state.errorKey,
        onRetry: context.read<SubjectContentCubit>().loadContent,
      );
    }

    final cubit = context.read<SubjectContentCubit>();
    final header = Column(
      children: <Widget>[
        Padding(
          padding: EdgeInsets.symmetric(horizontal: (16).w(context)),
          child: LessonSubjectHeader(subject: subject),
        ),
        SizedBox(height: (16).h(context)),
        LessonCategoryChips(
          selected: state.selectedCategory,
          onSelected: cubit.selectCategory,
        ),
        SizedBox(height: (16).h(context)),
      ],
    );

    if (state.selectedCategory == LessonCategory.assessments &&
        cubit.categorySubjectId > 0) {
      return AppContentWidth(
        child: AssessmentsBody(
          args: AssessmentsArgs.subject(cubit.categorySubjectId),
          header: SubjectAssessmentHeader(
            subject: subject,
            onSelected: cubit.selectCategory,
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: context.read<SubjectContentCubit>().refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(bottom: (24).h(context)),
        children: <Widget>[
          header,
          SubjectContentSection(
            state: state,
            onLessonTap: onLessonTap,
            onWatchLive: onWatchLive,
            onRemindLive: onRemindLive,
            onDownloadBook: onDownloadBook,
            onCancelBookDownload: onCancelBookDownload,
            onPreviewBook: onPreviewBook,
            onOpenBook: onOpenBook,
            onAlbumTap: onAlbumTap,
          ),
        ],
      ),
    );
  }
}
