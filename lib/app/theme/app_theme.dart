import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF0B1020),
      secondaryBackground = Color(0xFF0E1528),
      surface = Color(0xFF141C31),
      elevated = Color(0xFF18233D),
      blue = Color(0xFF3B82F6),
      indigo = Color(0xFF6366F1),
      lightBlue = Color(0xFF60A5FA),
      text = Color(0xFFF7F9FC),
      secondaryText = Color(0xFFA6B0C3),
      border = Color(0x18FFFFFF);
}

abstract final class AppGradients {
  static const hero = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF16213D), Color(0xFF20204C)],
      ),
      cta = LinearGradient(colors: [AppColors.blue, AppColors.indigo]);
}

abstract final class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.blue,
        secondary: AppColors.indigo,
        surface: AppColors.surface,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
        fontFamily: '.SF Pro Text',
      ),
      dividerColor: AppColors.border,
      splashFactory: NoSplash.splashFactory,
      cupertinoOverrideTheme: const CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: AppColors.blue,
        scaffoldBackgroundColor: AppColors.background,
      ),
      sliderTheme: const SliderThemeData(
        activeTrackColor: AppColors.blue,
        inactiveTrackColor: AppColors.elevated,
        thumbColor: Colors.white,
        trackHeight: 4,
      ),
    );
  }
}
