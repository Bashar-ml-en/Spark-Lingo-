import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spark_lingo/design/banded_page.dart';
import 'package:spark_lingo/design/seed_packet.dart';

void main() {
  // Seen on the owner's phone in trial-2: the cards slid under the clock.
  testWidgets('scrolled content never shows under the phone\'s status bar', (tester) async {
    const statusBar = 40.0;
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 600)
      ..padding = const FakeViewPadding(top: statusBar)
      ..viewPadding = const FakeViewPadding(top: statusBar);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: seedPacketTheme(dark: true),
        home: Scaffold(
          body: BandedPage(
            title: 'Today',
            children: [for (var i = 0; i < 30; i++) SizedBox(height: 60, child: Text('Card $i'))],
          ),
        ),
      ),
    );
    // The band still starts at the top edge, with its title just below the clock.
    expect(tester.getTopLeft(find.text('Today')).dy, statusBar + 16);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.text('Today').hitTestable(), findsNothing);
    // The scrolled area ends where the status bar begins, and pine stays behind the clock.
    expect(tester.getRect(find.byType(CustomScrollView)).top, statusBar);
    final behindClock = find.byWidgetPredicate((w) => w is ColoredBox && w.color == SeedPacket.dark.pine);
    expect(tester.getRect(behindClock.first), const Rect.fromLTWH(0, 0, 400, statusBar));
  });
}
