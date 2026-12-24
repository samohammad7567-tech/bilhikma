import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../../../../core/constants/app_assets.dart';
import '../../../../../core/utils/app_regex.dart';
import '../../../../../core/widgets/app_icon.dart';
import '../../../../../core/widgets/custom_text_field.dart';
import '../../../../../core/widgets/phone_number_field.dart';
import '../../../../../core/enums/login_method_enum.dart';
import 'package:bilhikma/core/utils/screen_scale.dart';

class LoginIdentityField extends StatelessWidget {
  const LoginIdentityField({
    required this.method,
    required this.phoneController,
    required this.emailController,
    super.key,
  });

  final LoginMethod method;
  final TextEditingController phoneController;
  final TextEditingController emailController;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    if (method.isEmail) {
      return CustomTextField(
        filled: true,
        fillColour: colors.tertiary.withValues(alpha: 0.4),
        key: const ValueKey<LoginMethod>(LoginMethod.email),
        controller: emailController,
        hintText: 'email'.tr(),
        textDirection: TextDirection.ltr,
        suffixIcon: const LoginFieldIcon(asset: AppAssets.assetsFieldEmail),
        keyboardType: TextInputType.emailAddress,
        validator: _validateEmail,
      );
    }

    return PhoneNumberField(
      key: const ValueKey<LoginMethod>(LoginMethod.phone),
      controller: phoneController,
      fillColour: colors.tertiary.withValues(alpha: 0.4),
      suffixIcon: const LoginFieldIcon(asset: AppAssets.assetsFieldPhone),
    );
  }

  static String? _validateEmail(String? value) {
    final String email = value?.trim() ?? '';
    if (email.isEmpty) return 'email_required'.tr();
    if (!AppRegex.isValidEmail(email)) {
      return 'valid_email_required'.tr();
    }
    return null;
  }
}

/// Shared look for every login input icon: same artwork style, size and colour.
class LoginFieldIcon extends StatelessWidget {
  const LoginFieldIcon({required this.asset, super.key});

  final String asset;

  @override
  Widget build(BuildContext context) {
    return AppIcon(
      asset: asset,
      size: (20).r(context),
      padding: EdgeInsets.all((12).r(context)),
      color: Theme.of(context).colorScheme.secondary,
    );
  }
}
