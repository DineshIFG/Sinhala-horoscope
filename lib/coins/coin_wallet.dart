/// Kasi (coins): users earn them by watching a rewarded ad or by opening
/// the app each day, and spend them to unlock extras (first: the palapala
/// PDF). Everything is saved on the phone only.
///
/// Note: the balance lives in SharedPreferences, so a rooted phone could
/// change it. That is fine for unlocking small extras; never sell coins
/// for money with this store.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Prices and rewards in one place, so they are easy to tune.
class CoinRules {
  static const welcomeBonus = 20;
  static const dailyBonus = 5;
  static const perAd = 10;

  /// Rewarded ads that pay coins per day.
  static const adsPerDay = 10;

  /// Palapala PDF for one horoscope (re-downloads of it are free).
  static const pdfCost = 20;

  /// Full porondam report (all 20 with reasons, papa) for one couple.
  static const porondamCost = 15;

  /// Next 12 months palapala for one horoscope.
  static const yearAheadCost = 15;

  /// Baby name letters for one horoscope.
  static const nameLettersCost = 10;

  /// Full list of one subha nakath search.
  static const muhurtaCost = 10;
}

class CoinWallet extends ChangeNotifier {
  CoinWallet._();
  static final CoinWallet instance = CoinWallet._();

  static const _kBalance = 'coins_balance';
  static const _kStarted = 'coins_started';
  static const _kBonusDay = 'coins_bonus_day';
  static const _kAdsDay = 'coins_ads_day';
  static const _kAdsCount = 'coins_ads_count';
  static const _kUnlocked = 'coins_unlocked';

  SharedPreferences? _prefs;
  int _balance = 0;
  Set<String> _unlocked = {};
  int _lastDailyBonus = 0;

  int get balance => _balance;

  /// Coins given by [load] today as the daily bonus (0 if none).
  int get lastDailyBonus => _lastDailyBonus;

  static String _day(DateTime t) => t.toIso8601String().substring(0, 10);

  /// Loads the wallet and gives the welcome and daily bonus.
  Future<void> load({DateTime? now}) async {
    final p = _prefs = await SharedPreferences.getInstance();
    _balance = p.getInt(_kBalance) ?? 0;
    _unlocked = (p.getStringList(_kUnlocked) ?? const []).toSet();
    _lastDailyBonus = 0;
    if (!(p.getBool(_kStarted) ?? false)) {
      _balance += CoinRules.welcomeBonus;
      await p.setBool(_kStarted, true);
    }
    final today = _day(now ?? DateTime.now());
    if (p.getString(_kBonusDay) != today) {
      _balance += CoinRules.dailyBonus;
      _lastDailyBonus = CoinRules.dailyBonus;
      await p.setString(_kBonusDay, today);
    }
    await p.setInt(_kBalance, _balance);
    notifyListeners();
  }

  Future<SharedPreferences> get _p async => _prefs ??= await SharedPreferences.getInstance();

  /// Rewarded ads that can still pay coins today.
  Future<int> adsLeftToday({DateTime? now}) async {
    final p = await _p;
    final today = _day(now ?? DateTime.now());
    final used = p.getString(_kAdsDay) == today ? (p.getInt(_kAdsCount) ?? 0) : 0;
    return CoinRules.adsPerDay - used;
  }

  /// Call when the user has earned the reward of a rewarded ad.
  /// Returns the coins added (0 when today's limit is reached).
  Future<int> rewardAd({DateTime? now}) async {
    if (await adsLeftToday(now: now) <= 0) return 0;
    final p = await _p;
    final today = _day(now ?? DateTime.now());
    final used = p.getString(_kAdsDay) == today ? (p.getInt(_kAdsCount) ?? 0) : 0;
    await p.setString(_kAdsDay, today);
    await p.setInt(_kAdsCount, used + 1);
    await _add(CoinRules.perAd);
    return CoinRules.perAd;
  }

  Future<void> _add(int n) async {
    _balance += n;
    await (await _p).setInt(_kBalance, _balance);
    notifyListeners();
  }

  bool isUnlocked(String key) => _unlocked.contains(key);

  /// Spends [cost] coins to unlock [key] for good. False if not enough coins.
  /// Already unlocked keys cost nothing.
  Future<bool> unlock(String key, int cost) async {
    if (isUnlocked(key)) return true;
    if (_balance < cost) return false;
    _balance -= cost;
    await _markUnlocked(key);
    return true;
  }

  /// Unlocks [key] without coins (when no ad could be shown).
  Future<void> unlockFree(String key) => _markUnlocked(key);

  Future<void> _markUnlocked(String key) async {
    _unlocked.add(key);
    final p = await _p;
    await p.setInt(_kBalance, _balance);
    await p.setStringList(_kUnlocked, _unlocked.toList());
    notifyListeners();
  }

  @visibleForTesting
  void resetForTest() {
    _prefs = null;
    _balance = 0;
    _unlocked = {};
    _lastDailyBonus = 0;
  }
}
