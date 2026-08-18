class AdConfig {
  final String admobAppIdAndroid;
  final String admobAppIdIOS;
  final String unityGameIdAndroid;
  final String unityGameIdIOS;
  
  // Placement IDs for Rewarded Ads
  final String admobRewardedAdUnitIdAndroid;
  final String admobRewardedAdUnitIdIOS;
  final String unityRewardedPlacementIdAndroid;
  final String unityRewardedPlacementIdIOS;

  // Placement IDs for Interstitial Ads
  final String admobInterstitialAdUnitIdAndroid;
  final String admobInterstitialAdUnitIdIOS;
  final String unityInterstitialPlacementIdAndroid;
  final String unityInterstitialPlacementIdIOS;

  final bool testMode;

  const AdConfig({
    required this.admobAppIdAndroid,
    required this.admobAppIdIOS,
    required this.unityGameIdAndroid,
    required this.unityGameIdIOS,
    required this.admobRewardedAdUnitIdAndroid,
    required this.admobRewardedAdUnitIdIOS,
    required this.unityRewardedPlacementIdAndroid,
    required this.unityRewardedPlacementIdIOS,
    required this.admobInterstitialAdUnitIdAndroid,
    required this.admobInterstitialAdUnitIdIOS,
    required this.unityInterstitialPlacementIdAndroid,
    required this.unityInterstitialPlacementIdIOS,
    this.testMode = false,
  });
}
