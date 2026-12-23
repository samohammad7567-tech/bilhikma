import 'package:flutter/material.dart';

import '../constants/app_assets.dart';
import '../localization/lang_keys.dart';

enum DrawerDestination {
  account(
    label: 'student_account',
    icon: Icons.account_circle_outlined,
    group: 0,
  ),
  learningPaths(
    label: 'my_learning_paths',
    icon: Icons.track_changes_outlined,
    group: 0,
  ),
  saved(label: 'saved_items', icon: Icons.bookmark_border, group: 1),
  pictures(label: 'pictures', icon: Icons.image_outlined, group: 1),
  assessments(
    label: LangKeys.assessments,
    asset: AppAssets.assetsAssessmentsDrawerIcon,
    group: 2,
    groupLabel: LangKeys.assessmentDrawerGroup,
  ),
  search(label: 'search_title', icon: Icons.search, group: 3),
  settings(label: 'settings', icon: Icons.settings_outlined, group: 3),
  talkerConsole(
    label: 'talker_console',
    icon: Icons.bug_report_outlined,
    group: 4,
  );

  const DrawerDestination({
    required this.label,
    this.icon,
    this.asset,
    this.groupLabel,
    required this.group,
  });
  final String label;

  final IconData? icon;
  final String? asset;
  final String? groupLabel;
  final int group;
}
