import 'package:flutter/material.dart';

import 'app_content_width.dart';
import 'app_drawer_menu_button.dart';
import 'app_top_bar.dart';
import '../utils/screen_scale.dart';

class AppSectionScaffold extends StatelessWidget {
  const AppSectionScaffold({
    required this.title,
    required this.child,
    super.key,
    this.onBack,
    this.showBack = true,
    this.showMenu = false,
    this.onMenuTap,
    this.leading,
    this.trailing,
    this.drawer,
    this.maxContentWidth,
    this.bottomNavigationBar,
    this.header,
  });

  final String title;
  final Widget child;
  final VoidCallback? onBack;
  final bool showBack;
  final bool showMenu;
  final VoidCallback? onMenuTap;

  final Widget? leading;

  final Widget? trailing;

  final Widget? drawer;

  final double? maxContentWidth;
  final Widget? bottomNavigationBar;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final ScaffoldState? host = Scaffold.maybeOf(context);
    final bool hasHostDrawer = host?.hasDrawer ?? false;
    final bool hasOwnDrawer = drawer != null;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      drawer: drawer,
      bottomNavigationBar: bottomNavigationBar,
      body: SafeArea(
        bottom: false,
        child: AppContentWidth(
          maxWidth: maxContentWidth,
          child: Column(
            children: <Widget>[
              header ??
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: (16).w(context),
                      vertical: (12).h(context),
                    ),
                    child: Builder(
                      builder: (BuildContext barContext) => AppTopBar(
                        title: title,
                        onBack: showBack
                            ? onBack ?? () => Navigator.of(barContext).pop()
                            : null,
                        leading:
                            leading ??
                            _menuButton(
                              barContext,
                              hasHostDrawer,
                              hasOwnDrawer,
                              host,
                            ),
                        trailing: trailing,
                      ),
                    ),
                  ),

              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }

  Widget? _menuButton(
    BuildContext barContext,
    bool hasHostDrawer,
    bool hasOwnDrawer,
    ScaffoldState? host,
  ) {
    if (!showMenu || !(hasHostDrawer || hasOwnDrawer)) return null;

    return AppDrawerMenuButton(
      onTap:
          onMenuTap ??
          (hasOwnDrawer
              ? Scaffold.of(barContext).openDrawer
              : host!.openDrawer),
    );
  }
}
