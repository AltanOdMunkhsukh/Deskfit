import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:deskfit/l10n/strings.dart';
import 'package:deskfit/utils/order_status.dart';

/// Static checks over the source files, so a missing or half-translated
/// string is caught by `flutter test` instead of showing a raw key in the app.
void main() {
  final strings = File('lib/l10n/strings.dart').readAsStringSync();
  final defined = RegExp(r"^\s*'([a-z0-9_]+)':\s*\{", multiLine: true)
      .allMatches(strings)
      .map((m) => m.group(1)!)
      .toSet();

  test('every S.t key used in lib/ is defined', () {
    final used = <String, String>{};
    final usage = RegExp(r"S\.t\('([a-z0-9_]+)'");
    for (final f in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      if (f.path.replaceAll('\\', '/').endsWith('l10n/strings.dart')) continue;
      for (final m in usage.allMatches(f.readAsStringSync())) {
        used[m.group(1)!] = f.path;
      }
    }
    final missing = used.keys.where((k) => !defined.contains(k)).toList();
    expect(missing, isEmpty, reason: 'undefined string keys: $missing');
  });

  test('every defined key has both mn and en text', () {
    // Cut the file into one chunk per key, then check each chunk.
    final starts = RegExp(r"^\s*'([a-z0-9_]+)':\s*\{", multiLine: true)
        .allMatches(strings)
        .toList();
    expect(starts.length, greaterThan(100));
    for (var i = 0; i < starts.length; i++) {
      final end = i + 1 < starts.length ? starts[i + 1].start : strings.length;
      final chunk = strings.substring(starts[i].start, end);
      final key = starts[i].group(1);
      expect(chunk.contains("'mn':"), isTrue, reason: 'no mn text for $key');
      expect(chunk.contains("'en':"), isTrue, reason: 'no en text for $key');
    }
  });

  test('order status labels follow the language', () {
    S.lang = 'mn';
    expect(statusLabel('new'), 'Шинэ');
    expect(statusLabel('shipped'), 'Хүргэлтэд гарсан');
    S.lang = 'en';
    expect(statusLabel('confirmed'), 'Confirmed');
    expect(statusLabel('whatever'), 'Unknown');
    S.lang = 'mn';
  });

  test('custom desk details are summarised without raw keys', () {
    S.lang = 'en';
    final text = orderDetailsText({
      'custom': true,
      'widthCm': 120.0,
      'depthCm': 60.0,
      'heightCm': 67.0,
      'material': 'Oak',
      'coloured': true,
    });
    expect(text, 'Width: 120 cm · Depth: 60 cm · Height: 67 cm · Material: Oak · coloured');
    expect(text.contains('custom'), isFalse);
    expect(orderDetailsText(null), '');
    expect(orderDetailsText(const {}), '');
    S.lang = 'mn';
  });
}
