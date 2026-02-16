import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syndrok/core/storage/user_scoped_storage.dart';
import 'package:syndrok/features/auth/presentation/auth_providers.dart';
import 'package:syndrok/features/auth/presentation/auth_state.dart';
import 'package:syndrok/data/repositories/mood_repository.dart';
import 'package:syndrok/features/mood/data/mood_entry.dart';
import 'providers/mood_providers.dart';

class MoodController extends AsyncNotifier<List<MoodEntry>> {
  static const _storageKey = 'mood_entries';
  late final MoodRepository _repo;

  @override
  Future<List<MoodEntry>> build() async {
    // 🔐 Tie lifecycle to auth
    final authStatus = ref.watch(authStatusProvider);

    if (authStatus != AuthStatus.authenticated) {
      return [];
    }

    _repo = ref.read(moodRepositoryProvider);

    // 1️⃣ Load local first (fast UI)
    final localMoods = await _loadLocal();

    // Show local immediately
    state = AsyncValue.data(localMoods);

    // 2️⃣ Fetch backend (source of truth)
    try {
      final remoteMoods = await _repo.fetchMoods();
      await _saveLocal(remoteMoods);
      return remoteMoods;
    } catch (_) {
      // ⚠️ Empty/local fallback is VALID
      return localMoods;
    }
  }

  Future<void> addMood(MoodEntry entry) async {
    final current = state.value ?? [];
    final updated = [entry, ...current];

    // Optimistic UI
    state = AsyncValue.data(updated);
    await _saveLocal(updated);

    await _repo.saveMood(entry);
  }

  // ─────────────────────────────
  // Local storage helpers
  // ─────────────────────────────

  Future<List<MoodEntry>> _loadLocal() async {
    final raw = await UserScopedStorage.getString(_storageKey);
    if (raw == null) return [];

    final decoded = jsonDecode(raw) as List;
    return decoded.map((e) => MoodEntry.fromJson(e)).toList();
  }

  Future<void> _saveLocal(List<MoodEntry> moods) async {
    await UserScopedStorage.setString(
      _storageKey,
      jsonEncode(moods.map((e) => e.toJson()).toList()),
    );
  }

  MoodEntry? get latest =>
      state.value != null && state.value!.isNotEmpty
          ? state.value!.first
          : null;
}
