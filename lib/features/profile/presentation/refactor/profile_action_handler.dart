import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/enums/profile_action_enum.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/services/session_guard.dart';
import '../../../../core/widgets/loading/app_inline_loader.dart';
import '../cubit/profile_cubit.dart';
import '../widgets/delete_account_dialog.dart';

class ProfileActionHandler {
  ProfileActionHandler._();

  static Future<void> handle(
    BuildContext context,
    ProfileCubit cubit,
    ProfileAction action,
  ) async {
    switch (action) {
      case ProfileAction.editInformation:
        final Object? changed = await Navigator.of(
          context,
        ).pushNamed(AppRoutes.editProfile, arguments: cubit.state.profile);

        if (changed == true) await cubit.loadProfile();

      case ProfileAction.changePassword:
        await Navigator.of(context).pushNamed(AppRoutes.changePassword);

      case ProfileAction.downloadsLog:
        await Navigator.of(context).pushNamed(AppRoutes.downloadsLog);

      case ProfileAction.deleteAccount:
        await _deleteAccount(context, cubit);
    }
  }

  static Future<void> _deleteAccount(
    BuildContext context,
    ProfileCubit cubit,
  ) async {
    if (cubit.state.isDeleting) return;
    final bool confirmed = await DeleteAccountDialog.show(context);
    if (!confirmed || !context.mounted || cubit.state.isDeleting) return;

    // The root dialog also blocks the drawer and tab navigation when Profile
    // is opened from the account tab.
    final NavigatorState navigator = Navigator.of(context, rootNavigator: true);
    final DialogRoute<void> progress = DialogRoute<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => PopScope(
        canPop: false,
        child: AlertDialog(
          content: Row(
            children: <Widget>[
              const AppInlineLoader(),
              const SizedBox(width: 16),
              Expanded(child: Text(context.tr(LangKeys.loading))),
            ],
          ),
        ),
      ),
    );
    unawaited(navigator.push(progress));

    try {
      await SessionGuard.signOutAfterAccountDeletion(
        deleteAccount: cubit.deleteAccount,
        resetProfile: cubit.reset,
      );
    } finally {
      if (progress.isActive) navigator.removeRoute(progress);
    }
  }
}
