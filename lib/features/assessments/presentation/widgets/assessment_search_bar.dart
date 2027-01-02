import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../data/models/assessment_filters.dart';
import '../cubit/assessments_cubit.dart';
import '../refactor/assessment_design.dart';
import 'assessment_filter_sheet.dart';

class AssessmentSearchBar extends StatefulWidget {
  const AssessmentSearchBar({super.key});

  @override
  State<AssessmentSearchBar> createState() => _AssessmentSearchBarState();
}

class _AssessmentSearchBarState extends State<AssessmentSearchBar> {
  late final TextEditingController _controller = TextEditingController(
    text: context.read<AssessmentsCubit>().state.query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AssessmentsCubit>();
    final design = AssessmentDesign(context);
    final hasFilters = context.select(
      (AssessmentsCubit cubit) => cubit.state.filters != noAssessmentFilters,
    );
    final paper = design.dark
        ? design.paper
        : Color.alphaBlend(Colors.white60, design.canvas);

    return Row(
      children: [
        // Filter sits on the reading-start side, like the back button.
        Semantics(
          selected: hasFilters,
          child: Material(
            color: hasFilters ? design.action : paper,
            shape: const CircleBorder(),
            child: IconButton(
              constraints: const BoxConstraints.tightFor(width: 40, height: 40),
              padding: EdgeInsets.zero,
              tooltip: LangKeys.assessmentFilters.tr(),
              icon: AppIcon(
                asset: AppAssets.assetsAssessmentsFilterIcon,
                size: 24,
                color: hasFilters ? Colors.white : design.accent,
              ),
              onPressed: () => _showFilters(cubit),
            ),
          ),
        ),
        const SizedBox(width: 19),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: paper,
              borderRadius: BorderRadius.circular(50),
              boxShadow: [
                if (!design.dark)
                  const BoxShadow(
                    color: Color(0x0d000000),
                    offset: Offset(4, 4),
                    blurRadius: 4,
                  ),
              ],
            ),
            child: TextField(
              controller: _controller,
              style: design
                  .text(12, line: 18)
                  .copyWith(leadingDistribution: TextLeadingDistribution.even),
              textAlignVertical: TextAlignVertical.center,
              textInputAction: TextInputAction.search,
              onChanged: cubit.search,
              decoration: InputDecoration(
                hintText: LangKeys.assessmentSearch.tr(),
                hintMaxLines: 1,
                hintStyle: design
                    .text(
                      12,
                      line: 18,
                      color: design.accent.withValues(alpha: .8),
                    )
                    .copyWith(
                      leadingDistribution: TextLeadingDistribution.even,
                    ),
                isDense: true,
                constraints: const BoxConstraints(minHeight: 40),
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                  35,
                  0,
                  14,
                  0,
                ),
                border: InputBorder.none,
                suffixIconConstraints: const BoxConstraints(
                  minHeight: 40,
                  minWidth: 0,
                ),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _controller,
                  builder: (context, value, child) => value.text.isEmpty
                      ? const SizedBox.shrink()
                      : IconButton(
                          tooltip: LangKeys.assessmentClearSearch.tr(),
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            _controller.clear();
                            cubit.search('');
                          },
                          icon: const Icon(Icons.clear, size: 18),
                        ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showFilters(AssessmentsCubit cubit) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final filters = await showModalBottomSheet<AssessmentFilters>(
      context: context,
      backgroundColor: AssessmentDesign(context).canvas,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      clipBehavior: Clip.antiAlias,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => AssessmentFilterSheet(initial: cubit.state.filters),
    );
    if (mounted && filters != null) await cubit.applyFilters(filters);
  }
}
