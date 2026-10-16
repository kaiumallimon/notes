import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:notes/core/widgets/ios26_app_bar.dart';

void main() {
  Widget buildTestAppBar({
    required String title,
    bool showBack = false,
    Widget? leading,
    List<IOS26AppBarAction> actions = const [],
    bool? centerTitle,
    double screenWidth = 390,
  }) {
    return MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(size: Size(screenWidth, 844)),
        child: Scaffold(
          appBar: IOS26AppBar(
            title: title,
            showBack: showBack,
            leading: leading,
            actions: actions,
            centerTitle: centerTitle,
            maxActions: 3,
          ),
          body: const SizedBox(),
        ),
      ),
    );
  }

  group('IOS26AppBar Tests', () {
    testWidgets('Renders separate circular action buttons without capsule separator',
        (tester) async {
      await tester.pumpWidget(
        buildTestAppBar(
          title: 'Test Title',
          showBack: true,
          actions: [
            IOS26AppBarAction(
              icon: LucideIcons.share2,
              tooltip: 'Share',
              onPressed: () {},
            ),
            IOS26AppBarAction(
              icon: LucideIcons.shoppingBag,
              tooltip: 'Cart',
              badgeCount: 39,
              onPressed: () {},
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Check leading back button
      expect(find.byIcon(LucideIcons.chevronLeft), findsOneWidget);

      // Check actions icons
      expect(find.byIcon(LucideIcons.share2), findsOneWidget);
      expect(find.byIcon(LucideIcons.shoppingBag), findsOneWidget);

      // Check badge count
      expect(find.text('39'), findsOneWidget);

      // Ensure each action is its own separate circular button with distinct positions
      final sharePos = tester.getCenter(find.byIcon(LucideIcons.share2));
      final cartPos = tester.getCenter(find.byIcon(LucideIcons.shoppingBag));
      expect(cartPos.dx, greaterThan(sharePos.dx + 30));
    });

    testWidgets('Long title gets truncated with ellipsis and does not overlap leading or actions',
        (tester) async {
      const longTitle = 'Very Long Notes Title That Exceeds Normal Screen Width And Must Be Truncated Gracefully';
      await tester.pumpWidget(
        buildTestAppBar(
          title: longTitle,
          showBack: true,
          actions: [
            IOS26AppBarAction(
              icon: LucideIcons.share2,
              onPressed: () {},
            ),
            IOS26AppBarAction(
              icon: LucideIcons.shoppingBag,
              badgeCount: 5,
              onPressed: () {},
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      final backButtonRect = tester.getRect(find.byIcon(LucideIcons.chevronLeft));
      final shareButtonRect = tester.getRect(find.byIcon(LucideIcons.share2));
      final textRect = tester.getRect(find.text(longTitle));

      // Title must start after the back button (with spacing)
      expect(textRect.left, greaterThan(backButtonRect.right));

      // Title must end before the action buttons (with spacing)
      expect(textRect.right, lessThan(shareButtonRect.left));

      // Text widget has TextOverflow.ellipsis and maxLines == 1
      final textWidget = tester.widget<Text>(find.text(longTitle));
      expect(textWidget.overflow, TextOverflow.ellipsis);
      expect(textWidget.maxLines, 1);
    });

    testWidgets('Caps max actions to configured count', (tester) async {
      await tester.pumpWidget(
        buildTestAppBar(
          title: 'Max Actions Test',
          actions: [
            IOS26AppBarAction(icon: LucideIcons.heart, onPressed: () {}),
            IOS26AppBarAction(icon: LucideIcons.share2, onPressed: () {}),
            IOS26AppBarAction(icon: LucideIcons.shoppingBag, onPressed: () {}),
            IOS26AppBarAction(icon: LucideIcons.bell, onPressed: () {}),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.heart), findsOneWidget);
      expect(find.byIcon(LucideIcons.share2), findsOneWidget);
      expect(find.byIcon(LucideIcons.shoppingBag), findsOneWidget);
      // 4th action should not be rendered because maxActions was set to 3
      expect(find.byIcon(LucideIcons.bell), findsNothing);
    });
  });
}
