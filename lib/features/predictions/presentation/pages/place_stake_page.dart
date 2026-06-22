import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../matches/presentation/widgets/team_logo.dart';
import '../providers/predictions_provider.dart';

class PlaceStakePage extends ConsumerStatefulWidget {
  final String matchTitle;
  final String homeTeamName;
  final String awayTeamName;
  final String? homeTeamLogo;
  final String? awayTeamLogo;
  final int fixtureId;
  final String selectedPrediction;
  final double oddsValue;

  const PlaceStakePage({
    super.key,
    required this.matchTitle,
    required this.homeTeamName,
    required this.awayTeamName,
    this.homeTeamLogo,
    this.awayTeamLogo,
    required this.fixtureId,
    required this.selectedPrediction,
    required this.oddsValue,
  });

  @override
  ConsumerState<PlaceStakePage> createState() => _PlaceStakePageState();
}

class _PlaceStakePageState extends ConsumerState<PlaceStakePage> {
  final TextEditingController _controller = TextEditingController(text: '50');
  int _currentStake = 50;
  String? _validationError;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onStakeChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onStakeChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onStakeChanged() {
    final parsed = int.tryParse(_controller.text);
    if (parsed != null && parsed != _currentStake) {
      setState(() {
        _currentStake = parsed;
        _validationError = null;
      });
    }
  }

  void _setStake(int value) {
    setState(() {
      _controller.text = value.toString();
      _currentStake = value;
      _validationError = null;
    });
  }

  void _adjustStake(int delta) {
    final current = int.tryParse(_controller.text) ?? 0;
    final newValue = (current + delta).clamp(0, 1000);
    _setStake(newValue);
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(userStatusProvider).valueOrNull;
    final balance = status?.coinBalance ?? 0;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final textPrimary = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final surfaceColor = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final placeState = ref.watch(placePredictionNotifierProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: const Text('Bet Slip'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ─── Match Info Card ─────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            TeamLogo(url: widget.homeTeamLogo, size: 48),
                            const SizedBox(height: 8),
                            Text(
                              widget.homeTeamName,
                              style: AppTextStyles.labelMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'VS',
                        style: AppTextStyles.titleMedium.copyWith(color: AppColors.brandGreen, fontWeight: FontWeight.w900),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            TeamLogo(url: widget.awayTeamLogo, size: 48),
                            const SizedBox(height: 8),
                            Text(
                              widget.awayTeamName,
                              style: AppTextStyles.labelMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ─── Prediction Pick Details ─────────────────────────────────────
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0D251C), Color(0xFF05120E)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: AppColors.brandGreen.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PREDICTION PICK',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.brandGreen, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.selectedPrediction,
                        style: AppTextStyles.titleLarge.copyWith(color: AppColors.darkTextPrimary, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'ODDS',
                        style: AppTextStyles.labelSmall.copyWith(color: AppColors.brandGreen, letterSpacing: 1.2),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.oddsValue}',
                        style: AppTextStyles.titleLarge.copyWith(color: AppColors.brandGreen, fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ─── Balance Indicator ───────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Enter Stake Amount',
                  style: AppTextStyles.labelLarge.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    SvgPicture.asset(
                      'assets/images/svg/coinicon.svg',
                      width: 16,
                      height: 16,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Balance: $balance coins',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: balance >= _currentStake ? textSecondary : AppColors.error,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ─── Stake TextField ─────────────────────────────────────────────
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              style: AppTextStyles.headlineMedium.copyWith(color: textPrimary, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: SvgPicture.asset(
                    'assets/images/svg/coinicon.svg',
                    width: 24,
                    height: 24,
                    fit: BoxFit.contain,
                  ),
                ),
                hintText: '0',
                suffixText: 'COINS',
                suffixStyle: AppTextStyles.labelLarge.copyWith(color: textSecondary, fontWeight: FontWeight.bold),
                errorText: _validationError,
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: AppColors.brandGreen, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ─── Preset Stakes ───────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: _PresetButton(
                    label: '+50',
                    onPressed: () => _adjustStake(50),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PresetButton(
                    label: '+100',
                    onPressed: () => _adjustStake(100),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PresetButton(
                    label: '+200',
                    onPressed: () => _adjustStake(200),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _PresetButton(
                    label: 'Max',
                    onPressed: () => _setStake(balance < 1000 ? balance : 1000),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // ─── Return Calculation Card ─────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161A22) : AppColors.lightElevated,
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Potential Return',
                        style: AppTextStyles.bodyMedium.copyWith(color: textSecondary, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${_currentStake > 0 ? _currentStake + 20 : 0} Coins',
                        style: AppTextStyles.titleLarge.copyWith(color: AppColors.brandGreen, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 24, thickness: 1),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.brandGreen, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'If your prediction wins, you receive your staked coins back along with an extra 20 in-app coins. If the prediction is incorrect or ends in another result, the staked amount is lost.',
                          style: AppTextStyles.bodySmall.copyWith(color: textSecondary, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // ─── Place prediction button ─────────────────────────────────────
            ElevatedButton(
              onPressed: placeState.isLoading ? null : _handlePlacePrediction,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.brandGreen,
                foregroundColor: AppColors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: placeState.isLoading
                  ? const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(color: AppColors.black, strokeWidth: 2.5),
                      ),
                    )
                  : Text(
                      'Confirm Prediction Stake',
                      style: AppTextStyles.titleMedium.copyWith(color: AppColors.black, fontWeight: FontWeight.bold),
                    ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  void _handlePlacePrediction() async {
    setState(() {
      _validationError = null;
    });

    final stake = int.tryParse(_controller.text) ?? 0;
    if (stake <= 0) {
      setState(() {
        _validationError = 'Stake amount must be a positive number';
      });
      return;
    }

    if (stake < 50) {
      setState(() {
        _validationError = 'Minimum stake amount is 50 coins';
      });
      return;
    }

    if (stake > 1000) {
      setState(() {
        _validationError = 'Maximum stake amount is 1000 coins';
      });
      return;
    }

    final status = ref.read(userStatusProvider).valueOrNull;
    if (status == null) return;

    if (status.coinBalance < stake) {
      setState(() {
        _validationError = 'Insufficient balance. Available: ${status.coinBalance}';
      });
      return;
    }

    final success = await ref.read(placePredictionNotifierProvider.notifier).placePrediction(
          match: widget.matchTitle,
          prediction: widget.selectedPrediction,
          coinsStaked: stake,
          odds: widget.oddsValue,
          fixtureId: widget.fixtureId,
        );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Prediction stake placed successfully!'),
          backgroundColor: AppColors.brandGreen,
        ),
      );
      Navigator.pop(context); // Go back to match details
    } else {
      final error = ref.read(placePredictionNotifierProvider).error ?? 'Failed to place stake';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }
}

class _PresetButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const _PresetButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightElevated,
        foregroundColor: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}
