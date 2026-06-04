import 'package:flutter/material.dart';

import '../layout/app_spacing.dart';

class AppLayout {
  // Default page padding (tablet-sized default). Prefer using AppPageContainer for
  // responsive horizontal padding. These values reference AppSpacing to centralize
  // spacing tokens across the app.
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.md,
    vertical: AppSpacing.md,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(AppSpacing.md);
  static const double cardRadius = 24;
  static const double sectionSpacing = AppSpacing.lg;
  static const double smallSpacing = AppSpacing.sm;
}
