import 'package:flutter/material.dart';

final ValueNotifier<bool> appThemeModeNotifier = ValueNotifier<bool>(true);

class PanelTheme {
  final bool isDark;
  const PanelTheme(this.isDark);

  Color get bgMain => isDark ? const Color(0xFF121417) : const Color(0xFFF6F8FA);
  Color get bgHeader => isDark ? const Color(0xFF181B20) : const Color(0xFFFFFFFF);
  Color get bgCard => isDark ? const Color(0xFF16191E) : const Color(0xFFFFFFFF);
  Color get bgSubCard => isDark ? const Color(0xFF0D1117) : const Color(0xFFF6F8FA);
  Color get bgDock => isDark ? const Color(0xFF111317) : const Color(0xFFFFFFFF);
  Color get bgTabContainer => isDark ? const Color(0xFF181B20) : const Color(0xFFEAEEF2);
  Color get bgTabActive => isDark ? const Color(0xFF262C36) : const Color(0xFFFFFFFF);
  Color get bgButton => isDark ? const Color(0xFF181A1F) : const Color(0xFFF3F4F6);
  Color get bgSegmentInactive => isDark ? const Color(0xFF16191E) : const Color(0xFFEAEEF2);
  Color get bgModeBox => isDark ? const Color(0xFF13151A) : const Color(0xFFEAEEF2);

  Color get borderPrimary => isDark ? const Color(0xFF282D37) : const Color(0xFFD0D7DE);
  Color get borderSecondary => isDark ? const Color(0xFF21262D) : const Color(0xFFE1E4E8);
  Color get borderSubtle => isDark ? const Color(0xFF30363D) : const Color(0xFFD0D7DE);
  Color get borderHeaderIcon => isDark ? const Color(0xFF38404D) : const Color(0xFFD0D7DE);

  Color get textPrimary => isDark ? const Color(0xFFE6EDF3) : const Color(0xFF1F2328);
  Color get textSecondary => isDark ? const Color(0xFF8B949E) : const Color(0xFF656D76);
  Color get textMuted => isDark ? const Color(0xFF7D8590) : const Color(0xFF8C959F);

  Color get divider => isDark ? const Color(0xFF222630) : const Color(0xFFE1E4E8);
  Color get toastBg => isDark ? const Color(0xFF262C36) : const Color(0xFFFFFFFF);
  Color get headerIconBg => isDark ? const Color(0xFF1E2228) : const Color(0xFFEAEEF2);
  Color get inputFill => isDark ? const Color(0xFF13151A) : const Color(0xFFF6F8FA);
  Color get activeCardBg => isDark ? const Color(0x1F2F81F7) : const Color(0xFFEFF6FF);
  Color get brandPrimary => isDark ? const Color(0xFF2F81F7) : const Color(0xFF0969DA);
}
