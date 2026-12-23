import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';

/// Email + password login using Supabase's built-in email/password auth.
class AuthProvider extends ChangeNotifier {
  late final StreamSubscription<AuthState> _sub;

  AuthProvider() {
    _sub = supabase.auth.onAuthStateChange.listen((_) => notifyListeners());
  }

  static String _clean(String email) => email.trim().toLowerCase();

  User? get user => supabase.auth.currentUser;
  String? get userId => user?.id;
  bool get isSignedIn => supabase.auth.currentSession != null;

  String get name => (user?.userMetadata?['name'] as String?)?.trim() ?? '';

  String get email => user?.email ?? '';

  Future<void> signIn({required String email, required String password}) async {
    await supabase.auth.signInWithPassword(
      email: _clean(email),
      password: password,
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final res = await supabase.auth.signUp(
      email: _clean(email),
      password: password,
      data: {'name': name},
    );
    // A null session means "Confirm email" is still ON in the dashboard.
    if (res.session == null) throw StateError('email_confirmation_on');
  }

  /// Emails a 6-digit code to a registered address (Supabase "Reset password"
  /// template). Unknown emails get no mail but no error either.
  Future<void> sendResetCode(String email) =>
      supabase.auth.resetPasswordForEmail(_clean(email));

  /// Checks the emailed code. On success Supabase signs the user in with a
  /// short-lived recovery session, which [updatePassword] then uses.
  Future<void> verifyResetCode({
    required String email,
    required String code,
  }) async {
    await supabase.auth.verifyOTP(
      email: _clean(email),
      token: code.trim(),
      type: OtpType.recovery,
    );
  }

  Future<void> updatePassword(String newPassword) async {
    await supabase.auth.updateUser(UserAttributes(password: newPassword));
  }

  bool? _paid; // null until the server has been asked
  bool get hasPaid => _paid ?? false;

  /// Reads profiles.is_paid from the server. Errors propagate; until a read
  /// succeeds the flag stays "not paid".
  Future<bool> refreshPaid() async {
    final id = userId;
    if (id == null) return false;
    try {
      final row = await supabase
          .from('profiles')
          .select('is_paid')
          .eq('id', id)
          .maybeSingle();
      _paid = row?['is_paid'] == true;
    } finally {
      notifyListeners();
    }
    return hasPaid;
  }

  /// Permanently deletes the account through the `delete-account` edge
  /// function (photos, listing, reviews, chats and the login all go), then
  /// drops the now-invalid local session. Throws if the server refuses.
  Future<void> deleteAccount() async {
    final res = await supabase.functions.invoke('delete-account');
    final data = res.data;
    if (data is! Map || data['deleted'] != true) {
      throw StateError('delete_failed');
    }
    _paid = null;
    try {
      await supabase.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      // The user no longer exists server-side; the local session is junk.
    }
  }

  Future<void> signOut() async {
    _paid = null;
    await supabase.auth.signOut();
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
