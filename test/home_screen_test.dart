import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supreme_mall/models/app_profile.dart';
import 'package:supreme_mall/screens/home/customer_home_screen.dart';
import 'package:supreme_mall/widgets/glass_bottom_nav.dart';

void main() {
  Future<void> pumpShell(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: CustomerHomeScreen()));
    await tester.pumpAndSettle();
  }

  /// Taps a tab through the floating navigation bar.
  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(of: find.byType(GlassBottomNav), matching: find.text(label)),
    );
    await tester.pumpAndSettle();
  }

  NavTab currentTab(WidgetTester tester) {
    return tester.widget<GlassBottomNav>(find.byType(GlassBottomNav)).currentTab;
  }

  testWidgets('shell opens on Home with the editorial feed', (WidgetTester tester) async {
    await pumpShell(tester);

    expect(currentTab(tester), NavTab.home);
    expect(find.text('Search shops, food, produce'), findsOneWidget);
    // The area chip invites a choice until the profile supplies one.
    expect(find.text('Choose area'), findsOneWidget);
    // Departments are presented as the services they are.
    expect(find.text('Services'), findsOneWidget);

    // The home feed is a lazy ListView, so anything below the fold of the
    // 800x600 test surface does not exist until it is scrolled into existence.
    // Scroll to the chip rather than assuming a fixed offset: the feed gains and
    // loses blocks as the design changes.
    await tester.scrollUntilVisible(
      find.text('SOON').first,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('SOON'), findsWidgets);
  });

  testWidgets('navigation switches between the four tabs', (WidgetTester tester) async {
    await pumpShell(tester);

    await tapTab(tester, 'Categories');
    expect(currentTab(tester), NavTab.categories);
    expect(find.text('Browse'), findsOneWidget);
    // No Supabase in tests, so the directory honestly reports that it has no
    // merchants rather than falling back to sample names.
    expect(find.text('No merchants listed yet'), findsOneWidget);

    await tapTab(tester, 'Orders');
    expect(currentTab(tester), NavTab.orders);
    expect(find.text('Track deliveries and reorder in two taps.'), findsOneWidget);
    // No orders table exists, so the tab says so instead of showing invented
    // deliveries — a fake "on the way" is a lie about someone's money.
    expect(find.text('No orders yet'), findsOneWidget);
    expect(find.textContaining('SM-'), findsNothing);

    await tapTab(tester, 'Profile');
    expect(currentTab(tester), NavTab.profile);
    // No profile injected (signed-out preview shell): neutral identity.
    expect(find.text('Your account'), findsOneWidget);
    expect(find.text('CUSTOMER ACCOUNT'), findsOneWidget);

    await tapTab(tester, 'Home');
    expect(currentTab(tester), NavTab.home);
  });

  testWidgets('service tiles jump to the Categories tab', (WidgetTester tester) async {
    await pumpShell(tester);

    // The Home tab scrolls and "See all" sits below the fold of the default
    // 800x600 test surface, inside a lazy list — it is not in the tree until it
    // is scrolled into existence.
    await tester.scrollUntilVisible(
      find.text('See all'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();

    expect(currentTab(tester), NavTab.categories);
  });

  testWidgets('signed-in profile personalises greeting and identity card', (
    WidgetTester tester,
  ) async {
    const AppProfile profile = AppProfile(
      id: '00000000-0000-0000-0000-000000000001',
      fullName: 'Wanjiku Kamau',
      phone: '+254712345678',
      role: 'customer',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CustomerHomeScreen(
          profile: profile,
          onSignOut: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Greeting is time-of-day, so match the name it always contains.
    expect(find.textContaining('Wanjiku'), findsWidgets);

    await tapTab(tester, 'Profile');
    expect(find.text('Wanjiku Kamau'), findsOneWidget);
    expect(find.text('+254712345678'), findsOneWidget);
    expect(find.text('WK'), findsOneWidget);
  });

  testWidgets('sign out calls the session callback', (WidgetTester tester) async {
    bool signedOut = false;
    const AppProfile profile = AppProfile(
      id: '00000000-0000-0000-0000-000000000001',
      fullName: 'Wanjiku Kamau',
      role: 'customer',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CustomerHomeScreen(
          profile: profile,
          onSignOut: () async {
            signedOut = true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tapTab(tester, 'Profile');
    final Finder signOut = find.text('Sign out');
    await tester.ensureVisible(signOut);
    await tester.pumpAndSettle();
    await tester.tap(signOut);
    await tester.pumpAndSettle();

    expect(signedOut, isTrue);
  });

  testWidgets('a search typed on Home is handed to Categories', (WidgetTester tester) async {
    await pumpShell(tester);

    await tester.enterText(find.byType(TextField).first, 'milk');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    // The query does not vanish into a dead field: the shell switches tabs and
    // the Categories tab opens already filtered.
    expect(currentTab(tester), NavTab.categories);
    expect(find.text('Browse'), findsOneWidget);
  });

  testWidgets('the cart is part of the shell, empty until something is added', (
    WidgetTester tester,
  ) async {
    await pumpShell(tester);

    // The centre tab exists because `cart_items` now exists; no Supabase in
    // tests, so it opens honestly empty rather than showing invented items.
    await tapTab(tester, 'Cart');
    expect(currentTab(tester), NavTab.cart);
    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(NavTab.values.length, 5);
  });
}
