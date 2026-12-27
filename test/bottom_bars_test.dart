import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/widgets/bottom_bars/app_tabs.dart';
import 'package:hikaye_ingilizce/widgets/bottom_bars/floating_bottom_bar.dart';

void main() {
  testWidgets('floating bar reports the tapped tab', (tester) async {
    int? tapped;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: const SizedBox.expand(),
        bottomNavigationBar: FloatingBottomBar(
          currentIndex: 0,
          onSelect: (i) => tapped = i,
        ),
      ),
    ));
    expect(find.text('Ana Sayfa'), findsOneWidget,
        reason: 'the selected tab shows its label');
    await tester.tap(find.byIcon(appTabs[2].icon));
    expect(tapped, 2);
    expect(tester.takeException(), isNull);
  });
}
