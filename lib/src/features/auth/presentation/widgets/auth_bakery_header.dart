import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:bakery_mobile/src/core/theme/app_theme.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

class AuthBakeryHeader extends StatelessWidget {
  const AuthBakeryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 178,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 2.2, sigmaY: 2.2),
            child: Image.asset(
              'assets/images/auth_bakery_header.png',
              fit: BoxFit.cover,
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.authHeroFadeTop,
                  AppTheme.authHeroFadeMiddle,
                  AppTheme.authHeroFadeBottom,
                ],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xl),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceAuthPill,
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  border: Border.all(color: AppTheme.outlineBeige),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(
                    'PHƯƠNG LOAN BAKERY',
                    style: TextStyle(
                      color: AppTheme.textBrandPill,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
