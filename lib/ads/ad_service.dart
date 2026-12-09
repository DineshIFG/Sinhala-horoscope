/// All ad code lives here, so ads can be switched off or replaced by a
/// "Remove ads" purchase later without touching the screens.
///
/// Release builds (Play Store) use our real AdMob ids. Debug and profile
/// builds (`flutter run`, tests) always use Google's public TEST ids, so we
/// never see or click a real ad while developing (AdMob can ban the
/// account for that). The AdMob *app* id is picked the same way in
/// android/app/build.gradle.kts (Android) and is in ios/Runner/Info.plist
/// (iOS, via GAD_APP_ID in ios/Flutter/Debug.xcconfig and Release.xcconfig).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdIds {
  static bool get _ios =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// Real ids only in a release build.
  static bool useReal = kReleaseMode;

  // Android, real (AdMob app "LagnaChat", lk.lagnachat.app,
  // app id ca-app-pub-6700526102533982~9156719456).
  static const androidRealBanner =
      'ca-app-pub-6700526102533982/9022143034'; // Home Banner
  static const androidRealInterstitial =
      'ca-app-pub-6700526102533982/6055913391'; // Result Interstitial
  static const androidRealRewarded =
      'ca-app-pub-6700526102533982/1094009562'; // Coins Rewarded

  // Android, Google TEST ids.
  static const androidTestBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const androidTestInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const androidTestRewarded = 'ca-app-pub-3940256099942544/5224354917';

  // iOS, real (AdMob app "LagnaChat" iOS, lk.lagnachat.app,
  // app id ca-app-pub-6700526102533982~4927819501).
  static const iosRealBanner =
      'ca-app-pub-6700526102533982/7515947681'; // Home Banner
  static const iosRealInterstitial =
      'ca-app-pub-6700526102533982/8170553802'; // Result Interstitial
  static const iosRealRewarded =
      'ca-app-pub-6700526102533982/6011294325'; // Coins Rewarded

  // iOS, Google TEST ids.
  static const iosTestBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const iosTestInterstitial = 'ca-app-pub-3940256099942544/4411468910';
  static const iosTestRewarded = 'ca-app-pub-3940256099942544/1712485313';

  static String _pick(String real, String test) =>
      useReal && real.isNotEmpty ? real : test;

  static String get banner => _ios
      ? _pick(iosRealBanner, iosTestBanner)
      : _pick(androidRealBanner, androidTestBanner);
  static String get interstitial => _ios
      ? _pick(iosRealInterstitial, iosTestInterstitial)
      : _pick(androidRealInterstitial, androidTestInterstitial);
  static String get rewarded => _ios
      ? _pick(iosRealRewarded, iosTestRewarded)
      : _pick(androidRealRewarded, androidTestRewarded);
}

/// Max full-screen ads per day that the app shows on its own.
const int interstitialDailyCap = 3;

/// At least this long between two full-screen ads the app shows on its own
/// (counted from the last full-screen ad of any kind).
const Duration interstitialMinGap = Duration(minutes: 4);

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  bool _ready = false;
  DateTime? _lastFullScreen;

  /// Becomes true once AdMob is started (after consent), so widgets that
  /// were built before that can load their ad.
  final ValueNotifier<bool> readyNotifier = ValueNotifier(false);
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
    readyNotifier.value = true;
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
    _lastFullScreen = DateTime.now();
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

  /// A full-screen (short, skippable) ad is loaded.
  bool get interstitialReady => _ready && _interstitial != null;

  /// Shows a full-screen ad if one is loaded, today's cap is not hit and
  /// the last one was more than [interstitialMinGap] ago.
  /// Always completes (after the ad is closed, or at once).
  Future<void> maybeShowInterstitial() async {
    if (!interstitialReady) return;
    final last = _lastFullScreen;
    if (last != null && DateTime.now().difference(last) < interstitialMinGap) {
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final key = 'ads_shown_$today';
    final shown = prefs.getInt(key) ?? 0;
    if (shown >= interstitialDailyCap) return;
    await prefs.setInt(key, shown + 1);
    await showInterstitialNow();
  }

  /// Shows the full-screen ad now (the user chose it, so no daily cap).
  /// True if an ad was shown.
  Future<bool> showInterstitialNow() async {
    final ad = _interstitial;
    if (!_ready || ad == null) {
      _loadInterstitial();
      return false;
    }
    _interstitial = null;
    _lastFullScreen = DateTime.now();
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
    return true;
  }
}

/// Banner (320x50). Takes no space when ads are off or not loaded.
/// Put it above the bottom navigation bar (that bar handles the phone's
/// bottom inset).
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
    if (AdService.instance.ready) {
      _load();
    } else {
      AdService.instance.readyNotifier.addListener(_onReady);
    }
  }

  void _onReady() {
    if (!AdService.instance.ready || _ad != null || !mounted) return;
    AdService.instance.readyNotifier.removeListener(_onReady);
    _load();
  }

  void _load() {
    _ad = BannerAd(
      adUnitId: AdIds.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    AdService.instance.readyNotifier.removeListener(_onReady);
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _ad;
    if (ad == null || !_loaded) return const SizedBox.shrink();
    return Center(
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
