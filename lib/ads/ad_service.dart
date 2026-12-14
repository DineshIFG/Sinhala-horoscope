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
  static const androidRealAppOpen =
      'ca-app-pub-6700526102533982/3557634769'; // App Open
  static const androidRealScreenInterstitial =
      'ca-app-pub-6700526102533982/5456894008'; // Screen Change Interstitial
  static const androidRealNative =
      'ca-app-pub-6700526102533982/1861409717'; // List Native
  static const androidRealUnlockRewarded =
      'ca-app-pub-6700526102533982/9707964352'; // Unlock Rewarded

  // Android, Google TEST ids.
  static const androidTestBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const androidTestInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const androidTestRewarded = 'ca-app-pub-3940256099942544/5224354917';
  static const androidTestAppOpen = 'ca-app-pub-3940256099942544/9257395921';
  static const androidTestNative = 'ca-app-pub-3940256099942544/2247696110';

  // iOS, real (AdMob app "LagnaChat" iOS, lk.lagnachat.app,
  // app id ca-app-pub-6700526102533982~4927819501).
  static const iosRealBanner =
      'ca-app-pub-6700526102533982/7515947681'; // Home Banner
  static const iosRealInterstitial =
      'ca-app-pub-6700526102533982/8170553802'; // Result Interstitial
  static const iosRealRewarded =
      'ca-app-pub-6700526102533982/6011294325'; // Coins Rewarded
  // No iOS units yet for app open and native: those ads are off in iOS
  // release builds. Screen change / unlock ads use the iOS units above.
  static const iosRealAppOpen = '';
  static const iosRealNative = '';

  // iOS, Google TEST ids.
  static const iosTestBanner = 'ca-app-pub-3940256099942544/2934735716';
  static const iosTestInterstitial = 'ca-app-pub-3940256099942544/4411468910';
  static const iosTestRewarded = 'ca-app-pub-3940256099942544/1712485313';
  static const iosTestAppOpen = 'ca-app-pub-3940256099942544/5575463023';
  static const iosTestNative = 'ca-app-pub-3940256099942544/3986624511';

  static String _pick(String real, String test) =>
      useReal && real.isNotEmpty ? real : test;

  /// Like [_pick], but null (ad off) in a release build without a real id,
  /// so we never ship Google's test ads.
  static String? _pickOrOff(String real, String test) =>
      useReal ? (real.isEmpty ? null : real) : test;

  static String get banner => _ios
      ? _pick(iosRealBanner, iosTestBanner)
      : _pick(androidRealBanner, androidTestBanner);
  static String get interstitial => _ios
      ? _pick(iosRealInterstitial, iosTestInterstitial)
      : _pick(androidRealInterstitial, androidTestInterstitial);
  static String get rewarded => _ios
      ? _pick(iosRealRewarded, iosTestRewarded)
      : _pick(androidRealRewarded, androidTestRewarded);
  static String get screenInterstitial => _ios
      ? _pick(iosRealInterstitial, iosTestInterstitial)
      : _pick(androidRealScreenInterstitial, androidTestInterstitial);
  static String get unlockRewarded => _ios
      ? _pick(iosRealRewarded, iosTestRewarded)
      : _pick(androidRealUnlockRewarded, androidTestRewarded);
  static String? get appOpen => _ios
      ? _pickOrOff(iosRealAppOpen, iosTestAppOpen)
      : _pickOrOff(androidRealAppOpen, androidTestAppOpen);
  static String? get native => _ios
      ? _pickOrOff(iosRealNative, iosTestNative)
      : _pickOrOff(androidRealNative, androidTestNative);
}

/// Max full-screen ads per day that the app shows on its own (app open +
/// screen change + porondam). Ads the user chooses (rewarded, "short ad")
/// do not count.
const int interstitialDailyCap = 5;

/// At least this long between two full-screen ads the app shows on its own
/// (counted from the last full-screen ad of any kind, rewarded included).
const Duration interstitialMinGap = Duration(minutes: 3);

/// App open ads per day (they also count in [interstitialDailyCap]).
const int appOpenDailyCap = 2;

/// The user must have been away this long before an app open ad.
const Duration appOpenMinAway = Duration(minutes: 1);

/// Google: an app open ad older than this may not pay. Load a new one.
const Duration appOpenMaxAge = Duration(hours: 4);

/// A screen change ad on every this-many-th return to the home screen.
const int screenChangeEvery = 3;

/// One loaded full-screen ad (interstitial or rewarded) for one ad unit.
class _FullScreenSlot<T extends AdWithoutView> {
  _FullScreenSlot(this.unitId, this._loader);

  final String Function() unitId;
  final void Function(String unitId, void Function(T) onLoaded, void Function() onFailed) _loader;
  T? ad;
  bool loading = false;
  DateTime? loadedAt;

  void load() {
    if (ad != null || loading) return;
    loading = true;
    _loader(unitId(), (a) {
      ad = a;
      loadedAt = DateTime.now();
      loading = false;
    }, () {
      ad = null;
      loading = false;
    });
  }

  /// Takes the loaded ad out of the slot.
  T? take() {
    final a = ad;
    ad = null;
    return a;
  }
}

class AdService {
  AdService._();
  static final AdService instance = AdService._();

  bool _ready = false;
  DateTime? _lastFullScreen;
  bool _showingFullScreen = false;
  DateTime? _pausedAt;
  int _homeReturns = 0;
  AppLifecycleListener? _lifecycle;

  static const _kFirstDay = 'ads_first_day';

  /// Becomes true once AdMob is started (after consent), so widgets that
  /// were built before that can load their ad.
  final ValueNotifier<bool> readyNotifier = ValueNotifier(false);

  static void _loadInterstitialUnit(String id, void Function(InterstitialAd) ok, void Function() fail) =>
      InterstitialAd.load(
        adUnitId: id,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(onAdLoaded: ok, onAdFailedToLoad: (_) => fail()),
      );

  static void _loadRewardedUnit(String id, void Function(RewardedAd) ok, void Function() fail) =>
      RewardedAd.load(
        adUnitId: id,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(onAdLoaded: ok, onAdFailedToLoad: (_) => fail()),
      );

  final _interstitial = _FullScreenSlot<InterstitialAd>(() => AdIds.interstitial, _loadInterstitialUnit);
  final _screenInterstitial =
      _FullScreenSlot<InterstitialAd>(() => AdIds.screenInterstitial, _loadInterstitialUnit);
  final _rewarded = _FullScreenSlot<RewardedAd>(() => AdIds.rewarded, _loadRewardedUnit);
  final _unlockRewarded = _FullScreenSlot<RewardedAd>(() => AdIds.unlockRewarded, _loadRewardedUnit);
  final _appOpen = _FullScreenSlot<AppOpenAd>(
    () => AdIds.appOpen ?? '',
    (id, ok, fail) => AppOpenAd.load(
      adUnitId: id,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(onAdLoaded: ok, onAdFailedToLoad: (_) => fail()),
    ),
  );

  /// Ads only on Android / iOS (not web, not desktop, not tests).
  bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get ready => _ready;

  Future<void> init() async {
    if (!supported) return;
    // Remember the install day: no ads the app chooses on that day.
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_kFirstDay) == null) await prefs.setString(_kFirstDay, _today());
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
    _interstitial.load();
    _screenInterstitial.load();
    loadRewarded();
    loadUnlockRewarded();
    _loadAppOpen();
    _lifecycle ??= AppLifecycleListener(
      onPause: () => _pausedAt = DateTime.now(),
      onResume: _onResume,
    );
  }

  static String _today() => DateTime.now().toIso8601String().substring(0, 10);

  Future<bool> _isFirstDay() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getString(_kFirstDay) ?? _today()) == _today();
  }

  bool get _gapOk {
    final last = _lastFullScreen;
    return last == null || DateTime.now().difference(last) >= interstitialMinGap;
  }

  /// Checks and counts the daily caps for an ad the app chooses to show.
  /// [extraKey]/[extraCap]: a second, per-kind cap (app open).
  Future<bool> _takeAutoSlot({String? extraKey, int? extraCap}) async {
    if (_showingFullScreen || !_gapOk) return false;
    if (await _isFirstDay()) return false;
    final prefs = await SharedPreferences.getInstance();
    final key = 'ads_shown_${_today()}';
    final shown = prefs.getInt(key) ?? 0;
    if (shown >= interstitialDailyCap) return false;
    String? k2;
    var shown2 = 0;
    if (extraKey != null) {
      k2 = '${extraKey}_${_today()}';
      shown2 = prefs.getInt(k2) ?? 0;
      if (shown2 >= extraCap!) return false;
    }
    await prefs.setInt(key, shown + 1);
    if (k2 != null) await prefs.setInt(k2, shown2 + 1);
    return true;
  }

  /// Shows a full-screen ad and waits until it is closed.
  /// [attach] sets the ad's fullScreenContentCallback.
  Future<void> _present<T extends AdWithoutView>(
    T ad,
    void Function(T ad, FullScreenContentCallback<T> cb) attach,
    Future<void> Function() show,
    VoidCallback reload, {
    Duration timeout = const Duration(minutes: 2),
  }) async {
    _showingFullScreen = true;
    _lastFullScreen = DateTime.now();
    final closed = Completer<void>();
    void done(T a) {
      a.dispose();
      if (!closed.isCompleted) closed.complete();
      reload();
    }

    attach(
      ad,
      FullScreenContentCallback<T>(
        onAdDismissedFullScreenContent: done,
        onAdFailedToShowFullScreenContent: (a, _) => done(a),
      ),
    );
    try {
      await show();
      await closed.future.timeout(timeout, onTimeout: () {});
    } finally {
      _showingFullScreen = false;
      // Count the gap from when the ad closed.
      _lastFullScreen = DateTime.now();
    }
  }

  // ---------------------------------------------------------------- rewarded

  /// A rewarded ad (for coins) is loaded and can be shown now.
  bool get rewardedReady => _rewarded.ad != null;

  /// Starts loading a rewarded ad (no-op if one is loaded or loading).
  void loadRewarded() {
    if (_ready) _rewarded.load();
  }

  /// Shows the rewarded ad for coins. Completes with true only if the user
  /// watched it to the end (AdMob's onUserEarnedReward), false otherwise.
  Future<bool> showRewarded() => _showRewardedFrom(_rewarded, loadRewarded);

  /// A rewarded ad for "watch an ad to unlock" is loaded.
  bool get unlockRewardedReady => _unlockRewarded.ad != null;

  void loadUnlockRewarded() {
    if (_ready) _unlockRewarded.load();
  }

  /// Like [showRewarded], from the "Unlock Rewarded" unit.
  Future<bool> showUnlockRewarded() => _showRewardedFrom(_unlockRewarded, loadUnlockRewarded);

  Future<bool> _showRewardedFrom(_FullScreenSlot<RewardedAd> slot, VoidCallback reload) async {
    final ad = _ready ? slot.take() : null;
    if (ad == null) {
      reload();
      return false;
    }
    var earned = false;
    await _present<RewardedAd>(ad, (a, cb) => a.fullScreenContentCallback = cb,
        () => ad.show(onUserEarnedReward: (_, _) => earned = true), reload,
        timeout: const Duration(minutes: 3));
    return earned;
  }

  // ------------------------------------------------------------ interstitial

  /// A full-screen (short, skippable) ad is loaded.
  bool get interstitialReady => _ready && _interstitial.ad != null;

  /// Shows a full-screen ad if one is loaded and the caps allow it
  /// (not on the install day, [interstitialDailyCap] a day, at least
  /// [interstitialMinGap] apart). Always completes (after the ad is
  /// closed, or at once).
  Future<void> maybeShowInterstitial() async {
    if (!interstitialReady) return;
    if (!await _takeAutoSlot()) return;
    await showInterstitialNow();
  }

  /// Shows the full-screen ad now (the user chose it, so no daily cap).
  /// True if an ad was shown.
  Future<bool> showInterstitialNow() async {
    final ad = _ready ? _interstitial.take() : null;
    if (ad == null) {
      if (_ready) _interstitial.load();
      return false;
    }
    await _present<InterstitialAd>(ad, (a, cb) => a.fullScreenContentCallback = cb, ad.show, _interstitial.load);
    return true;
  }

  /// Called when the user goes back to the home screen from another page
  /// (a natural break). Every [screenChangeEvery]-th time, shows the
  /// "Screen Change" full-screen ad if the caps allow it.
  Future<void> onBackToHome() async {
    if (!_ready) return;
    _homeReturns++;
    if (_homeReturns % screenChangeEvery != 0) return;
    if (_screenInterstitial.ad == null) {
      _screenInterstitial.load();
      _homeReturns--; // try again on the next return
      return;
    }
    if (!await _takeAutoSlot()) return;
    final ad = _screenInterstitial.take();
    if (ad == null) return;
    await _present<InterstitialAd>(
        ad, (a, cb) => a.fullScreenContentCallback = cb, ad.show, _screenInterstitial.load);
  }

  // ---------------------------------------------------------------- app open

  void _loadAppOpen() {
    if (_ready && AdIds.appOpen != null) _appOpen.load();
  }

  /// When the app comes back from the background after [appOpenMinAway],
  /// shows an app open ad (not on the install day, [appOpenDailyCap] a day).
  /// Not on a cold start: the app opens straight to the user's content.
  Future<void> _onResume() async {
    final away = _pausedAt;
    _pausedAt = null;
    if (!_ready || _showingFullScreen || away == null) return;
    if (DateTime.now().difference(away) < appOpenMinAway) return;
    final loadedAt = _appOpen.loadedAt;
    if (_appOpen.ad != null && loadedAt != null && DateTime.now().difference(loadedAt) > appOpenMaxAge) {
      _appOpen.take()?.dispose();
    }
    if (_appOpen.ad == null) {
      _loadAppOpen();
      return;
    }
    if (!await _takeAutoSlot(extraKey: 'appopen_shown', extraCap: appOpenDailyCap)) return;
    final ad = _appOpen.take();
    if (ad == null) return;
    await _present<AppOpenAd>(ad, (a, cb) => a.fullScreenContentCallback = cb, ad.show, _loadAppOpen);
  }
}

/// Tells [AdService] when the user goes back to the home screen from a
/// full page (not from a sheet or a dialog). Add it to MaterialApp's
/// navigatorObservers.
class AdRouteObserver extends NavigatorObserver {
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute && (previousRoute?.isFirst ?? false)) {
      // After the back animation, so the ad does not cover a half-closed page.
      Future.delayed(const Duration(milliseconds: 400), AdService.instance.onBackToHome);
    }
  }
}

/// Banner across the screen width (adaptive; falls back to 320x50).
/// Takes no space when ads are off or not loaded.
/// Above a bottom navigation bar leave [safeBottom] false (that bar
/// handles the phone's bottom inset); as a screen's only bottom bar set it.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key, this.safeBottom = false});

  final bool safeBottom;

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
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

  Future<void> _load() async {
    final width = MediaQuery.sizeOf(context).width.truncate();
    AdSize size = AdSize.banner;
    try {
      size = await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(width) ?? AdSize.banner;
    } catch (_) {}
    if (!mounted) return;
    _ad = BannerAd(
      adUnitId: AdIds.banner,
      size: size,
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
    final banner = Center(
      heightFactor: 1,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
    return widget.safeBottom ? SafeArea(top: false, child: banner) : banner;
  }
}

/// Native ad as a card inside a list ("List Native" unit, Google's small
/// template). Clearly marked as an ad. Takes no space when ads are off,
/// not loaded, or there is no native unit (iOS for now).
class AdNativeCard extends StatefulWidget {
  const AdNativeCard({super.key});

  @override
  State<AdNativeCard> createState() => _AdNativeCardState();
}

class _AdNativeCardState extends State<AdNativeCard> {
  NativeAd? _ad;
  bool _loaded = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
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
    final id = AdIds.native;
    if (id == null) return;
    final scheme = Theme.of(context).colorScheme;
    _ad = NativeAd(
      adUnitId: id,
      request: const AdRequest(),
      listener: NativeAdListener(
        onAdLoaded: (_) {
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, _) {
          ad.dispose();
          if (mounted) setState(() => _ad = null);
        },
      ),
      nativeTemplateStyle: NativeTemplateStyle(
        templateType: TemplateType.small,
        mainBackgroundColor: scheme.surfaceContainerLow,
        cornerRadius: 12,
        callToActionTextStyle: NativeTemplateTextStyle(
          textColor: scheme.onPrimary,
          backgroundColor: scheme.primary,
        ),
        primaryTextStyle: NativeTemplateTextStyle(textColor: scheme.onSurface),
        secondaryTextStyle: NativeTemplateTextStyle(textColor: scheme.onSurfaceVariant),
        tertiaryTextStyle: NativeTemplateTextStyle(textColor: scheme.onSurfaceVariant),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('දැන්වීම · Ad', style: Theme.of(context).textTheme.labelSmall),
        const SizedBox(height: 4),
        // Google's small template needs about 90-120 px of height.
        SizedBox(width: double.infinity, height: 110, child: AdWidget(ad: ad)),
      ]),
    );
  }
}
