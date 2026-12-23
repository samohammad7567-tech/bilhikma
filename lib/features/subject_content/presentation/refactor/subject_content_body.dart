import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/enums/lesson_category_enum.dart';
import '../../../../core/utils/screen_scale.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_top_bar.dart';
import '../../../../core/widgets/custom_bar_icon.dart';
import '../../../../core/models/lesson_model.dart';
import '../../../../core/models/textbook_model.dart';
import '../../../gallery/data/models/media_album_model.dart';
import '../../../assessments/presentation/widgets/assessment_page_header.dart';
import '../../../../core/models/live_session_model.dart';
import '../cubit/subject_content_cubit.dart';
import '../widgets/subject_content_content.dart';

class SubjectContentBody extends StatelessWidget {
  const SubjectContentBody({
    required this.onLessonTap,
    required this.onWatchLive,
    required this.onRemindLive,
    required this.onDownloadBook,
    required this.onCancelBookDownload,
    required this.onPreviewBook,
    required this.onOpenBook,
    required this.onAlbumTap,
    super.key,
    this.onBack,
    this.onMenuTap,
  });

  final ValueChanged<LessonModel> onLessonTap;
  final ValueChanged<LiveSessionModel> onWatchLive;
  final ValueChanged<LiveSessionModel> onRemindLive;
  final ValueChanged<TextbookModel> onDownloadBook;
  final ValueChanged<TextbookModel> onCancelBookDownload;
  final ValueChanged<TextbookModel> onPreviewBook;
  final ValueChanged<TextbookModel> onOpenBook;
  final ValueChanged<MediaAlbumModel> onAlbumTap;
  final VoidCallback? onBack;
  final VoidCallback? onMenuTap;

  @override
  Widget build(BuildContext context) {
    final assessmentSubject = context.select(
      (SubjectContentCubit cubit) =>
          cubit.state.selectedCategory == LessonCategory.assessments
          ? cubit.state.subject
          : null,
    );
    return SafeArea(
      bottom: false,
      child: Column(
        children: <Widget>[
          if (assessmentSubject != null)
            AssessmentPageHeader(
              title: assessmentSubject.name,
              onBack: onBack ?? () => Navigator.of(context).pop(),
            )
          else
            Padding(
              padding: EdgeInsets.fromLTRB(
                (16).w(context),
                (8).h(context),
                (16).w(context),
                (12).h(context),
              ),
              child: AppTopBar(
                title: context.tr('subject_content'),
                onBack: onBack,
                trailing: onMenuTap == null
                    ? null
                    : CustomBarIcon(
                        onTap: onMenuTap,
                        padding: 13,
                        child: AppIcon(
                          asset: AppAssets.assetsMenuIcon,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                      ),
              ),
            ),

          Expanded(
            child: BlocBuilder<SubjectContentCubit, SubjectContentState>(
              builder: (BuildContext context, SubjectContentState state) =>
                  SubjectContentContent(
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
            ),
          ),
        ],
      ),
    );
  }
}
