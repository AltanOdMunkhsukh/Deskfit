import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';

class ProfileProvider extends ChangeNotifier {
  final AuthService _auth;
  ProfileProvider(this._auth);

  UserProfile? profile;
  bool loading = false;

  Future<void> load(String uid) async {
    loading = true;
    notifyListeners();
    profile = await _auth.fetchProfile(uid);
    loading = false;
    notifyListeners();
  }

  Future<void> saveFit(double h, double w, double d) async {
    final p = profile;
    if (p == null) return;
    await _auth.saveFitData(p.uid, h, w, d);
    await load(p.uid);
  }

  void clear() {
    profile = null;
    notifyListeners();
  }
}
