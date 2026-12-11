import 'package:flutter/cupertino.dart';

abstract final class AppColors {
  static const backgroundCommonPrimary = Color(0xFFFFFFFF);
  static const backgroundCommonSecondary = Color(0xFFF2F2F7);
  static const backgroundBrandPrimary = Color(0xFF5856D6);
  static const backgroundBrandWeak = Color(0xFFF0EFFF);
  static const backgroundOverlayPrimary = Color(0x38000000);
  static const backgroundMaterialGlass = Color.from(
    alpha: .78,
    red: 1,
    green: 1,
    blue: 1,
  );
  static const foregroundCommonStrong = Color(0xFF222222);
  static const foregroundCommonQuaternary = Color(0xFFAEAEB2);
  static const foregroundBrandPrimary = Color(0xFF5856D6);
  static const foregroundInversePrimary = Color(0xFFFFFFFF);
  static const foregroundAccentNegativePrimary = Color(0xFFFF3B30);
  static const strokeCommonPrimary = Color(0xFFD9D9DE);
  static const strokeInversePrimary = Color(0xFFFFFFFF);
  static const shadowPrimary = Color(0x14000000);
}

abstract final class AppSpacing {
  static const double spacing04 = 4;
  static const double spacing08 = 8;
  static const double spacing12 = 12;
  static const double spacing16 = 16;
  static const double spacing24 = 24;
  static const double spacing32 = 32;
}

abstract final class AppRadius {
  static const BorderRadius radius18 = BorderRadius.all(Radius.circular(18));
  static const BorderRadius radius20 = BorderRadius.vertical(
    top: Radius.circular(20),
  );
  static const BorderRadius full = BorderRadius.all(Radius.circular(999));
}

abstract final class AppSize {
  static const double targetPreferred = 48;
  static const double iconSmall = 18;
  static const double controlStatusBar = 52;
  static const double controlMoveBack = 68;
  static const double pickerHeight = 192;
  static const double sheetMaxHeight = 520;
  static const double logo = 256;
}

abstract final class AppStroke {
  static const double hairline = 0.5;
}

abstract final class AppTypography {
  static const FontWeight weightRegular = FontWeight.w400;
  static const FontWeight weightSemibold = FontWeight.w600;
  static const double size24 = 24;
  static const double lineHeightReading = 1.45;
}

abstract final class AppMotion {
  static const Duration duration0 = Duration.zero;
  static const Duration duration4 = Duration(milliseconds: 200);
  static const Duration duration5 = Duration(milliseconds: 250);
}

abstract final class AppTextStyles {
  static const heading01Semibold = TextStyle(
    fontSize: 17,
    fontWeight: AppTypography.weightSemibold,
    color: AppColors.foregroundCommonStrong,
  );
}

abstract final class AppElevation {
  static const normal = [
    BoxShadow(
      color: AppColors.shadowPrimary,
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}

abstract final class AppBlur {
  static const double glass = 16;
}
