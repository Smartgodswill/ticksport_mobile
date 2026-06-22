import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../config/routes/route_names.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../widgets/avatar_picker_sheet.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).user;
    final statusAsync = ref.watch(userStatusProvider);
    final coinBalance = statusAsync.valueOrNull?.coinBalance ?? 0;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 24, 20, 24 + MediaQuery.of(context).padding.bottom),
        children: [
          // ── Avatar ──────────────────────────────────────────────────────────
          Center(
            child: GestureDetector(
              onTap: () => showAvatarPickerSheet(context),
              child: Stack(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.brandGreen.withValues(alpha: 0.5),
                        width: 2.5,
                      ),
                    ),
                    child: ClipOval(
                      child: user?.avatarUrl != null
                          ? CachedNetworkImage(
                              imageUrl: user!.avatarUrl!,
                              fit: BoxFit.cover,
                              placeholder: (_, url) => Container(
                                color: isDark
                                    ? AppColors.darkElevated
                                    : AppColors.lightElevated,
                                child: const Icon(Icons.person_rounded,
                                    color: AppColors.brandGreen, size: 48),
                              ),
                              errorWidget: (_, url, err) => Container(
                                color: isDark
                                    ? AppColors.darkElevated
                                    : AppColors.lightElevated,
                                child: const Icon(Icons.person_rounded,
                                    color: AppColors.brandGreen, size: 48),
                              ),
                            )
                          : Container(
                              color: isDark
                                  ? AppColors.darkElevated
                                  : AppColors.lightElevated,
                              child: const Icon(Icons.person_rounded,
                                  color: AppColors.brandGreen, size: 48),
                            ),
                    ),
                  ),
                  // Edit badge
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        color: AppColors.brandGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.edit_rounded,
                          size: 14, color: Colors.black),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ── Email ────────────────────────────────────────────────────────────
          Center(
            child: Text(
              user?.email ?? '—',
              style: AppTextStyles.headlineSmall.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 10),

          const SizedBox(height: 24),

          // ── Wallet card ──────────────────────────────────────────────────────
          _WalletCard(
            balance: coinBalance,
            onTap: () => context.push(RouteNames.packages),
          ),
          const SizedBox(height: 24),

          // ── Settings list ────────────────────────────────────────────────────
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Material(
                color: surfaceColor,
                child: Column(
                  children: [
                    _SettingsTile(
                      icon: Icons.headset_mic_rounded,
                      label: 'Support',
                      onTap: () {},
                    ),
                    Divider(
                      height: 1,
                      indent: 56,
                      color: borderColor,
                    ),
                    _SettingsTile(
                      icon: Icons.language_rounded,
                      label: 'Language',
                      trailing: Text(
                        'English',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),

          // ── Sign out ─────────────────────────────────────────────────────────
          OutlinedButton(
            onPressed: () => ref.read(authNotifierProvider.notifier).logout(),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
            ),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}


class _WalletCard extends StatelessWidget {
  final int balance;
  final VoidCallback onTap;
  const _WalletCard({required this.balance, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F3322), Color(0xFF001F10)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.brandGreen.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Wallet & Credits',
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.darkTextPrimary,
                ),
              ),
              const Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.brandGreen,
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/svg/coinicon.svg',
                width: 28,
                height: 28,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              Text(
                '$balance',
                style: AppTextStyles.headlineLarge.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Credits',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.darkTextSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Use credits to access AI predictions and unlock premium match centers.',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.darkTextSecondary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              child: const Text('Top Up Credits'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: colorScheme.outlineVariant,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: colorScheme.onSurface),
      ),
      title: Text(label, style: AppTextStyles.titleSmall.copyWith(color: colorScheme.onSurface)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null) ...[trailing!, const SizedBox(width: 4)],
          Icon(Icons.chevron_right_rounded, size: 20, color: colorScheme.onSurfaceVariant),
        ],
      ),
    );
  }
}
