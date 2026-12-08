/// Invite links and the friend bonus. There is no server, so:
/// - a new user who installs from a friend's link gets [CoinRules.friendBonus]
///   coins (the Play Install Referrer tells us the link was used);
/// - the person who shares gets [CoinRules.shareBonus] coins per share, a
///   few times a day (we cannot see whether the friend installed).
library;

import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:play_install_referrer/play_install_referrer.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../coins/coin_wallet.dart';

const String appPackage = 'lk.hadahana.hadahana';
const String playStoreUrl = 'https://play.google.com/store/apps/details?id=$appPackage';

/// The App Store id (the number in the App Store link, e.g. 6739012345).
/// Fill it in once the app is created in App Store Connect; until then an
/// iPhone shares the Play Store link.
const String appStoreId = '';
String get appStoreUrl => 'https://apps.apple.com/app/id$appStoreId';

class Referral {
  Referral._();
  static final Referral instance = Referral._();

  static const _kCode = 'ref_code';
  static const _kChecked = 'ref_checked';
  static const _kShareDay = 'ref_share_day';
  static const _kShareCount = 'ref_share_count';

  String _code = '';

  /// This phone's invite code (made once).
  String get code => _code;

  /// Store link to share. Android: Play Store link that carries this
  /// phone's code. iPhone: the App Store link (the App Store cannot pass a
  /// code, so a friend who installs on an iPhone gets no friend bonus).
  String get link => linkFor(ios: !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS);

  String linkFor({required bool ios}) {
    if (ios && appStoreId.isNotEmpty) return appStoreUrl;
    return '$playStoreUrl&referrer=${Uri.encodeComponent('ref=$_code')}';
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    _code = p.getString(_kCode) ?? '';
    if (_code.isEmpty) {
      const abc = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      final r = Random.secure();
      _code = List.generate(6, (_) => abc[r.nextInt(abc.length)]).join();
      await p.setString(_kCode, _code);
    }
  }

  /// The friend's code in a Play referrer string, or null.
  static String? codeIn(String? referrer) {
    if (referrer == null) return null;
    final m = RegExp(r'(?:^|&)ref=([A-Z0-9]{4,12})').firstMatch(Uri.decodeComponent(referrer));
    return m?.group(1);
  }

  /// Once per install: if it came from a friend's link, give the bonus.
  /// Returns the coins given (0 if none). [readReferrer] is replaced in tests.
  Future<int> checkInstall({Future<String?> Function()? readReferrer}) async {
    final p = await SharedPreferences.getInstance();
    if (p.getBool(_kChecked) ?? false) return 0;
    String? raw;
    try {
      if (readReferrer != null) {
        raw = await readReferrer();
      } else if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        raw = (await PlayInstallReferrer.installReferrer).installReferrer;
      }
    } catch (e) {
      debugPrint('referrer: $e');
      return 0; // try again next start
    }
    await p.setBool(_kChecked, true);
    final friend = codeIn(raw);
    if (friend == null || friend == _code) return 0;
    await CoinWallet.instance.gift(CoinRules.friendBonus);
    return CoinRules.friendBonus;
  }

  /// Call after the user shared something. Returns coins given.
  Future<int> rewardShare({DateTime? now}) async {
    final p = await SharedPreferences.getInstance();
    final day = (now ?? DateTime.now()).toIso8601String().substring(0, 10);
    final used = p.getString(_kShareDay) == day ? (p.getInt(_kShareCount) ?? 0) : 0;
    if (used >= CoinRules.sharesPerDay) return 0;
    await p.setString(_kShareDay, day);
    await p.setInt(_kShareCount, used + 1);
    await CoinWallet.instance.gift(CoinRules.shareBonus);
    return CoinRules.shareBonus;
  }
}
