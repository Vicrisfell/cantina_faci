import 'package:flutter/material.dart';

import '../theme/cantina_colors.dart';
import 'cantina_awning_header.dart';

/// AppBar padrão do app: fundo creme com o toldo listrado na base.
class CantinaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CantinaAppBar({
    super.key,
    this.title,
    this.actions,
    this.leading,
    this.showToolbar = true,
  });

  static const double alturaToldo = 40;

  final Widget? title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showToolbar;

  @override
  Size get preferredSize =>
      Size.fromHeight((showToolbar ? kToolbarHeight : 0) + alturaToldo);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: CantinaColors.creme,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: showToolbar ? kToolbarHeight : 0,
      foregroundColor: CantinaColors.ink,
      iconTheme: const IconThemeData(color: CantinaColors.vinho),
      actionsIconTheme: const IconThemeData(color: CantinaColors.vinho),
      leading: leading,
      title: title,
      actions: actions,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(alturaToldo),
        child: CantinaAwningHeader(altura: alturaToldo),
      ),
    );
  }
}
