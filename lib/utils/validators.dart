import '../l10n/strings.dart';

/// Form validators and auth error messages. Pure functions, unit-tested.
/// Messages follow the current language (S.lang).

String? validateName(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return S.t('v_name_empty');
  if (s.length < 2) return S.t('v_name_short');
  return null;
}

final _emailRe = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

String? validateEmail(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return S.t('v_email_empty');
  if (!_emailRe.hasMatch(s)) return S.t('v_email_bad');
  return null;
}

/// [forRegister] enforces the length rule; login only checks non-empty.
String? validatePassword(String? v, {bool forRegister = false}) {
  final s = v ?? '';
  if (s.isEmpty) return S.t('v_pass_empty');
  if (forRegister && s.length < 6) {
    return S.t('v_pass_short');
  }
  return null;
}

String? validatePasswordMatch(String? v, String original) {
  if ((v ?? '').isEmpty) return S.t('v_pass2_empty');
  if (v != original) return S.t('v_pass_mismatch');
  return null;
}

/// Maps a FirebaseAuthException code to a short Mongolian message.
String authErrorMessage(String code) {
  switch (code) {
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return S.t('e_credential');
    case 'invalid-email':
      return S.t('v_email_bad');
    case 'email-already-in-use':
      return S.t('e_email_in_use');
    case 'weak-password':
      return S.t('e_weak');
    case 'user-disabled':
      return S.t('e_disabled');
    case 'too-many-requests':
      return S.t('e_too_many');
    case 'network-request-failed':
      return S.t('e_network');
    case 'operation-not-allowed':
      return S.t('e_not_allowed');
    default:
      return S.t('e_unknown', {'code': code});
  }
}
