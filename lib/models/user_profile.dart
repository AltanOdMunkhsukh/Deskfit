import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String role; // 'customer' | 'admin'
  final String location; // saved delivery location / address
  final double? locationLat; // map pin
  final double? locationLng;
  final double? heightCm;
  final double? wallWidthCm;
  final double? wallDepthCm;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.role = 'customer',
    this.location = '',
    this.locationLat,
    this.locationLng,
    this.heightCm,
    this.wallWidthCm,
    this.wallDepthCm,
  });

  bool get isAdmin => role == 'admin';
  bool get hasPin => locationLat != null && locationLng != null;
  bool get hasFitData =>
      heightCm != null && wallWidthCm != null && wallDepthCm != null;

  factory UserProfile.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return UserProfile(
      uid: doc.id,
      name: d['name'] ?? '',
      email: d['email'] ?? '',
      role: d['role'] ?? 'customer',
      location: d['location'] ?? '',
      locationLat: (d['locationLat'] as num?)?.toDouble(),
      locationLng: (d['locationLng'] as num?)?.toDouble(),
      heightCm: (d['heightCm'] as num?)?.toDouble(),
      wallWidthCm: (d['wallWidthCm'] as num?)?.toDouble(),
      wallDepthCm: (d['wallDepthCm'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'role': role,
        'location': location,
        'locationLat': locationLat,
        'locationLng': locationLng,
        'heightCm': heightCm,
        'wallWidthCm': wallWidthCm,
        'wallDepthCm': wallDepthCm,
      };
}
