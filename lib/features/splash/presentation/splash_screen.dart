import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/loading_glide.dart';
import '../../../core/router/app_router.dart';

/// Écran de démarrage MI CASA (maquette Stitch : « Splash Screen »).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2400), () {
      if (mounted) context.go(AppRoutes.onboarding);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.deepGreen,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.pageMargin,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            children: [
              const Spacer(),
              Column(
                children: [
                  const AppLogo(size: 80, color: AppColors.onDeepGreen),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'MI CASA',
                    style: AppTypography.headlineLgMobile.copyWith(
                      color: AppColors.onDeepGreen,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'L’immobilier au Gabon, en confiance',
                    textAlign: TextAlign.center,
                    style: AppTypography.titleMd.copyWith(
                      color: AppColors.deepGreenSoft,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  const LoadingGlide(
                    width: 128,
                    trackColor: AppColors.deepGreenTrack,
                    segmentColor: AppColors.onDeepGreen,
                  ),
                ],
              ),
              const Spacer(),
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    'v1.0.0',
                    style: AppTypography.labelSm.copyWith(
                      color: AppColors.deepGreenMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
