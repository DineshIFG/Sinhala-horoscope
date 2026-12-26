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

  /// Full palm (හස්ත රේඛා) report for one person.
  static const palmReportCost = 10;

  /// Full list of one subha nakath search.
  static const muhurtaCost = 10;

  /// Charts that can be opened free each day. After that, each new chart
  /// costs [viewCost] coins or one short ad (that chart is then open for
  /// the rest of the day).
  static const freeViewsPerDay = 3;
  static const viewCost = 5;

  /// Nakath PDF (baby nakath / one event's list).
  static const nakathPdfCost = 15;

  /// New user who installed from a friend's invite link.
  static const friendBonus = 30;

  /// For sharing a card or the invite link, up to [sharesPerDay] a day.
  static const shareBonus = 5;
  static const sharesPerDay = 3;

  /// Opening the app [streakDays] days in a row.
  static const streakDays = 7;
  static const streakBonus = 15;

  /// One missed day is forgiven, at most once in this many days.
  static const streakGraceEvery = 7;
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
  int _streak = 0;
  int _lastStreakBonus = 0;

  static const _kStreak = 'coins_streak';
  static const _kGrace = 'coins_streak_grace';

  int get balance => _balance;

  /// Coins given by [load] today as the daily bonus (0 if none).
  int get lastDailyBonus => _lastDailyBonus;

  /// Days in a row the app was opened (today included).
  int get streak => _streak;

  /// Different days the app was opened on, ever.
  int get daysUsed => _daysUsed;
  int _daysUsed = 0;
  static const _kDaysUsed = 'days_used';

  /// Coins for opening the app tomorrow (with the streak bonus when due).
  int get tomorrowCoins =>
      CoinRules.dailyBonus + ((_streak + 1) % CoinRules.streakDays == 0 ? CoinRules.streakBonus : 0);

  /// Coins given by [load] today for the streak (0 if none).
  int get lastStreakBonus => _lastStreakBonus;

  static String _day(DateTime t) => t.toIso8601String().substring(0, 10);

  /// Loads the wallet and gives the welcome and daily bonus.
  Future<void> load({DateTime? now}) async {
    final p = _prefs = await SharedPreferences.getInstance();
    _balance = p.getInt(_kBalance) ?? 0;
    _unlocked = (p.getStringList(_kUnlocked) ?? const []).toSet();
    _lastDailyBonus = 0;
    _lastStreakBonus = 0;
    _streak = p.getInt(_kStreak) ?? 0;
    _daysUsed = p.getInt(_kDaysUsed) ?? 0;
    if (!(p.getBool(_kStarted) ?? false)) {
      _balance += CoinRules.welcomeBonus;
      await p.setBool(_kStarted, true);
    }
    final t = now ?? DateTime.now();
    final today = _day(t);
    final last = p.getString(_kBonusDay);
    if (last != today) {
      _balance += CoinRules.dailyBonus;
      _lastDailyBonus = CoinRules.dailyBonus;
      final yesterday = _day(DateTime(t.year, t.month, t.day - 1));
      if (last == yesterday) {
        _streak++;
      } else if (last == _day(DateTime(t.year, t.month, t.day - 2)) && _graceFree(p.getString(_kGrace), t)) {
        // Exactly one day missed: keep the streak.
        _streak++;
        await p.setString(_kGrace, today);
      } else {
        _streak = 1;
      }
      _daysUsed = (p.getInt(_kDaysUsed) ?? 0) + 1;
      await p.setInt(_kDaysUsed, _daysUsed);
      if (_streak % CoinRules.streakDays == 0) {
        _balance += CoinRules.streakBonus;
        _lastStreakBonus = CoinRules.streakBonus;
      }
      await p.setString(_kBonusDay, today);
      await p.setInt(_kStreak, _streak);
    }
    await p.setInt(_kBalance, _balance);
    notifyListeners();
  }

  static bool _graceFree(String? lastUsed, DateTime now) {
    final d = lastUsed == null ? null : DateTime.tryParse(lastUsed);
    return d == null ||
        DateTime.utc(now.year, now.month, now.day).difference(DateTime.utc(d.year, d.month, d.day)).inDays >=
            CoinRules.streakGraceEvery;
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

  static const _kViewDay = 'views_day';
  static const _kViewIds = 'views_ids';

  Future<List<String>> _viewedToday(DateTime now) async {
    final p = await _p;
    if (p.getString(_kViewDay) != _day(now)) return [];
    return p.getStringList(_kViewIds) ?? [];
  }

  /// True if chart [id] can be opened without paying: it was already opened
  /// today, or today's free charts are not used up (then it is counted).
  Future<bool> takeFreeView(String id, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    final seen = await _viewedToday(t);
    if (seen.contains(id)) return true;
    if (seen.length >= CoinRules.freeViewsPerDay) return false;
    await markViewed(id, now: t);
    return true;
  }

  /// Records chart [id] as open for today (after a coin or ad payment).
  Future<void> markViewed(String id, {DateTime? now}) async {
    final t = now ?? DateTime.now();
    final seen = await _viewedToday(t);
    if (seen.contains(id)) return;
    final p = await _p;
    await p.setString(_kViewDay, _day(t));
    await p.setStringList(_kViewIds, [...seen, id]);
  }

  /// Adds coins given as a bonus (friend link, sharing, streak).
  Future<void> gift(int n) => _add(n);

  /// Spends [n] coins. False if the balance is too small.
  Future<bool> spend(int n) async {
    if (_balance < n) return false;
    await _add(-n);
    return true;
  }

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
    _lastStreakBonus = 0;
    _streak = 0;
    _daysUsed = 0;
  }
}
