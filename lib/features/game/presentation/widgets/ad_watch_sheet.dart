import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../providers/spin_provider.dart';

// Each top-up option: spin coins received = wallet coins deducted (1:1)
const _topUpPackages = [
  {'spinCoins': 10, 'walletCost': 10},
  {'spinCoins': 50, 'walletCost': 50},
  {'spinCoins': 100, 'walletCost': 100},
];

class AdWatchSheet extends ConsumerStatefulWidget {
  const AdWatchSheet({super.key});

  @override
  ConsumerState<AdWatchSheet> createState() => _AdWatchSheetState();
}

class _AdWatchSheetState extends ConsumerState<AdWatchSheet> {
  bool _isProcessing = false;
  Timer? _countdownTimer;
  Duration _timeUntilReset = Duration.zero;

  @override
  void initState() {
    super.initState();
    _startCountdownTimer();
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _startCountdownTimer() {
    _updateRemainingTime();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      _updateRemainingTime();
    });
  }

  void _updateRemainingTime() {
    final balance = ref.read(spinProvider).balance;
    if (balance == null || balance.nextAdReset == null) {
      setState(() {
        _timeUntilReset = Duration.zero;
      });
      return;
    }
    final now = DateTime.now().toUtc();
    final resetTime = balance.nextAdReset!.toUtc();
    final diff = resetTime.difference(now);
    setState(() {
      _timeUntilReset = diff.isNegative ? Duration.zero : diff;
    });
  }

  String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(d.inHours);
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  /// Shows a simulated full-screen rewarded ad dialog, then credits coins.
  Future<void> _handleWatchAd() async {
    // Show the ad overlay first
    final watched = await _showAdDialog();
    if (!watched || !mounted) return;

    setState(() => _isProcessing = true);
    final success = await ref.read(spinProvider.notifier).watchAd();
    if (mounted) {
      setState(() => _isProcessing = false);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Ad watched! +5 Spin Coins credited.'),
            backgroundColor: AppColors.brandGreen,
          ),
        );
      }
    }
  }

  /// Displays a full-screen simulated ad with a 5-second countdown.
  /// Returns true when the user has watched it; false if dismissed early.
  Future<bool> _showAdDialog() async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const _AdOverlay(),
    );
    return result ?? false;
  }

  Future<void> _handleConvert(int coins) async {
    setState(() => _isProcessing = true);
    final success = await ref.read(spinProvider.notifier).convertCoins(coins);
    if (mounted) {
      setState(() => _isProcessing = false);
      if (success) {
        ref.read(userStatusProvider.notifier).refresh();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🎉 +$coins Spin Coins added from your wallet!'),
            backgroundColor: AppColors.brandGreen,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spinState = ref.watch(spinProvider);
    final currentCoins = spinState.balance?.coinBalance ?? 0;
    final progressToSpin = (currentCoins % 10) / 10.0;
    final adsNeeded = ((10 - (currentCoins % 10)) / 5).ceil();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    final userStatusAsync = ref.watch(userStatusProvider);
    final mainWalletCoins = userStatusAsync.valueOrNull?.coinBalance ?? 0;

    final adsWatched = spinState.balance?.adsWatchedToday ?? 0;
    final adLimit = spinState.balance?.adLimit ?? 4;
    final hasReachedAdLimit = adsWatched >= adLimit;
    final canAffordAny = mainWalletCoins >= 10;

    return Container(
      // Let the sheet take up to 85% of the screen so it's scrollable
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Drag handle (fixed, not scrolled) ─────────────────────────────
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),

          // ── Scrollable body ────────────────────────────────────────────────
          Flexible(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Get Spin Coins',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.titleLarge.copyWith(
                      color: textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'You have $currentCoins spin coins. A spin costs 10.',
                    textAlign: TextAlign.center,
                    style:
                        AppTextStyles.bodyMedium.copyWith(color: textSecondary),
                  ),
                  const SizedBox(height: 20),

                  if (hasReachedAdLimit && !canAffordAny) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkElevated
                            : AppColors.lightElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.error.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.hourglass_empty_rounded,
                            color: AppColors.error,
                            size: 32,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Need More Coins?',
                            style: AppTextStyles.bodyLarge.copyWith(
                              color: textPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'You do not have enough in-app coins to buy spin coins, and you have reached the daily limit of $adLimit ads.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Daily ad limit resets in:',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatDuration(_timeUntilReset),
                            style: AppTextStyles.titleLarge.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.bold,
                              fontSize: 22,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // ── Progress bar (only when < 10 coins) ───────────────────
                  if (currentCoins < 10) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBg
                            : AppColors.lightElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Progress to Next Spin',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: textPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '$currentCoins/10',
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: AppColors.brandGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progressToSpin,
                              color: AppColors.brandGreen,
                              backgroundColor: isDark
                                  ? AppColors.darkBorder
                                  : Colors.grey.shade300,
                              minHeight: 8,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Watch $adsNeeded more ad${adsNeeded > 1 ? 's' : ''} to spin for free!',
                            style: AppTextStyles.labelSmall
                                .copyWith(color: textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // ── Watch Ad button ────────────────────────────────────────
                  SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: hasReachedAdLimit
                            ? (isDark ? AppColors.darkElevated : Colors.grey.shade300)
                            : AppColors.brandGreen,
                        foregroundColor: hasReachedAdLimit ? textSecondary : Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      onPressed: (_isProcessing || hasReachedAdLimit) ? null : _handleWatchAd,
                      icon: _isProcessing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2),
                            )
                          : Icon(
                              hasReachedAdLimit
                                  ? Icons.block
                                  : Icons.play_circle_filled,
                              size: 24,
                              color: hasReachedAdLimit ? textSecondary : Colors.white,
                            ),
                      label: Text(
                        _isProcessing
                            ? 'Crediting coins...'
                            : hasReachedAdLimit
                                ? 'Ad limit reached ($adsWatched/$adLimit)'
                                : 'Watch Ad (+5 Spin Coins)',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.bold,
                          color: hasReachedAdLimit ? textSecondary : Colors.white,
                        ),
                      ),
                    ),
                  ),
                  if (hasReachedAdLimit) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Daily limit of $adLimit ads reached. Resets in ${_formatDuration(_timeUntilReset)}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelSmall.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // ── Instant Top-Up divider ─────────────────────────────────
                  Row(
                    children: [
                      Expanded(child: Divider(color: border)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Text(
                          'INSTANT TOP-UP',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: textSecondary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: border)),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Wallet balance row ─────────────────────────────────────
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'assets/images/svg/coinicon.svg',
                        width: 18,
                        height: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Your wallet: $mainWalletCoins coins available',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ── Package rows ───────────────────────────────────────────
                  ..._topUpPackages.map((pkg) {
                    final spinCoins = pkg['spinCoins'] as int;
                    final walletCost = pkg['walletCost'] as int;
                    final canAfford = mainWalletCoins >= walletCost;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: canAfford
                                ? AppColors.brandGreen
                                    .withValues(alpha: 0.5)
                                : border,
                            width: canAfford ? 1.5 : 1,
                          ),
                          color: canAfford
                              ? AppColors.brandGreen.withValues(alpha: 0.05)
                              : Colors.transparent,
                        ),
                        child: Row(
                          children: [
                            // ── Label (no icon, just text) ─────────────────
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$spinCoins Spin Coins',
                                    style: AppTextStyles.bodyLarge.copyWith(
                                      color: textPrimary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Cost line — icon only here
                                  Row(
                                    children: [
                                      SvgPicture.asset(
                                        'assets/images/svg/coinicon.svg',
                                        width: 13,
                                        height: 13,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '$walletCost in-app coins',
                                        style:
                                            AppTextStyles.labelSmall.copyWith(
                                          color: textSecondary,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            // ── Buy button ────────────────────────────────
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: canAfford
                                    ? AppColors.brandGreen
                                    : (isDark
                                        ? AppColors.darkElevated
                                        : Colors.grey.shade200),
                                foregroundColor: canAfford
                                    ? Colors.white
                                    : textSecondary,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20, vertical: 12),
                              ),
                              onPressed: (canAfford && !_isProcessing)
                                  ? () => _handleConvert(spinCoins)
                                  : null,
                              child: _isProcessing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white),
                                    )
                                  : Text(
                                      canAfford ? 'Buy' : 'Low funds',
                                      style:
                                          AppTextStyles.labelMedium.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: canAfford
                                            ? Colors.white
                                            : textSecondary,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Simulated rewarded ad overlay ─────────────────────────────────────────────

class _AdOverlay extends StatefulWidget {
  const _AdOverlay();

  @override
  State<_AdOverlay> createState() => _AdOverlayState();
}

class _AdOverlayState extends State<_AdOverlay> {
  static const _totalSeconds = 5;
  int _remaining = _totalSeconds;
  Timer? _timer;
  bool _canClose = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _remaining--;
        if (_remaining <= 0) {
          _canClose = true;
          t.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: SafeArea(
        child: Stack(
          children: [
            // Ad content placeholder
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: AppColors.brandGradient,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: const Icon(
                      Icons.sports_esports_rounded,
                      color: Colors.white,
                      size: 64,
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'TickSport',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Your favourite sports companion',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.brandGreen.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: AppColors.brandGreen.withValues(alpha: 0.5)),
                    ),
                    child: const Text(
                      '🎁 Watch to earn 5 Free Spin Coins!',
                      style: TextStyle(
                        color: AppColors.brandGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),

            // Top-right: countdown / close button
            Positioned(
              top: 12,
              right: 12,
              child: _canClose
                  ? GestureDetector(
                      onTap: () => Navigator.of(context).pop(true),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.close, color: Colors.white, size: 18),
                            SizedBox(width: 4),
                            Text(
                              'Collect',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Skip in $_remaining s',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
            ),

            // Bottom label
            const Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Text(
                'Advertisement',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
