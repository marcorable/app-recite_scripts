import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:maltto/src/shared/design/app_tokens.dart';

final class AppSheetAction extends StatelessWidget {
  const AppSheetAction({
    required this.label,
    required this.onPressed,
    this.primary = false,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(
      minWidth: AppSize.targetPreferred,
      minHeight: AppSize.targetPreferred,
    ),
    child: primary
        ? CupertinoButton.filled(onPressed: onPressed, child: Text(label))
        : CupertinoButton(
            color: AppColors.backgroundCommonSecondary,
            onPressed: onPressed,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.foregroundCommonStrong),
            ),
          ),
  );
}

final class AppGlassSurface extends StatelessWidget {
  const AppGlassSurface({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.spacing12),
    super.key,
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final reduceTransparency = MediaQuery.highContrastOf(context);
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        color: reduceTransparency
            ? AppColors.backgroundCommonSecondary
            : AppColors.backgroundMaterialGlass,
        border: Border.all(
          color: reduceTransparency
              ? AppColors.strokeCommonPrimary
              : AppColors.strokeInversePrimary,
          width: AppStroke.hairline,
        ),
        borderRadius: AppRadius.radius18,
      ),
      child: Padding(padding: padding, child: child),
    );
    return reduceTransparency
        ? surface
        : DecoratedBox(
            decoration: const BoxDecoration(
              borderRadius: AppRadius.radius18,
              boxShadow: AppElevation.normal,
            ),
            child: ClipRRect(
              borderRadius: AppRadius.radius18,
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: AppBlur.glass,
                  sigmaY: AppBlur.glass,
                ),
                child: surface,
              ),
            ),
          );
  }
}
