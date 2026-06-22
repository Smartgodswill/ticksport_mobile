import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/theme_barrel.dart';
import '../../../../core/widgets/ts_button.dart';
import '../../../../core/widgets/ts_card.dart';
import '../../../iap/iap_provider.dart';

class SubscriptionPage extends ConsumerStatefulWidget {
  const SubscriptionPage({super.key});

  @override
  ConsumerState<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends ConsumerState<SubscriptionPage> {
  int _selectedPlan = 0;

  static const _plans = [
    _Plan(
      productId: 'standard_monthly',
      label: 'Standard Plan',
      fallbackPrice: '\$4',
      period: '/month',
      tag: 'Popular',
    ),
    _Plan(
      productId: 'pro_yearly',
      label: 'Pro Plan',
      fallbackPrice: '\$48',
      period: '/year',
      tag: 'Best Value',
    ),
  ];

  static const _features = [
    'Live match scores & centers',
    'Interactive 2D match visualizers',
    '2,000 bonus coins every month',
    'Unlimited AI prediction prompts',
  ];

  @override
  void initState() {
    super.initState();
    // Load Play Store product details for both subscription SKUs.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(iapNotifierProvider.notifier).loadProducts(
            _plans.map((p) => p.productId).toSet(),
          );
    });
  }

  void _handleSubscribe(IapState iapState) {
    final selectedProductId = _plans[_selectedPlan].productId;
    final product = iapState.products
        .where((p) => p.id == selectedProductId)
        .firstOrNull;

    if (product == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Product not found in Play Store. Try again shortly.'),
        backgroundColor: AppColors.error,
      ));
      return;
    }

    ref
        .read(iapNotifierProvider.notifier)
        .buy(product, isSubscription: true);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final iapState = ref.watch(iapNotifierProvider);

    // React to purchase outcomes (success/error during an active purchase).
    ref.listen(iapNotifierProvider, (prev, next) {
      if (next.status == IapStatus.success) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.successMessage ?? 'Subscription activated!'),
          backgroundColor: AppColors.brandGreen,
        ));
        ref.read(iapNotifierProvider.notifier).reset();
        Navigator.of(context).maybePop();
      }
      // Only show a snackbar for purchase errors (not product-load errors,
      // which are shown inline below).
      final wasBuyAttempt = prev?.products.isNotEmpty ?? false;
      if (next.status == IapStatus.error &&
          next.error != null &&
          wasBuyAttempt) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(next.error!),
          backgroundColor: AppColors.error,
        ));
        ref.read(iapNotifierProvider.notifier).reset();
      }
    });

    final isLoading = iapState.status == IapStatus.loading;
    final loadError = iapState.status == IapStatus.error &&
        iapState.products.isEmpty
            ? iapState.error
            : null;

    return Scaffold(
      appBar: AppBar(title: const Text('TickSport Premium')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppSpacing.x4),

              // ── Header ──────────────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.brandGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.black,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text('Upgrade to Premium',
                        style: Theme.of(context).textTheme.headlineMedium),
                    const SizedBox(height: AppSpacing.x2),
                    Text(
                      'Watch live matches, unlock visualizers & get AI insights',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x6),

              // ── Plan selector ────────────────────────────────────────────
              ...List.generate(_plans.length, (i) {
                final plan = _plans[i];
                final selected = _selectedPlan == i;

                // Prefer Play Store price; fall back to hardcoded price.
                final playProduct = iapState.products
                    .where((p) => p.id == plan.productId)
                    .firstOrNull;
                final price =
                    playProduct?.price ?? plan.fallbackPrice;

                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.x3),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedPlan = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding:
                          const EdgeInsets.all(AppSpacing.cardPadding),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.brandGreenSurface
                            : scheme.surface,
                        borderRadius: AppRadius.lgAll,
                        border: Border.all(
                          color: selected
                              ? AppColors.brandGreen
                              : scheme.outline,
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Radio indicator
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? AppColors.brandGreen
                                  : Colors.transparent,
                              border: Border.all(
                                color: selected
                                    ? AppColors.brandGreen
                                    : scheme.outline,
                                width: 2,
                              ),
                            ),
                            child: selected
                                ? const Icon(Icons.check,
                                    size: 14, color: AppColors.black)
                                : null,
                          ),
                          const SizedBox(width: AppSpacing.x3),
                          Text(plan.label,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium),
                          if (plan.tag != null) ...[
                            const SizedBox(width: AppSpacing.x2),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.brandGreen,
                                borderRadius: AppRadius.pillAll,
                              ),
                              child: Text(
                                plan.tag!,
                                style: AppTextStyles.chip.copyWith(
                                    color: AppColors.black),
                              ),
                            ),
                          ],
                          const Spacer(),
                          RichText(
                            text: TextSpan(children: [
                              TextSpan(
                                text: price,
                                style: AppTextStyles.headlineSmall
                                    .copyWith(color: scheme.onSurface),
                              ),
                              TextSpan(
                                text: plan.period,
                                style: AppTextStyles.labelSmall.copyWith(
                                    color: scheme.onSurfaceVariant),
                              ),
                            ]),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: AppSpacing.x4),

              // ── Features ──────────────────────────────────────────────────
              Text("What's included",
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: AppSpacing.x3),
              TsCard(
                child: Column(
                  children: _features
                      .map((f) => Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.x2),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle,
                                    color: AppColors.brandGreen, size: 20),
                                const SizedBox(width: AppSpacing.x3),
                                Text(f,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: AppSpacing.x4),

              // ── Security notice ───────────────────────────────────────────
              TsCard(
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_rounded,
                        color: AppColors.brandGreen, size: 20),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(
                      child: Text(
                        'Payments processed securely by Google Play. '
                        'Your subscription is verified server-side before activation.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x6),

              // ── Subscribe button / load-error state ──────────────────────
              if (loadError != null) ...[
                TsCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.error_outline,
                          color: AppColors.error, size: 20),
                      const SizedBox(width: AppSpacing.x3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(loadError,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: AppColors.error)),
                            const SizedBox(height: AppSpacing.x2),
                            GestureDetector(
                              onTap: () => ref
                                  .read(iapNotifierProvider.notifier)
                                  .loadProducts(
                                    _plans.map((p) => p.productId).toSet(),
                                  ),
                              child: Text('Tap to retry',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                          color: AppColors.brandGreen,
                                          decoration:
                                              TextDecoration.underline)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else if (isLoading)
                const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.brandGreen))
              else
                TsButton(
                    label: 'Subscribe via Play Store',
                    onPressed: () => _handleSubscribe(iapState),
                    fullWidth: true,
                  ),
              const SizedBox(height: AppSpacing.x3),
              Center(
                child: Text(
                  'Cancel anytime in Google Play Store settings.',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ),
              const SizedBox(height: AppSpacing.x8),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Plan data ─────────────────────────────────────────────────────────────────

class _Plan {
  final String productId;
  final String label;
  final String fallbackPrice;
  final String period;
  final String? tag;

  const _Plan({
    required this.productId,
    required this.label,
    required this.fallbackPrice,
    required this.period,
    required this.tag,
  });
}
