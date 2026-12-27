import '../constants/app_assets.dart';
import '../localization/lang_keys.dart';

enum ProfileAction {
  editInformation(label: LangKeys.editInformation),
  changePassword(label: LangKeys.changePassword),
  downloadsLog(label: LangKeys.downloadsLog),
  deleteAccount(label: LangKeys.deleteAccount);

  const ProfileAction({required this.label});
  final String label;
  bool get isDestructive => this == ProfileAction.deleteAccount;

  String get imagePath => switch (this) {
    ProfileAction.editInformation => AppAssets.assetsProfileIcon,
    ProfileAction.changePassword => AppAssets.assetsProfileLock,
    ProfileAction.downloadsLog => AppAssets.assetsDownloadIcon,
    ProfileAction.deleteAccount => AppAssets.assetsDeleteIcon,
  };
}
