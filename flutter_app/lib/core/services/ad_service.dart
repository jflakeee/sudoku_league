import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'dart:io';

import '../constants/game_constants.dart';

// TODO: Replace test ad unit IDs in game_constants.dart with real IDs after AdMob approval.
class AdService {
  static String get bannerAdUnitId =>
      Platform.isAndroid ? kTestBannerAndroid : kTestBannerIos;
  static String get interstitialAdUnitId =>
      Platform.isAndroid ? kTestInterstitialAndroid : kTestInterstitialIos;
  static String get rewardedAdUnitId =>
      Platform.isAndroid ? kTestRewardedAndroid : kTestRewardedIos;

  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;
  bool _isInitialized = false;

  Future<void> initialize() async {
    if (_isInitialized) return;
    await MobileAds.instance.initialize();
    _isInitialized = true;
    _loadInterstitialAd();
    _loadRewardedAd();
  }

  BannerAd createBannerAd() {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
        },
      ),
    );
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadInterstitialAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
        },
      ),
    );
  }

  Future<void> showInterstitialAd() async {
    if (_interstitialAd != null) {
      await _interstitialAd!.show();
      _interstitialAd = null;
    }
  }

  void _loadRewardedAd() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadRewardedAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
        },
      ),
    );
  }

  bool get isRewardedAdReady => _rewardedAd != null;

  Future<bool> showRewardedAd({required void Function(RewardItem reward) onRewarded}) async {
    if (_rewardedAd == null) return false;
    await _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) => onRewarded(reward),
    );
    _rewardedAd = null;
    return true;
  }

  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
  }
}
