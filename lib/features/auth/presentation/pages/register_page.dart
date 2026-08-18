import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/theme_barrel.dart';
import '../../../../config/routes/route_names.dart';
import '../providers/auth_provider.dart';
import '../providers/auth_state.dart';
import '_google_auth_button.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../../core/widgets/background_video_player.dart';

class RegisterPage extends ConsumerWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final isLoading = authState.status == AuthStatus.loading;

    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (next.error != null && next.error != prev?.error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: BackgroundVideoPlayer(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top -
                    MediaQuery.of(context).padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    // Top Hero area (App logo & title)
                    SizedBox(
                      height: 0.38.sh,
                      width: double.infinity,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                'assets/images/png/applogo.png',
                                width: 72,
                                height: 72,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'PREDICT',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 24.sp,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 4.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'AI SPORTS PREDICTIONS',
                              style: TextStyle(
                                color: AppColors.darkTextSecondary,
                                fontSize: 10.sp,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    // Glass register card
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: GlassCard(
                        accentBorderColor: AppColors.brandBlue.withValues(alpha: 0.15),
                        child: Padding(
                          padding: EdgeInsets.all(22.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(height: 8.h),
                              RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 24.sp,
                                    color: AppColors.darkTextPrimary,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                  children: const [
                                    TextSpan(text: 'Get Smarter Updates On Sport Games\n'),
                                    TextSpan(
                                      text: 'and Win bigger.',
                                      style: TextStyle(color: AppColors.brandBlue),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 12.h),
                              Text(
                                'The best AI-powered sport predictions app for every match. Join thousands of winning bettors today.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: AppColors.darkTextSecondary,
                                  height: 1.5,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              GoogleAuthButton(
                                label: 'Sign up with Google',
                                isLoading: isLoading,
                                onPressed: () => ref
                                    .read(authNotifierProvider.notifier)
                                    .signInWithGoogle(),
                              ),
                              SizedBox(height: 16.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Already have an account? ',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: AppColors.darkTextSecondary,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: isLoading
                                        ? null
                                        : () => context.go(RouteNames.login),
                                    child: Text(
                                      'Sign In',
                                      style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 8.h),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
