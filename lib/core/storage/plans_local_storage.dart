import 'dart:convert';

import 'package:yakku/core/storage/preference_storage_service.dart';
import 'package:yakku/core/storage/storage_keys.dart';
import 'package:yakku/data/models/plans/yakku_plan.dart';
import 'package:yakku/data/models/user/user_profile_response.dart';

/// The plans catalog and the user's current plan, kept on the device as JSON.
/// Anything missing or unreadable comes back as empty.
class PlansLocalStorage {
  PlansLocalStorage({PreferenceStorageService? prefs})
    : _prefs = prefs ?? PreferenceStorageService();

  final PreferenceStorageService _prefs;

  Future<List<YakkuPlan>> readCatalog() async {
    final raw = await _prefs.read(StorageKeys.plansCatalog);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final item in decoded)
          if (item is Map<String, dynamic>) YakkuPlan.fromJson(item),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> writeCatalog(List<YakkuPlan> plans) async {
    await _prefs.update(
      StorageKeys.plansCatalog,
      jsonEncode([for (final plan in plans) plan.toJson()]),
    );
  }

  Future<UserPlanResponse?> readCurrentPlan() async {
    final raw = await _prefs.read(StorageKeys.currentPlanDetails);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return UserPlanResponse.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  /// Saves the current plan; null (no plan) removes the saved copy.
  Future<void> writeCurrentPlan(UserPlanResponse? plan) async {
    if (plan == null) {
      await clearCurrentPlan();
      return;
    }
    await _prefs.update(
      StorageKeys.currentPlanDetails,
      jsonEncode(plan.toJson()),
    );
  }

  Future<void> clearCurrentPlan() async {
    await _prefs.delete(StorageKeys.currentPlanDetails);
  }
}
