import 'package:flutter/material.dart';
import 'app_spacing.dart';
export 'app_spacing.dart';

class ResponsiveHelper {
  static bool isMobile(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width < 600;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1024;
  }

  static bool isDesktop(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 1024;
  }
}

class AppPageContainer extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const AppPageContainer({
    super.key,
    required this.child,
    this.maxWidth = 1200,
  });

  EdgeInsets _horizontalPadding(BuildContext context) {
    if (ResponsiveHelper.isDesktop(context)) {
      return AppSpacing.pagePaddingDesktop;
    }
    if (ResponsiveHelper.isTablet(context)) {
      return AppSpacing.pagePaddingTablet;
    }
    return AppSpacing.pagePaddingMobile;
  }

  @override
  Widget build(BuildContext context) {
    final padding = _horizontalPadding(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: padding.horizontal / 2,
            vertical: AppSpacing.md,
          ),
          child: child,
        ),
      ),
    );
  }
}
