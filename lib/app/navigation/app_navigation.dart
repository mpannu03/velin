import 'package:material_ui/material_ui.dart';
import 'package:velin/shared/extensions/i10n_ext.dart';

enum AppNavigationItem {
  home(icon: Icons.home_outlined, route: '/'),
  reader(icon: Icons.menu_book_outlined, route: '/reader'),
  tools(icon: Icons.dashboard_customize_outlined, route: '/tools'),
  settings(icon: Icons.settings_outlined, route: '/settings');

  AppNavigationItem({required this.icon, required this.route});

  final IconData icon;
  final String route;
}

extension AppNavigationItemX on AppNavigationItem {
  String label(BuildContext context) {
    return switch (this) {
      AppNavigationItem.home => context.l10n.navigationHome,
      AppNavigationItem.reader => context.l10n.navigationReader,
      AppNavigationItem.tools => context.l10n.navigationTools,
      AppNavigationItem.settings => context.l10n.navigationSettings,
    };
  }
}
