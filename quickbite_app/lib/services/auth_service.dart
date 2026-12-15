import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import 'backend.dart';

/// Emails that get the admin role. Everyone else is a customer.
/// Keep this list in sync with `firestore.rules`.
const adminEmails = ['admin@quickbite.com', 'manager@quickbite.com'];

class _Account {
  final String password;
  final AppUser user;
  _Account(this.password, this.user);
}

/// One login for everyone. The account's role decides which panel opens.
///
/// With Firebase: Firebase Auth checks the password and the `users/{uid}`
/// document holds the profile and role. The demo accounts below are created in
/// Firebase the first time someone logs in with them, so a fresh project works.
/// Without Firebase (Linux, tests): the same accounts live in memory.
class AuthService extends ChangeNotifier {
  final Map<String, _Account> _accounts = {
    'admin@quickbite.com': _Account(
      'admin123',
      AppUser(
        id: 'admin_1',
        name: 'Admin',
        email: 'admin@quickbite.com',
        phone: '+92 51 1234567',
        address: 'F-8 Markaz, Islamabad',
        role: UserRole.admin,
      ),
    ),
    'manager@quickbite.com': _Account(
      'manager123',
      AppUser(
        id: 'admin_2',
        name: 'Restaurant Manager',
        email: 'manager@quickbite.com',
        phone: '+92 51 7654321',
        address: 'F-8 Markaz, Islamabad',
        role: UserRole.admin,
      ),
    ),
    'ali.khan@gmail.com': _Account(
      'ali12345',
      AppUser(
        id: 'cust_ali',
        name: 'Ali Khan',
        email: 'ali.khan@gmail.com',
        phone: '+92 300 1234567',
        address: 'Street 5, F-8/3, Islamabad',
      ),
    ),
  };

  AppUser? _currentUser;
  AppUser? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  List<AppUser> _remoteAdmins = [];
  List<AppUser> get admins => Backend.enabled
      ? _remoteAdmins
      : _accounts.values.map((a) => a.user).where((u) => u.isAdmin).toList();

  // ---------------- Firebase ----------------

  /// Reads the profile for a signed-in Firebase user, creating it if missing.
  Future<AppUser> _profileFor(User fbUser, {String? name, String? phone}) async {
    final ref = Backend.db.collection('users').doc(fbUser.uid);
    final snap = await ref.get();
    if (snap.exists) return AppUser.fromMap(fbUser.uid, snap.data()!);
    final email = (fbUser.email ?? '').toLowerCase();
    final demo = _accounts[email]?.user;
    final user = AppUser(
      id: fbUser.uid,
      name: name ?? demo?.name ?? _nameFromEmail(email),
      email: email,
      phone: phone ?? demo?.phone ?? '',
      address: demo?.address ?? 'Islamabad',
      role: adminEmails.contains(email) ? UserRole.admin : UserRole.customer,
    );
    await ref.set({...user.toMap(), 'favourites': <String>[]});
    return user;
  }

  Future<void> _afterSignIn(AppUser user) async {
    _currentUser = user;
    if (user.isAdmin) {
      try {
        final q = await Backend.db.collection('users').where('role', isEqualTo: 'admin').get();
        _remoteAdmins = q.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList();
      } catch (_) {
        _remoteAdmins = [user];
      }
    }
    notifyListeners();
  }

  String _authError(FirebaseAuthException e) => switch (e.code) {
        'invalid-email' => 'Email theek nahi hai.',
        'user-disabled' => 'Yeh account band kar diya gaya hai.',
        'user-not-found' || 'invalid-credential' || 'INVALID_LOGIN_CREDENTIALS' =>
          'Email ya password ghalat hai.',
        'wrong-password' => 'Password ghalat hai.',
        'email-already-in-use' => 'Is email se account pehle se bana hua hai.',
        'weak-password' => 'Password kam az kam 6 characters ka ho.',
        'too-many-requests' => 'Bohat zyada koshishen. Thori dair baad try karein.',
        'network-request-failed' => 'Internet connection check karein.',
        'operation-not-allowed' => 'Firebase mein Email/Password login ON nahi hai.',
        _ => e.message ?? 'Kuch ghalat ho gaya (${e.code}).',
      };

  Future<String?> _firebaseLogin(String email, String password) async {
    final auth = Backend.auth;
    try {
      final cred = await auth.signInWithEmailAndPassword(email: email, password: password);
      await _afterSignIn(await _profileFor(cred.user!));
      return null;
    } on FirebaseAuthException catch (e) {
      // First login with a demo account on a fresh project: create it.
      final demo = _accounts[email];
      final notFound = e.code == 'user-not-found' || e.code == 'invalid-credential' ||
          e.code == 'INVALID_LOGIN_CREDENTIALS';
      if (notFound && demo != null && demo.password == password) {
        try {
          final cred = await auth.createUserWithEmailAndPassword(email: email, password: password);
          await _afterSignIn(await _profileFor(cred.user!));
          return null;
        } on FirebaseAuthException catch (e2) {
          if (e2.code == 'email-already-in-use') return 'Password ghalat hai.';
          return _authError(e2);
        }
      }
      return _authError(e);
    } catch (e) {
      debugPrint('QuickBite: login failed: $e');
      return 'Login nahi ho saka: $e';
    }
  }

  /// If Firebase remembers a signed-in user, load their profile. Used by splash.
  Future<bool> restoreSession() async {
    if (!Backend.enabled) return false;
    final u = Backend.auth.currentUser;
    if (u == null) return false;
    try {
      await _afterSignIn(await _profileFor(u));
      return true;
    } catch (e) {
      debugPrint('QuickBite: restoreSession failed: $e');
      return false;
    }
  }

  /// Sends a password reset email. Returns null on success.
  Future<String?> sendPasswordReset(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty) return 'Pehle apni email likhein.';
    if (!Backend.enabled) return null;
    try {
      await Backend.auth.sendPasswordResetEmail(email: clean);
      return null;
    } on FirebaseAuthException catch (e) {
      return _authError(e);
    }
  }

  static String _nameFromEmail(String email) {
    final name = email.split('@').first.replaceAll(RegExp(r'[._0-9]+'), ' ').trim();
    if (name.isEmpty) return 'Customer';
    return name.split(' ').where((w) => w.isNotEmpty).map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
  }

  // ---------------- Public API ----------------

  /// Returns null on success, otherwise an error message to show.
  Future<String?> login(String email, String password) async {
    if (Backend.enabled) {
      final clean = email.trim().toLowerCase();
      if (clean.isEmpty || password.isEmpty) return 'Please enter email and password.';
      return _firebaseLogin(clean, password);
    }
    await Future.delayed(const Duration(milliseconds: 500));
    final clean = email.trim().toLowerCase();
    if (clean.isEmpty || password.isEmpty) return 'Please enter email and password.';
    final account = _accounts[clean];
    if (account != null) {
      if (account.password != password) return 'Wrong password. Please try again.';
      _currentUser = account.user;
    } else {
      // Demo: any other email signs in as a new customer.
      final name = clean.split('@').first.replaceAll(RegExp(r'[._]'), ' ');
      final user = AppUser(
        id: 'cust_${clean.hashCode.abs()}',
        name: name.split(' ').map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1)).join(' '),
        email: clean,
        phone: '+92 300 0000000',
        address: 'Street 5, F-8/3, Islamabad',
      );
      _accounts[clean] = _Account(password, user);
      _currentUser = user;
    }
    notifyListeners();
    return null;
  }

  /// New sign-ups are always customers. Returns null on success.
  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    final clean = email.trim().toLowerCase();
    if (Backend.enabled) {
      try {
        final cred = await Backend.auth.createUserWithEmailAndPassword(email: clean, password: password);
        await _afterSignIn(await _profileFor(cred.user!, name: name.trim(), phone: phone.trim()));
        return null;
      } on FirebaseAuthException catch (e) {
        return _authError(e);
      } catch (e) {
        return 'Account nahi ban saka: $e';
      }
    }
    await Future.delayed(const Duration(milliseconds: 500));
    if (_accounts.containsKey(clean)) return 'An account with this email already exists.';
    final user = AppUser(
      id: 'cust_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: clean,
      phone: phone.trim(),
      address: 'Street 5, F-8/3, Islamabad',
    );
    _accounts[clean] = _Account(password, user);
    _currentUser = user;
    notifyListeners();
    return null;
  }

  void updateProfile({String? name, String? phone, String? address}) {
    final u = _currentUser;
    if (u == null) return;
    if (name != null && name.trim().isNotEmpty) u.name = name.trim();
    if (phone != null && phone.trim().isNotEmpty) u.phone = phone.trim();
    if (address != null && address.trim().isNotEmpty) u.address = address.trim();
    notifyListeners();
    if (Backend.enabled) {
      Backend.db.collection('users').doc(u.id).update({
        'name': u.name,
        'phone': u.phone,
        'address': u.address,
      });
    }
  }

  void logout() {
    _currentUser = null;
    _remoteAdmins = [];
    if (Backend.enabled) Backend.auth.signOut();
    notifyListeners();
  }
}
