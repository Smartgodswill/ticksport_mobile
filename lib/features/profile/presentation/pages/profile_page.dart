import 'package:flutter/services.dart';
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
import '../../../../core/widgets/app_toast.dart';
import '../../../gamification/presentation/providers/streak_provider.dart';
import '../widgets/avatar_picker_sheet.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).user;
    final statusAsync = ref.watch(userStatusProvider);
    final status = statusAsync.valueOrNull;
    final coinBalance = status?.coinBalance ?? 0;
    final isPro = status != null && (status.isPro || status.isPremium || !status.isBasic);
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          // ── Top Right Sign Out Icon Button ──────────────────────────────
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showSignOutDialog(context, ref),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.logout_rounded,
                      size: 19,
                      color: AppColors.error,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        children: [
          // ── Avatar ──────────────────────────────────────────────────────────
          Center(
            child: GestureDetector(
              onTap: () => showAvatarPickerSheet(context),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _AnimatedAvatar(
                    avatarUrl: user?.avatarUrl,
                    size: 84,
                  ),
                  if (isPro)
                    Positioned(
                      top: -10,
                      right: 2,
                      child: Transform.rotate(
                        angle: 0.22,
                        child: const Text(
                          '👑',
                          style: TextStyle(
                            fontSize: 24,
                            shadows: [
                              Shadow(
                                color: Colors.black54,
                                offset: Offset(0, 2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: const BoxDecoration(
                        color: AppColors.brandBlue,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        size: 13,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ── Email ────────────────────────────────────────────────────────────
          Center(
            child: Text(
              user?.email ?? '—',
              style: AppTextStyles.titleMedium.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ── Wallet card ──────────────────────────────────────────────────────
          _WalletCard(
            balance: coinBalance,
            onTap: () => context.push(RouteNames.packages),
          ),
          const SizedBox(height: 16),

          // ── Menu Options: Transactions, Marketplace, Support ─────────────────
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
                      icon: Icons.local_fire_department_rounded,
                      label: 'Rewards',
                      trailing: Consumer(
                        builder: (context, ref, _) {
                          final streak = ref.watch(streakStatusProvider).valueOrNull;
                          final count = streak?.currentStreak ?? 0;
                          final canClaim = streak?.canClaimToday ?? false;
                          return _AnimatedStreakBadge(
                            count: count,
                            canClaim: canClaim,
                            isDark: isDark,
                          );
                        },
                      ),
                      onTap: () => context.push(RouteNames.rewards),
                    ),
                    Divider(
                      height: 1,
                      indent: 56,
                      color: borderColor,
                    ),
                    _SettingsTile(
                      icon: Icons.leaderboard_rounded,
                      label: 'Weekly Leaderboard',
                      onTap: () => context.push(RouteNames.leaderboard),
                    ),
                    Divider(
                      height: 1,
                      indent: 56,
                      color: borderColor,
                    ),
                    _SettingsTile(
                      icon: Icons.track_changes_rounded,
                      label: 'Predictions',
                      onTap: () => context.push(RouteNames.predictions),
                    ),
                    Divider(
                      height: 1,
                      indent: 56,
                      color: borderColor,
                    ),
                    _SettingsTile(
                      icon: Icons.receipt_long_rounded,
                      label: 'Transactions',
                      onTap: () => context.push(RouteNames.transactions),
                    ),
                    Divider(
                      height: 1,
                      indent: 56,
                      color: borderColor,
                    ),
                    _SettingsTile(
                      icon: Icons.storefront_rounded,
                      label: 'Marketplace',
                      isDisabled: true,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: isDark ? Colors.white12 : Colors.black12,
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          'Coming soon',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: isDark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A),
                          ),
                        ),
                      ),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        AppToast.show(
                          context,
                          title: 'Coming Soon',
                          message: 'Marketplace is coming soon.',
                          type: ToastType.info,
                        );
                      },
                    ),
                    Divider(
                      height: 1,
                      indent: 56,
                      color: borderColor,
                    ),
                    _SettingsTile(
                      icon: Icons.headset_mic_rounded,
                      label: 'Support',
                      onTap: () => _showSupportSheet(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF18181B) : Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.5),
                  blurRadius: 32,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Icon badge ──
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.error.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    color: AppColors.error,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 16),

                // ── Title ──
                Text(
                  'Sign Out',
                  style: AppTextStyles.titleLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                // ── Subtitle ──
                Text(
                  'Are you sure you want to sign out of your account?',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),

                // ── Action Buttons ──
                Row(
                  children: [
                    // Cancel
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          side: BorderSide(
                            color: isDark
                                ? const Color(0xFF3F3F46)
                                : const Color(0xFFD4D4D8),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Cancel',
                          style: AppTextStyles.titleSmall.copyWith(
                            color: isDark
                                ? AppColors.darkTextPrimary
                                : AppColors.lightTextPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Confirm Sign Out
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ref.read(authNotifierProvider.notifier).logout();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          'Sign Out',
                          style: AppTextStyles.titleSmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showSupportSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: isDark ? const Color(0xFF141417) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          20,
          24,
          24 + MediaQuery.of(ctx).padding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Help & Support',
              style: AppTextStyles.headlineSmall.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Have questions or need assistance? Reach out to our 24/7 team.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.brandBlue.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.email_outlined,
                  color: AppColors.brandBlue,
                  size: 20,
                ),
              ),
              title: const Text('Email Support'),
              subtitle: const Text('support@ticksport.internal'),
              onTap: () {
                Navigator.pop(ctx);
                AppToast.showInfo(
                  context,
                  'Opening support email...',
                  title: 'Support',
                );
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: Colors.green,
                  size: 20,
                ),
              ),
              title: const Text('FAQ & Community'),
              subtitle: const Text('Visit support knowledge base'),
              onTap: () {
                Navigator.pop(ctx);
                AppToast.showInfo(
                  context,
                  'Knowledge base coming soon',
                  title: 'FAQ',
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ── Animated Yellow Coming Soon Badge ─────────────────────────────────────────

class _ComingSoonBadge extends StatefulWidget {
  const _ComingSoonBadge();

  @override
  State<_ComingSoonBadge> createState() => _ComingSoonBadgeState();
}

class _ComingSoonBadgeState extends State<_ComingSoonBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.94, end: 1.04).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scale,
      builder: (_, child) => Transform.scale(
        scale: _scale.value,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFFFD600), Color(0xFFFFAB00)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD600).withValues(alpha: 0.40),
                blurRadius: 8,
                spreadRadius: 0.5,
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.bolt_rounded, size: 12, color: Colors.black),
              SizedBox(width: 2),
              Text(
                'Coming soon',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Animated Avatar with pulsing neon ring ────────────────────────────────────

class _AnimatedAvatar extends StatefulWidget {
  final String? avatarUrl;
  final double size;

  const _AnimatedAvatar({
    required this.avatarUrl,
    this.size = 44,
  });

  @override
  State<_AnimatedAvatar> createState() => _AnimatedAvatarState();
}

class _AnimatedAvatarState extends State<_AnimatedAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.35, end: 0.95).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedBuilder(
      animation: _pulse,
      builder: (_, child) => Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.brandBlue.withValues(alpha: _pulse.value),
            width: widget.size > 50 ? 2.5 : 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandBlue.withValues(
                alpha: _pulse.value * (isDark ? 0.35 : 0.20),
              ),
              blurRadius: widget.size > 50 ? 16 : 10,
              spreadRadius: widget.size > 50 ? 2 : 1,
            ),
          ],
        ),
        child: ClipOval(
          child: widget.avatarUrl != null
              ? CachedNetworkImage(
                  imageUrl: widget.avatarUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, url) => _defaultAvatar(),
                  errorWidget: (_, url, err) => _defaultAvatar(),
                )
              : _defaultAvatar(),
        ),
      ),
    );
  }

  Widget _defaultAvatar() => Container(
        color: const Color(0xFF18181B),
        child: Icon(
          Icons.person_rounded,
          color: AppColors.brandBlue,
          size: widget.size * 0.55,
        ),
      );
}

class _WalletCard extends StatelessWidget {
  final int balance;
  final VoidCallback onTap;

  const _WalletCard({
    required this.balance,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1F1F23), Color(0xFF141417)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Main Staking Wallet ──
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Staking Wallet & Credits',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.brandBlue,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              SvgPicture.asset(
                'assets/images/svg/coinicon.svg',
                width: 26,
                height: 26,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              Text(
                '$balance',
                style: AppTextStyles.headlineLarge.copyWith(
                  color: AppColors.darkTextPrimary,
                  fontWeight: FontWeight.w900,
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
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Top Up',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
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
  final bool isDisabled;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.label,
    this.trailing,
    this.isDisabled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final tileTextColor = isDisabled
        ? (isDark ? AppColors.darkTextDisabled : AppColors.lightTextDisabled)
        : colorScheme.onSurface;
    final tileIconColor = isDisabled
        ? (isDark ? AppColors.darkTextDisabled : AppColors.lightTextDisabled)
        : colorScheme.onSurface;
    final bgIconColor = isDisabled
        ? (isDark ? const Color(0xFF18181B) : const Color(0xFFE4E4E7))
        : colorScheme.outlineVariant;

    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: bgIconColor,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: tileIconColor),
      ),
      title: Text(
        label,
        style: AppTextStyles.titleSmall.copyWith(color: tileTextColor),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ?trailing,
          const SizedBox(width: 4),
          Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: isDisabled
                ? (isDark ? Colors.white24 : Colors.black26)
                : colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}

class _AnimatedStreakBadge extends StatefulWidget {
  final int count;
  final bool canClaim;
  final bool isDark;

  const _AnimatedStreakBadge({
    required this.count,
    required this.canClaim,
    required this.isDark,
  });

  @override
  State<_AnimatedStreakBadge> createState() => _AnimatedStreakBadgeState();
}

class _AnimatedStreakBadgeState extends State<_AnimatedStreakBadge>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;
  Animation<double>? _scaleAnim;
  Animation<double>? _glowAnim;

  @override
  void initState() {
    super.initState();
    if (widget.canClaim) {
      _startAnimation();
    }
  }

  void _startAnimation() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _scaleAnim = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _controller!, curve: Curves.easeInOut),
    );
    _glowAnim = Tween<double>(begin: 0.25, end: 0.7).animate(
      CurvedAnimation(parent: _controller!, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(covariant _AnimatedStreakBadge oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.canClaim && _controller == null) {
      _startAnimation();
    } else if (!widget.canClaim && _controller != null) {
      _controller?.dispose();
      _controller = null;
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final labelText = widget.canClaim
        ? 'Claim'
        : (widget.count == 1 ? '1 Day' : '${widget.count} Days');

    if (!widget.canClaim || _controller == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: widget.isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: widget.isDark
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black12,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🔥', style: TextStyle(fontSize: 12)),
            const SizedBox(width: 4),
            Text(
              labelText,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: widget.isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller!,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnim?.value ?? 1.0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF97316), Color(0xFFF59E0B)],
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFF97316).withValues(
                    alpha: _glowAnim?.value ?? 0.35,
                  ),
                  blurRadius: 10,
                  spreadRadius: 1,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('🔥', style: TextStyle(fontSize: 12)),
                SizedBox(width: 4),
                Text(
                  'Claim',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.black,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
