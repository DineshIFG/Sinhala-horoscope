import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hadahana/ads/ad_service.dart';

void main() {
  tearDown(() {
    AdIds.useReal = kReleaseMode;
    debugDefaultTargetPlatformOverride = null;
  });

  test('debug and test builds use Google TEST ids', () {
    expect(AdIds.useReal, isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(AdIds.rewarded, AdIds.androidTestRewarded);
    expect(AdIds.banner, AdIds.androidTestBanner);
    expect(AdIds.interstitial, AdIds.androidTestInterstitial);
  });

  test('release on Android uses the real LagnaChat ids', () {
    AdIds.useReal = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    expect(AdIds.rewarded, 'ca-app-pub-6700526102533982/1094009562');
    expect(AdIds.banner, 'ca-app-pub-6700526102533982/9022143034');
    expect(AdIds.interstitial, 'ca-app-pub-6700526102533982/6055913391');
  });

  test('debug and test builds use Google TEST ids on iOS', () {
    expect(AdIds.useReal, isFalse);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(AdIds.rewarded, AdIds.iosTestRewarded);
    expect(AdIds.banner, AdIds.iosTestBanner);
    expect(AdIds.interstitial, AdIds.iosTestInterstitial);
  });

  test('release on iOS uses the real LagnaChat iOS ids', () {
    AdIds.useReal = true;
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    expect(AdIds.rewarded, 'ca-app-pub-6700526102533982/6011294325');
    expect(AdIds.banner, 'ca-app-pub-6700526102533982/7515947681');
    expect(AdIds.interstitial, 'ca-app-pub-6700526102533982/8170553802');
  });
}
