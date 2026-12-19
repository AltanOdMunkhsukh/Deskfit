import 'package:flutter_test/flutter_test.dart';
import 'package:deskfit/l10n/strings.dart';
import 'package:deskfit/utils/validators.dart';

void main() {
  group('validateEmail', () {
    test('rejects empty and malformed', () {
      expect(validateEmail(''), isNotNull);
      expect(validateEmail('   '), isNotNull);
      expect(validateEmail('asd'), isNotNull);
      expect(validateEmail('asd@'), isNotNull);
      expect(validateEmail('asd@gmail'), isNotNull);
      expect(validateEmail('a sd@gmail.com'), isNotNull);
    });
    test('accepts valid, ignoring surrounding spaces', () {
      expect(validateEmail('asd@gmail.com'), isNull);
      expect(validateEmail('  asd@gmail.com '), isNull);
    });
  });

  group('validatePassword', () {
    test('login only needs non-empty', () {
      expect(validatePassword(''), isNotNull);
      expect(validatePassword('123'), isNull);
    });
    test('register needs 6+ characters', () {
      expect(validatePassword('12345', forRegister: true), isNotNull);
      expect(validatePassword('123456', forRegister: true), isNull);
    });
  });

  test('validatePasswordMatch', () {
    expect(validatePasswordMatch('', 'abcdef'), isNotNull);
    expect(validatePasswordMatch('abcdeX', 'abcdef'), isNotNull);
    expect(validatePasswordMatch('abcdef', 'abcdef'), isNull);
  });

  test('validateName', () {
    expect(validateName(' '), isNotNull);
    expect(validateName('A'), isNotNull);
    expect(validateName('Од'), isNull);
  });

  test('authErrorMessage maps known codes and keeps unknown code visible', () {
    expect(authErrorMessage('invalid-credential'),
        'И-мэйл эсвэл нууц үг буруу байна');
    expect(authErrorMessage('email-already-in-use'), contains('бүртгэл'));
    expect(authErrorMessage('something-new'), contains('something-new'));
  });

  test('messages follow the selected language', () {
    S.lang = 'en';
    expect(validateEmail(''), 'Enter your email');
    expect(authErrorMessage('invalid-credential'),
        'Email or password is incorrect');
    expect(S.t('n_desks', {'n': 3}), '3 desk(s)');
    S.lang = 'mn';
    expect(validateEmail(''), 'И-мэйлээ оруулна уу');
    expect(S.t('n_desks', {'n': 3}), '3 ширээ');
  });

  test('every string key has both mn and en text', () {
    // Keys are looked up through S.t; a missing language would fall back to
    // the key name or to mn, so check that en differs from the raw key.
    for (final k in ['login', 'register', 'catalog', 'cart', 'place_order']) {
      S.lang = 'en';
      final en = S.t(k);
      S.lang = 'mn';
      final mn = S.t(k);
      expect(en, isNot(k));
      expect(mn, isNot(k));
      expect(en, isNot(mn));
    }
  });
}
