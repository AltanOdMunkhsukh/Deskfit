import 'package:flutter/foundation.dart';
import '../l10n/strings.dart';

/// Holds the current language ('mn' or 'en'). Screens call
/// context.watch<LocaleProvider>() in build() so they rebuild on change.
class LocaleProvider extends ChangeNotifier {
  String get lang => S.lang;

  void setLang(String lang) {
    if (lang == S.lang) return;
    S.lang = lang;
    notifyListeners();
  }

  void toggle() => setLang(S.lang == 'mn' ? 'en' : 'mn');
}
