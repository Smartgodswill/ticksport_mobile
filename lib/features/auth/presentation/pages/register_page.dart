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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 25),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom -
                  50, // account for vertical padding
            ),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  SizedBox(
                    height: 0.44.sh,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          'assets/images/png/introimage.png',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.transparent, AppColors.darkBg],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              stops: [0.45, 1.0],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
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
                              const Spacer(),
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
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
