import 'package:flutter/material.dart';

import '../../../../core/localization/lang_keys.dart';
import '../../../../core/widgets/app_confirm_dialog.dart';

class DeleteAccountDialog {
  DeleteAccountDialog._();

  static Future<bool> show(BuildContext context) => AppConfirmDialog.show(
    context,
    titleKey: LangKeys.deleteAccount,
    messageKey: LangKeys.deleteAccountConfirm,
    confirmKey: LangKeys.deleteAccountConfirmButton,
    messageMaxLines: null,
  );
}
