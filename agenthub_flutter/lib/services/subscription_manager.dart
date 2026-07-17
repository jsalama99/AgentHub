import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/subscription.dart';

/// Mirrors [SubscriptionManager] from the iOS app.
class SubscriptionManager extends ChangeNotifier {
  SubscriptionManager() {
    _load();
  }

  static const _subscriptionKey = 'currentSubscription';
  final _uuid = const Uuid();

  Subscription? currentSubscription;
  bool isLoading = false;

  Subscription subscriptionForUser(String userId) {
    if (currentSubscription != null && currentSubscription!.userId == userId) {
      return currentSubscription!;
    }
    return Subscription(
      id: _uuid.v4(),
      userId: userId,
      tier: SubscriptionTier.free,
      startDate: DateTime.now(),
    );
  }

  Future<void> updateSubscription(Subscription subscription) async {
    currentSubscription = subscription;
    await _save();
    notifyListeners();
  }

  Future<void> upgradeToTier(SubscriptionTier tier, String userId) async {
    isLoading = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(seconds: 1));

    currentSubscription = Subscription(
      id: currentSubscription?.id ?? _uuid.v4(),
      userId: userId,
      tier: tier,
      startDate: DateTime.now(),
      isActive: true,
      autoRenew: false,
    );
    await _save();
    isLoading = false;
    notifyListeners();
  }

  Future<void> _save() async {
    if (currentSubscription == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _subscriptionKey,
      jsonEncode(currentSubscription!.toJson()),
    );
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_subscriptionKey);
    if (raw != null) {
      try {
        currentSubscription = Subscription.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    notifyListeners();
  }
}
