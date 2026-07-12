import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../presentation/screens/main_shell.dart';
import '../presentation/screens/onboarding_screen.dart';
import '../presentation/screens/splash_screen.dart';
import '../presentation/state/app_state.dart';

class WuduhApp extends StatefulWidget {
  const WuduhApp({required this.state, super.key});

  final AppState state;

  @override
  State<WuduhApp> createState() => _WuduhAppState();
}

class _WuduhAppState extends State<WuduhApp> {
  @override
  void initState() {
    super.initState();
    if (!widget.state.initialized) {
      widget.state.initialize();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final isDark = widget.state.darkMode;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
            statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
            systemNavigationBarColor: isDark
                ? const Color(0xFF0A1B22)
                : AppColors.cream,
            systemNavigationBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
          ),
          child: MaterialApp(
            title: 'Wuduh',
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: !widget.state.initialized
                  ? const SplashScreen(key: ValueKey('splash'))
                  : !widget.state.onboardingComplete
                  ? OnboardingScreen(
                      key: const ValueKey('onboarding'),
                      onFinished: widget.state.finishOnboarding,
                    )
                  : MainShell(
                      key: const ValueKey('shell'),
                      state: widget.state,
                    ),
            ),
          ),
        );
      },
    );
  }
}
