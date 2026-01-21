import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider extends ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  User? user;
  bool loading = true;
  Map<String, dynamic>? profile;

  StreamSubscription<AuthState>? _subscription;

  AuthProvider() {
    _init();
  }

  void _init() {
    user = _supabase.auth.currentUser;

    _subscription = _supabase.auth.onAuthStateChange.listen((data) async {
      user = data.session?.user;
      if (user != null) {
        await loadProfile();
        debugPrint(user?.id.toString());
      } else {
        profile = null;
        loading = false;
        notifyListeners();
      }
    });
  }

  Future<void> loadProfile() async {
    if (user == null) return;
    loading = true;
    notifyListeners();

    final data = await _supabase
        .from('profiles')
        .select()
        .eq('id', user!.id)
        .maybeSingle();

    profile = data;
    loading = false;
    notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    loading = true;
    notifyListeners();

    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      user = response.user;
      if (user != null) {
        await loadProfile();
      }
      return user != null;
    } on AuthException catch (e) {
      debugPrint("Auth error: ${e.message}");
      return false;
    } catch (e) {
      debugPrint("Unexpected error: $e");
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<AuthResponse?> signUp({
    required String email,
    required String password,
  }) async {
    loading = true;
    notifyListeners();

    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
      );
      user = response.user;
      if (user != null) {
        await loadProfile();
      }
      return response;
    } on AuthException catch (e) {
      debugPrint("Sign up error: ${e.message}");
      return null;
    } catch (e) {
      debugPrint("Unexpected error: $e");
      return null;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    loading = true;
    notifyListeners();

    try {
      await _supabase.auth.signOut();
      user = null;
      profile = null;
    } catch (e) {
      debugPrint("Sign out error: $e");
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> updates) async {
    if (user == null) return false;

    loading = true;
    notifyListeners();

    try {
      await _supabase.from('profiles').update(updates).eq('id', user!.id);

      await loadProfile();

      return true;
    } catch (e) {
      debugPrint("Update profile error: $e");
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
