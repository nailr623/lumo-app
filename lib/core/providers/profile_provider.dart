import 'package:flutter/material.dart';
import '../services/profile_service.dart';
import '../state/lumo_state.dart';

class ProfileProvider extends ChangeNotifier {
  final ProfileService _profileService = ProfileService();
  LumoState<LumoUserProfile> _state = LumoState.initial();

  LumoState<LumoUserProfile> get state => _state;

  Future<void> loadProfile([String? userId]) async {
    if (userId == null) return;

    _state = LumoState.loading();
    notifyListeners();

    try {
      final profile = await _profileService.fetchProfile(userId);
      _state = LumoState.success(profile);
    } catch (e) {
      _state = LumoState.error("Identity Core offline: ${e.toString()}");
    }

    notifyListeners();
  }

  Future<void> syncProfile() async {
    // Try to restore from cache or wait for a manual load with userId
    await loadProfile(null);
  }

  Future<void> updateProfile(LumoUserProfile updatedProfile) async {
    _state = LumoState.loading();
    notifyListeners();

    try {
      await _profileService.updateProfile(updatedProfile);
      _state = LumoState.success(updatedProfile);
    } catch (e) {
      _state = LumoState.error("Update failed: $e");
    }

    notifyListeners();
  }
}
