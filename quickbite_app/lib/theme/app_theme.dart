import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colours from the QuickBite Figma style guide. One brand colour everywhere.
class AppColors {
  static const primary = Color(0xFFF15A24);
  static const primarySoft = Color(0xFFFFE8DD);
  static const bg = Color(0xFFFFF8F3);
  static const surface = Colors.white;
  static const border = Color(0xFFF0E4DA);
  static const textPrimary = Color(0xFF1C1917);
  static const textSecondary = Color(0xFF78716C);
  static const onBrand = Colors.white;

  static const success = Color(0xFF16A34A);
  static const successSoft = Color(0xFFDCFCE7);
  static const warning = Color(0xFFD97706);
  static const warningSoft = Color(0xFFFEF3C7);
  static const info = Color(0xFF2563EB);
  static const infoSoft = Color(0xFFDBEAFE);
  static const danger = Color(0xFFDC2626);
  static const dangerSoft = Color(0xFFFEE2E2);

  static const shadow = Color(0x1466331A);
}

/// Text styles from the Figma file (Poppins).
class AppText {
  static TextStyle _p(double size, FontWeight w, double height, Color c) =>
      GoogleFonts.poppins(fontSize: size, fontWeight: w, height: height / size, color: c);

  static TextStyle h1([Color c = AppColors.textPrimary]) => _p(24, FontWeight.w700, 32, c);
  static TextStyle h2([Color c = AppColors.textPrimary]) => _p(20, FontWeight.w600, 28, c);
  static TextStyle h3([Color c = AppColors.textPrimary]) => _p(16, FontWeight.w600, 24, c);
  static TextStyle body([Color c = AppColors.textPrimary]) => _p(14, FontWeight.w400, 22, c);
  static TextStyle bodyMedium([Color c = AppColors.textPrimary]) => _p(14, FontWeight.w500, 22, c);
  static TextStyle bodySemi([Color c = AppColors.textPrimary]) => _p(14, FontWeight.w600, 22, c);
  static TextStyle price([Color c = AppColors.primary]) => _p(16, FontWeight.w700, 24, c);
  static TextStyle label([Color c = AppColors.textPrimary]) => _p(12, FontWeight.w600, 16, c);
  static TextStyle caption([Color c = AppColors.textSecondary]) => _p(12, FontWeight.w400, 16, c);
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.surface,
    ),
    scaffoldBackgroundColor: AppColors.bg,
  );
  return base.copyWith(
    textTheme: GoogleFonts.poppinsTextTheme(base.textTheme),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: AppText.body(Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: AppText.h3(),
      contentTextStyle: AppText.body(AppColors.textSecondary),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? AppColors.success : AppColors.border),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
  );
}

/// Money in Pakistani style grouping: Rs 3,84,600
String formatRs(num amount) {
  final negative = amount < 0;
  final digits = amount.abs().round().toString();
  String out;
  if (digits.length <= 3) {
    out = digits;
  } else {
    final last3 = digits.substring(digits.length - 3);
    var rest = digits.substring(0, digits.length - 3);
    final parts = <String>[];
    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }
    if (rest.isNotEmpty) parts.insert(0, rest);
    out = '${parts.join(',')},$last3';
  }
  return '${negative ? '– ' : ''}Rs $out';
}

String formatTime(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.hour < 12 ? 'AM' : 'PM'}';
}

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

String formatDateTime(DateTime t) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(t.year, t.month, t.day);
  if (day == today) return 'Today, ${formatTime(t)}';
  if (day == today.subtract(const Duration(days: 1))) return 'Yesterday, ${formatTime(t)}';
  return '${t.day} ${_months[t.month - 1]}, ${formatTime(t)}';
}
