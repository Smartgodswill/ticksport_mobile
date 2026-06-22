import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/providers/user_status_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../iap/iap_provider.dart';
import '../../data/datasources/coins_datasource.dart';
import '../providers/coins_provider.dart';

class PackagesPage extends ConsumerStatefulWidget {
  const PackagesPage({super.key});

  @override
  ConsumerState<PackagesPage> createState() => _PackagesPageState();
}

class _PackagesPageState extends ConsumerState<PackagesPage> {
  String? _selectedId;
  bool _isSimulating = false;

  Future<void> _simulatePurchaseDebug(String packageId) async {
    setState(() => _isSimulating = true);
    try {
      final dio = ref.read(dioClientProvider);
      final res = await dio.post(ApiConstants.coinVerifyIap, data: {
        'productId': packageId,
        'purchaseToken': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
        'orderId': 'mock_order_${DateTime.now().millisecondsSinceEpoch}',
        'platform': 'google_play',
      });
      if (res.data['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(res.data['message'] ?? 'Simulated Purchase Verified!'),
          backgroundColor: AppColors.brandGreen,
        ));
        ref.read(userStatusProvider.notifier).refresh();
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(res.data['message'] ?? 'Simulation failed'),
          backgroundColor: AppColors.error,
        ));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Simulation error: $e'),
        backgroundColor: AppColors.error,
      ));
    } finally {
      if (mounted) {
        setState(() => _isSimulating = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    // Load backend packages first, then use those IDs to fetch Play Store
    // product details so we can show Play Store prices.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final packages = await ref.read(packagesProvider.future);
      final ids = packages.map((p) => p.id).toSet();
      await ref.read(iapNotifierProvider.notifier).loadProducts(ids);
    });
  }

  @override
  Widget build(BuildContext context) {
    final packagesAsync = ref.watch(packagesProvider);
    final iapState = ref.watch(iapNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;

    // React to purchase outcomes.
    ref.listen(iapNotifierProvider, (_, next) {
      if (next.status == IapStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.successMessage ?? 'Coins added!'),
          backgroundColor: AppColors.brandGreen,
        ));
        ref.read(userStatusProvider.notifier).refresh();
        ref.read(iapNotifierProvider.notifier).reset();
        Navigator.of(context).maybePop();
      }
      if (next.status == IapStatus.error && next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.error!),
          backgroundColor: AppColors.error,
        ));
        ref.read(iapNotifierProvider.notifier).reset();
      }
    });

    final isLoading = iapState.status == IapStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Top Up Credits')),
      body: packagesAsync.when(
        loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.brandGreen)),
        error: (_, stack) => Center(
          child: Text('Failed to load packages',
              style: AppTextStyles.bodyMedium.copyWith(color: textSecondary)),
        ),
        data: (packages) {
          // Initialize selection if not set
          if (_selectedId == null && packages.isNotEmpty) {
            _selectedId = packages.first.id;
          }

          final selectedPackage = packages.where((p) => p.id == _selectedId).firstOrNull;
          final selectedPlayProduct = iapState.products.where((p) => p.id == _selectedId).firstOrNull;
          final isPlayProductAvailable = selectedPlayProduct != null;
          final showSimulationButton = kDebugMode && !isPlayProductAvailable;
          
          String selectedPriceLabel;
          if (selectedPlayProduct != null && selectedPlayProduct.currencyCode == 'USD') {
            selectedPriceLabel = selectedPlayProduct.price;
          } else if (selectedPlayProduct != null && selectedPlayProduct.currencyCode == 'NGN') {
            selectedPriceLabel = '\$${(selectedPlayProduct.rawPrice / 1700.00).toStringAsFixed(2)}';
          } else if (selectedPackage != null) {
            selectedPriceLabel = '\$${selectedPackage.price.toStringAsFixed(2)}';
          } else {
            selectedPriceLabel = '';
          }

          final userStatusAsync = ref.watch(userStatusProvider);
          final currentBalance = userStatusAsync.valueOrNull?.coinBalance ?? 0;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ── Header Section ──────────────────────────────────────────
                      Center(
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.brandGreen.withValues(alpha: 0.2),
                                  width: 2,
                                ),
                              ),
                              child: Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: AppColors.brandGreen.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(14.0),
                                  child: SvgPicture.asset(
                                    'assets/images/svg/coinicon.svg',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'My Credits',
                              style: AppTextStyles.titleSmall.copyWith(
                                color: textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$currentBalance',
                              style: AppTextStyles.displayMedium.copyWith(
                                color: textPrimary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Available Balance',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),

                      Text(
                        'Choose a package',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // ── Packages List ───────────────────────────────────────────
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: packages.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final pkg = packages[i];
                          final playProduct = iapState.products
                              .where((p) => p.id == pkg.id)
                              .firstOrNull;
                          final selected = _selectedId == pkg.id;

                          return _PackageRowCard(
                            package: pkg,
                            playProduct: playProduct,
                            selected: selected,
                            onTap: () => setState(() => _selectedId = pkg.id),
                            textPrimary: textPrimary,
                            textSecondary: textSecondary,
                            isDark: isDark,
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // ── Sticky Bottom Section ──────────────────────────────────────────
              Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  20 + MediaQuery.of(context).padding.bottom,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: (_selectedId == null || isLoading || _isSimulating)
                          ? null
                          : () {
                              if (showSimulationButton) {
                                _simulatePurchaseDebug(_selectedId!);
                              } else {
                                _handleBuy(iapState);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandGreen,
                        foregroundColor: AppColors.black,
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: (isLoading || _isSimulating)
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.black,
                              ),
                            )
                          : Text(
                              showSimulationButton
                                  ? 'Simulate Purchase (Debug)'
                                  : 'Top up $selectedPriceLabel',
                              style: AppTextStyles.buttonLarge.copyWith(
                                color: AppColors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Center(
                        child: Text(
                          'Credits expire on the anniversary date of next year',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _handleBuy(IapState iapState) {
    final product =
        iapState.products.where((p) => p.id == _selectedId).firstOrNull;
    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Product not found in Play Store. Try again.'),
        backgroundColor: AppColors.error,
      ));
      return;
    }
    ref
        .read(iapNotifierProvider.notifier)
        .buy(product, isSubscription: false);
  }
}

// ── Package row card ─────────────────────────────────────────────────────────

class _PackageRowCard extends StatelessWidget {
  final CoinPackage package;
  final ProductDetails? playProduct;
  final bool selected;
  final VoidCallback onTap;
  final Color textPrimary;
  final Color textSecondary;
  final bool isDark;

  const _PackageRowCard({
    required this.package,
    required this.playProduct,
    required this.selected,
    required this.onTap,
    required this.textPrimary,
    required this.textSecondary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    double finalPrice;
    String finalPriceLabel;

    if (playProduct != null && playProduct!.currencyCode == 'USD') {
      finalPrice = playProduct!.rawPrice;
      finalPriceLabel = playProduct!.price;
    } else if (playProduct != null && playProduct!.currencyCode == 'NGN') {
      finalPrice = playProduct!.rawPrice / 1700.00;
      finalPriceLabel = '\$${finalPrice.toStringAsFixed(2)}';
    } else {
      finalPrice = package.price;
      finalPriceLabel = '\$${finalPrice.toStringAsFixed(2)}';
    }

    final cardBg = selected 
        ? AppColors.brandGreenSurface 
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);

    final borderColor = selected
        ? AppColors.brandGreen
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            // Custom Radio Button
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.brandGreen : textSecondary.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: const BoxDecoration(
                          color: AppColors.brandGreen,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 14),

            // Credits Label
            Expanded(
              child: Text(
                '${package.coins} Credits',
                style: AppTextStyles.titleLarge.copyWith(
                  color: textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            // Price Label
            Text(
              finalPriceLabel,
              style: AppTextStyles.titleLarge.copyWith(
                color: textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
