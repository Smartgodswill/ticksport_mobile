import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:universal_ads/universal_ads.dart';

final adsServiceProvider = Provider<AdsService>((ref) {
  return AdsService();
});

class AdsService {
  final _adManager = UniversalAdManager();

  Future<void> init() async {
    const config = AdConfig(
      // Standard AdMob Test App IDs
      admobAppIdAndroid: 'ca-app-pub-3940256099942544~3347511713',
      admobAppIdIOS: 'ca-app-pub-3940256099942544~1458002511',
      
      // Standard AdMob Test Rewarded Ad Unit IDs
      admobRewardedAdUnitIdAndroid: 'ca-app-pub-3940256099942544/5224354917',
      admobRewardedAdUnitIdIOS: 'ca-app-pub-3940256099942544/1712485313',

      // Standard AdMob Test Interstitial Ad Unit IDs
      admobInterstitialAdUnitIdAndroid: 'ca-app-pub-3940256099942544/1033173712',
      admobInterstitialAdUnitIdIOS: 'ca-app-pub-3940256099942544/4411468910',

      // Unity Ads Test Game IDs & Placements
      unityGameIdAndroid: '1234567',
      unityGameIdIOS: '1234567',
      unityRewardedPlacementIdAndroid: 'Rewarded_Android',
      unityRewardedPlacementIdIOS: 'Rewarded_iOS',
      unityInterstitialPlacementIdAndroid: 'Interstitial_Android',
      unityInterstitialPlacementIdIOS: 'Interstitial_iOS',
      testMode: true,
    );

    await _adManager.init(config);
  }

  void showRewarded({
    required Function() onRewardEarned,
    required Function() onAdClosed,
    required Function(String error) onAdFailed,
  }) {
    _adManager.showRewarded(
      onRewardEarned: onRewardEarned,
      onAdClosed: onAdClosed,
      onAdFailed: onAdFailed,
    );
  }
}
