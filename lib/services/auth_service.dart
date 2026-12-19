import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Stream<User?> get authState => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(), password: password);
    final profile = UserProfile(
        uid: cred.user!.uid, name: name.trim(), email: email.trim());
    await _db.collection('users').doc(profile.uid).set(profile.toMap());
  }

  Future<void> login(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> logout() => _auth.signOut();

  Future<void> resetPassword(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  /// Loads the user's profile. An account without a profile document (for
  /// example one created in the Firebase console) gets a basic one created,
  /// so the app never waits for a profile that does not exist.
  Future<UserProfile?> fetchProfile(String uid) async {
    final ref = _db.collection('users').doc(uid);
    final doc = await ref.get();
    if (doc.exists) return UserProfile.fromDoc(doc);
    final u = _auth.currentUser;
    if (u == null || u.uid != uid) return null;
    final email = u.email ?? '';
    final shown = u.displayName?.trim() ?? '';
    final name = shown.isNotEmpty
        ? shown
        : (email.contains('@') ? email.split('@').first : 'User');
    final profile = UserProfile(uid: uid, name: name, email: email);
    await ref.set(profile.toMap());
    return profile;
  }

  Future<void> saveFitData(
      String uid, double height, double wallW, double wallD) {
    return _db.collection('users').doc(uid).update({
      'heightCm': height,
      'wallWidthCm': wallW,
      'wallDepthCm': wallD,
    });
  }

  Future<void> saveProfile(
    String uid, {
    required String name,
    required String location,
    required double? locationLat,
    required double? locationLng,
    required double? heightCm,
    required double? wallWidthCm,
    required double? wallDepthCm,
  }) {
    return _db.collection('users').doc(uid).update({
      'name': name.trim(),
      'location': location.trim(),
      'locationLat': locationLat,
      'locationLng': locationLng,
      'heightCm': heightCm,
      'wallWidthCm': wallWidthCm,
      'wallDepthCm': wallDepthCm,
    });
  }
}
