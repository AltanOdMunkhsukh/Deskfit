import 'package:deskfit/theme.dart';
import 'package:deskfit/widgets/admin_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Mirrors the header row of the admin products page with the real app theme,
// whose filled buttons default to full width.
void main() {
  testWidgets('admin products search row lays out on a phone', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: Scaffold(body: ListView(padding: const EdgeInsets.all(16), children: [
      Row(children: [
        Expanded(child: AdminSearchField(hint: 'Search', onChanged: (_) {})),
        const SizedBox(width: 12),
        FilledButton.icon(style: FilledButton.styleFrom(minimumSize: const Size(0, 54)), onPressed: () {}, icon: const Icon(Icons.add), label: const Text('Add')),
      ]),
    ]))));
    expect(tester.takeException(), isNull);
  });
}
