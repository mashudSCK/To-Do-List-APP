// lib/widgets/responsive_layout.dart
//
// Returns a DeviceType based on screen width.
// Mobile  : < 600 px
// Tablet  : 600 – 1024 px
// Desktop : > 1024 px

import 'package:flutter/material.dart';
import '../core/constants.dart';

enum DeviceType { mobile, tablet, desktop }

DeviceType deviceType(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < AppConstants.mobileBreakpoint) return DeviceType.mobile;
  if (width < AppConstants.tabletBreakpoint) return DeviceType.tablet;
  return DeviceType.desktop;
}

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    required this.tablet,
    required this.desktop,
  });

  final Widget mobile;
  final Widget tablet;
  final Widget desktop;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < AppConstants.mobileBreakpoint) {
          return mobile;
        } else if (constraints.maxWidth < AppConstants.tabletBreakpoint) {
          return tablet;
        } else {
          return desktop;
        }
      },
    );
  }
}
