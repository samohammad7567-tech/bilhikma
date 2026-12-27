import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/lang_keys.dart';
import '../../../../core/widgets/app_section_scaffold.dart';
import '../cubit/profile_cubit.dart';
import '../refactor/profile_body.dart';
import '../../../../core/widgets/app_toast.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.showBack = true});
  final bool showBack;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileCubit _cubit = getIt<ProfileCubit>();

  @override
  void initState() {
    super.initState();

    unawaited(_cubit.refresh());
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>.value(
      value: _cubit,
      child: BlocListener<ProfileCubit, ProfileState>(
        listenWhen: (ProfileState previous, ProfileState current) =>
            current.messageKey != null ||
            (previous.isDeleting &&
                !current.isDeleting &&
                current.errorKey != null),
        listener: _showMessage,
        child: AppSectionScaffold(
          title: context.tr(LangKeys.profileTitle),
          showBack: widget.showBack,
          showMenu: !widget.showBack,
          child: const ProfileBody(),
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, ProfileState state) {
    final String? errorKey = state.errorKey;
    if (errorKey != null) {
      AppToast.error(context, errorKey.tr());
      return;
    }

    final String? key = state.messageKey;
    if (key == null) return;

    AppToast.show(context, key.tr());
  }
}
