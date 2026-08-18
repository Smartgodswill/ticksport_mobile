import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:unity_ads_plugin/unity_ads_plugin.dart';

import 'ad_config.dart';
import 'ad_provider.dart';

class UniversalAdManager {
  static final UniversalAdManager _instance = UniversalAdManager._internal();
  factory UniversalAdManager() => _instance;
  UniversalAdManager._internal();

  late AdConfig _config;
  
  List<AdProvider> _priority = [AdProvider.admob, AdProvider.unity];
  
  // Callbacks
  VoidCallback? onAdsInitialized;
  
  // AdMob Cache
  RewardedAd? _admobRewardedAd;
  InterstitialAd? _admobInterstitialAd;
  bool _isAdmobRewardedLoading = false;
  bool _isAdmobInterstitialLoading = false;

  // Unity Cache
  bool _isUnityRewardedLoaded = false;
  bool _isUnityInterstitialLoaded = false;
  bool _isUnityRewardedLoading = false;
  bool _isUnityInterstitialLoading = false;

  // Helpers to get platform specific IDs
  String get _unityGameId => Platform.isAndroid ? _config.unityGameIdAndroid : _config.unityGameIdIOS;
  String get _admobRewardedId => Platform.isAndroid ? _config.admobRewardedAdUnitIdAndroid : _config.admobRewardedAdUnitIdIOS;
  String get _admobInterstitialId => Platform.isAndroid ? _config.admobInterstitialAdUnitIdAndroid : _config.admobInterstitialAdUnitIdIOS;
  String get _unityRewardedId => Platform.isAndroid ? _config.unityRewardedPlacementIdAndroid : _config.unityRewardedPlacementIdIOS;
  String get _unityInterstitialId => Platform.isAndroid ? _config.unityInterstitialPlacementIdAndroid : _config.unityInterstitialPlacementIdIOS;

  /// 1. Initialize both networks
  Future<void> init(AdConfig config) async {
    _config = config;

    // Initialize AdMob
    await MobileAds.instance.initialize();

    // Initialize Unity
    await UnityAds.init(
      gameId: _unityGameId,
      testMode: _config.testMode,
      onComplete: () {
        debugPrint('UniversalAds: Unity Init Complete');
      },
      onFailed: (error, message) {
        debugPrint('UniversalAds: Unity Init Failed - $error $message');
      },
    );

    onAdsInitialized?.call();

    // 2. Automatically load ads and get them ready
    loadAllAds();
  }

  /// 5. Configure what ad provider to prioritize
  void setPriority(List<AdProvider> priority) {
    _priority = priority;
  }

  /// Load all ad formats across all networks
  void loadAllAds() {
    _loadAdmobRewarded();
    _loadAdmobInterstitial();
    _loadUnityRewarded();
    _loadUnityInterstitial();
  }

  // ---- ADMOB LOADERS ----
  void _loadAdmobRewarded() {
    if (_admobRewardedAd != null || _isAdmobRewardedLoading) return;
    _isAdmobRewardedLoading = true;

    RewardedAd.load(
      adUnitId: _admobRewardedId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _admobRewardedAd = ad;
          _isAdmobRewardedLoading = false;
          debugPrint('UniversalAds: AdMob Rewarded Loaded');
        },
        onAdFailedToLoad: (error) {
          _isAdmobRewardedLoading = false;
          debugPrint('UniversalAds: AdMob Rewarded Failed to Load: $error');
        },
      ),
    );
  }

  void _loadAdmobInterstitial() {
    if (_admobInterstitialAd != null || _isAdmobInterstitialLoading) return;
    _isAdmobInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: _admobInterstitialId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _admobInterstitialAd = ad;
          _isAdmobInterstitialLoading = false;
          debugPrint('UniversalAds: AdMob Interstitial Loaded');
        },
        onAdFailedToLoad: (error) {
          _isAdmobInterstitialLoading = false;
          debugPrint('UniversalAds: AdMob Interstitial Failed to Load: $error');
        },
      ),
    );
  }

  // ---- UNITY LOADERS ----
  void _loadUnityRewarded() {
    if (_isUnityRewardedLoaded || _isUnityRewardedLoading) return;
    _isUnityRewardedLoading = true;

    UnityAds.load(
      placementId: _unityRewardedId,
      onComplete: (placementId) {
        _isUnityRewardedLoaded = true;
        _isUnityRewardedLoading = false;
        debugPrint('UniversalAds: Unity Rewarded Loaded');
      },
      onFailed: (placementId, error, message) {
        _isUnityRewardedLoading = false;
        debugPrint('UniversalAds: Unity Rewarded Failed: $message');
      },
    );
  }

  void _loadUnityInterstitial() {
    if (_isUnityInterstitialLoaded || _isUnityInterstitialLoading) return;
    _isUnityInterstitialLoading = true;

    UnityAds.load(
      placementId: _unityInterstitialId,
      onComplete: (placementId) {
        _isUnityInterstitialLoaded = true;
        _isUnityInterstitialLoading = false;
        debugPrint('UniversalAds: Unity Interstitial Loaded');
      },
      onFailed: (placementId, error, message) {
        _isUnityInterstitialLoading = false;
        debugPrint('UniversalAds: Unity Interstitial Failed: $message');
      },
    );
  }

  // ---- SHOW ADS (WITH FALLBACK) ----

  /// 4. When ads are requested, show which is available. Switch if empty.
  /// 6. Exposes callbacks for reward earned, skipped, or failed.
  void showRewarded({
    required VoidCallback onRewardEarned,
    required VoidCallback onAdClosed,
    required Function(String error) onAdFailed,
  }) {
    // Check based on priority
    for (var provider in _priority) {
      if (provider == AdProvider.admob && _admobRewardedAd != null) {
        _showAdmobRewarded(onRewardEarned, onAdClosed, onAdFailed);
        return;
      }
      if (provider == AdProvider.unity && _isUnityRewardedLoaded) {
        _showUnityRewarded(onRewardEarned, onAdClosed, onAdFailed);
        return;
      }
    }

    // Fallback: If priority didn't match anything, check reverse just in case
    if (_admobRewardedAd != null) {
      _showAdmobRewarded(onRewardEarned, onAdClosed, onAdFailed);
      return;
    }
    if (_isUnityRewardedLoaded) {
      _showUnityRewarded(onRewardEarned, onAdClosed, onAdFailed);
      return;
    }

    onAdFailed("No rewarded ads available currently.");
    // Attempt to reload just in case
    _loadAdmobRewarded();
    _loadUnityRewarded();
  }

  void showInterstitial({
    required VoidCallback onAdClosed,
    required Function(String error) onAdFailed,
  }) {
    for (var provider in _priority) {
      if (provider == AdProvider.admob && _admobInterstitialAd != null) {
        _showAdmobInterstitial(onAdClosed, onAdFailed);
        return;
      }
      if (provider == AdProvider.unity && _isUnityInterstitialLoaded) {
        _showUnityInterstitial(onAdClosed, onAdFailed);
        return;
      }
    }

    // Fallback
    if (_admobInterstitialAd != null) {
      _showAdmobInterstitial(onAdClosed, onAdFailed);
      return;
    }
    if (_isUnityInterstitialLoaded) {
      _showUnityInterstitial(onAdClosed, onAdFailed);
      return;
    }

    onAdFailed("No interstitial ads available currently.");
    _loadAdmobInterstitial();
    _loadUnityInterstitial();
  }

  // ---- INTERNAL SHOW IMPLEMENTATIONS ----

  void _showAdmobRewarded(VoidCallback onRewardEarned, VoidCallback onAdClosed, Function(String) onAdFailed) {
    _admobRewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) => debugPrint('AdMob Rewarded showed.'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _admobRewardedAd = null;
        onAdClosed();
        _loadAdmobRewarded(); // Auto-reload
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _admobRewardedAd = null;
        onAdFailed(error.message);
        _loadAdmobRewarded();
      },
    );

    _admobRewardedAd!.show(
      onUserEarnedReward: (AdWithoutView ad, RewardItem rewardItem) {
        onRewardEarned();
      },
    );
  }

  void _showAdmobInterstitial(VoidCallback onAdClosed, Function(String) onAdFailed) {
    _admobInterstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (ad) => debugPrint('AdMob Interstitial showed.'),
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _admobInterstitialAd = null;
        onAdClosed();
        _loadAdmobInterstitial(); // Auto-reload
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _admobInterstitialAd = null;
        onAdFailed(error.message);
        _loadAdmobInterstitial();
      },
    );

    _admobInterstitialAd!.show();
  }

  void _showUnityRewarded(VoidCallback onRewardEarned, VoidCallback onAdClosed, Function(String) onAdFailed) {
    UnityAds.showVideoAd(
      placementId: _unityRewardedId,
      onStart: (placementId) => debugPrint('Unity Rewarded started.'),
      onClick: (placementId) => debugPrint('Unity Rewarded clicked.'),
      onSkipped: (placementId) {
        _isUnityRewardedLoaded = false;
        onAdClosed();
        _loadUnityRewarded();
      },
      onComplete: (placementId) {
        _isUnityRewardedLoaded = false;
        onRewardEarned();
        onAdClosed();
        _loadUnityRewarded();
      },
      onFailed: (placementId, error, message) {
        _isUnityRewardedLoaded = false;
        onAdFailed(message);
        _loadUnityRewarded();
      },
    );
  }

  void _showUnityInterstitial(VoidCallback onAdClosed, Function(String) onAdFailed) {
    UnityAds.showVideoAd(
      placementId: _unityInterstitialId,
      onStart: (placementId) => debugPrint('Unity Interstitial started.'),
      onClick: (placementId) => debugPrint('Unity Interstitial clicked.'),
      onSkipped: (placementId) {
        _isUnityInterstitialLoaded = false;
        onAdClosed();
        _loadUnityInterstitial();
      },
      onComplete: (placementId) {
        _isUnityInterstitialLoaded = false;
        onAdClosed();
        _loadUnityInterstitial();
      },
      onFailed: (placementId, error, message) {
        _isUnityInterstitialLoaded = false;
        onAdFailed(message);
        _loadUnityInterstitial();
      },
    );
  }
}
