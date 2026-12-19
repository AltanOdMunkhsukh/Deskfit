import 'package:flutter/foundation.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../l10n/strings.dart';

class ProfileProvider extends ChangeNotifier {
  final AuthService _auth;
  ProfileProvider(this._auth);

  UserProfile? profile;
  bool loading = false;
  String? error;

  Future<void> load(String uid) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      profile = await _auth.fetchProfile(uid);
    } catch (e) {
      error = '$e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Try loading the signed-in user's profile again (after an error).
  Future<void> retry() async {
    final u = _auth.currentUser;
    if (u != null) await load(u.uid);
  }

  Future<void> saveFit(double h, double w, double d) async {
    final p = profile;
    if (p == null) return;
    await _auth.saveFitData(p.uid, h, w, d);
    await load(p.uid);
  }

  Future<void> saveProfile({
    required String name,
    required String location,
    required double? locationLat,
    required double? locationLng,
    required double? heightCm,
    required double? wallWidthCm,
    required double? wallDepthCm,
  }) async {
    final p = profile;
    if (p == null) throw StateError(S.t('profile_not_found'));
    await _auth.saveProfile(
      p.uid,
      name: name,
      location: location,
      locationLat: locationLat,
      locationLng: locationLng,
      heightCm: heightCm,
      wallWidthCm: wallWidthCm,
      wallDepthCm: wallDepthCm,
    );
    await load(p.uid);
  }

  void clear() {
    profile = null;
    error = null;
    loading = false;
    notifyListeners();
  }
}
