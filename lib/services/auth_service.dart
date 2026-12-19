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

  Future<UserProfile?> fetchProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists ? UserProfile.fromDoc(doc) : null;
  }

  Future<void> saveFitData(
      String uid, double height, double wallW, double wallD) {
    return _db.collection('users').doc(uid).update({
      'heightCm': height,
      'wallWidthCm': wallW,
      'wallDepthCm': wallD,
    });
  }
}
