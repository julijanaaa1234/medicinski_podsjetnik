import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();
  static final instance = AuthService._();

  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    await cred.user!.updateDisplayName(displayName.trim());
    await _ensureUserDoc(cred.user!, displayName: displayName.trim());

    return cred;
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // osiguraj user doc (ako nije kreiran prije)
    await _ensureUserDoc(cred.user!, displayName: cred.user?.displayName);

    return cred;
  }

  Future<void> signOut() => _auth.signOut();

  /// Firestore: users/{uid}
  Future<void> _ensureUserDoc(User user, {String? displayName}) async {
    final ref = _db.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (snap.exists) return;

    await ref.set({
      'uid': user.uid,
      'email': user.email,
      'displayName': (displayName ?? '').trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Update profila (npr. ime)
  Future<void> updateProfile({required String displayName}) async {
    final u = _auth.currentUser;
    if (u == null) return;

    await u.updateDisplayName(displayName.trim());
    await _db.collection('users').doc(u.uid).set({
      'displayName': displayName.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<Map<String, dynamic>?> profileStream() {
    final u = _auth.currentUser;
    if (u == null) return const Stream.empty();
    return _db.collection('users').doc(u.uid).snapshots().map((s) => s.data());
  }
}
