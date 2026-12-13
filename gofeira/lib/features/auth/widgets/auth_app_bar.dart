import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Back chevron with an optional centred title and a hairline underneath.
class AuthAppBar extends StatelessWidget implements PreferredSizeWidget {
  const AuthAppBar({super.key, this.title, this.onBack});

  final String? title;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
      ),
      title: title == null ? null : Text(title!),
      bottom: title == null
          ? null
          : const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: Divider(height: 1, thickness: 1, color: AppColors.divider),
            ),
    );
  }
}
