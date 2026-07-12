import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../widgets/brand_mark.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: [
          Positioned(
            right: -120,
            top: -90,
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.mint.withValues(alpha: .24),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: .84, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutBack,
              builder: (context, scale, child) => Transform.scale(
                scale: scale,
                child: Opacity(opacity: scale.clamp(0, 1), child: child),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  BrandMark(size: 74, dark: false),
                  SizedBox(height: 22),
                  Text(
                    'Wuduh',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.2,
                    ),
                  ),
                  SizedBox(height: 7),
                  Text(
                    'وضوح · Your money, made clear.',
                    style: TextStyle(color: Color(0xFFB8C8CC), fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
          const Positioned(
            bottom: 46,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.mint,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
