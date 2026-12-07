/// All ad code lives here, so ads can be switched off or replaced by a
/// "Remove ads" purchase later without touching the screens.
///
/// The IDs below are Google's public TEST ids. Replace them with your own
/// AdMob ids only for the Play Store release build.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdIds {
  static const banner = 'ca-app-pub-3940256099942544/6300978111'; // TEST
  static const interstitial = 'ca-app-pub-3940256099942544/1033173712'; // TEST
  static const rewarded = 'ca-app-pub-3940256099942544/5224354917'; // TEST
}

/// Max full-screen ads per day.
const int interstitialDailyCap = 3;

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  bool _ready = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  bool _rewardedLoading = false;

  /// Ads only on Android / iOS (not web, not desktop, not tests).
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get ready => _ready;

  Future<void> init() async {
    if (!supported) return;
    // Consent (UMP): required for users in Europe / UK. Shows a form only
    // where needed.
    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired((_) => _start()),
      (_) => _start(),
    );
  }

  Future<void> _start() async {
    if (_ready) return;
    if (!await ConsentInformation.instance.canRequestAds()) return;
    await MobileAds.instance.initialize();
    _ready = true;
    _loadInterstitial();
    loadRewarded();
  }

  /// A rewarded ad is loaded and can be shown now.
  bool get rewardedReady => _rewarded != null;

  /// Starts loading a rewarded ad (no-op if one is loaded or loading).
  void loadRewarded() {
    if (!_ready || _rewarded != null || _rewardedLoading) return;
    _rewardedLoading = true;
    RewardedAd.load(
      adUnitId: AdIds.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewarded = ad;
          _rewardedLoading = false;
        },
        onAdFailedToLoad: (_) {
          _rewarded = null;
          _rewardedLoading = false;
        },
      ),
    );
  }

  /// Shows the rewarded ad. Completes with true only if the user watched
  /// it to the end (AdMob's onUserEarnedReward), false otherwise.
  Future<bool> showRewarded() async {
    final ad = _rewarded;
    if (!_ready || ad == null) {
      loadRewarded();
      return false;
    }
    _rewarded = null;
    var earned = false;
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!closed.isCompleted) closed.complete();
        loadRewarded();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) closed.complete();
        loadRewarded();
      },
    );
    await ad.show(onUserEarnedReward: (_, _) => earned = true);
    await closed.future.timeout(const Duration(minutes: 3), onTimeout: () {});
    return earned;
  }

  void _loadInterstitial() {
    if (!_ready) return;
    InterstitialAd.load(
      adUnitId: AdIds.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (_) => _interstitial = null,
      ),
    );
  }

  /// Shows a full-screen ad if one is loaded and today's cap is not hit.
  /// Always completes (after the ad is closed, or at once).
  Future<void> maybeShowInterstitial() async {
    final ad = _interstitial;
    if (!_ready || ad == null) return;
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final key = 'ads_shown_$today';
    final shown = prefs.getInt(key) ?? 0;
    if (shown >= interstitialDailyCap) return;
    await prefs.setInt(key, shown + 1);
    _interstitial = null;
    final closed = Completer<void>();
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (a) {
        a.dispose();
        if (!closed.isCompleted) closed.complete();
        _loadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (a, _) {
        a.dispose();
        if (!closed.isCompleted) closed.complete();
        _loadInterstitial();
      },
    );
    await ad.show();
    await closed.future.timeout(const Duration(minutes: 2), onTimeout: () {});
  }
}

/// Banner at the bottom of a screen. Takes no space when ads are off.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (!AdService.instance.ready) return;
    _ad = BannerAd(
      adUnitId: AdIds.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => setState(() => _loaded = true),
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    )..load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
