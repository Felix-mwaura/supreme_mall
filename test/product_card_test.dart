import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supreme_mall/models/catalogue.dart';
import 'package:supreme_mall/theme/app_colors.dart';
import 'package:supreme_mall/widgets/product_card.dart';

/// The product card is the most repeated surface in the app, so it gets its own
/// suite: every variant must render the same facts, and must never invent any.
void main() {
  CatalogueProduct product({
    String name = 'Maize Flour 2kg',
    double price = 185,
    double? compareAtPrice,
    int stockQuantity = 12,
    String businessName = 'Nyeri Fresh Mart',
    String categoryName = 'Groceries',
    String? unit,
  }) {
    return CatalogueProduct(
      id: 'p1',
      name: name,
      price: price,
      compareAtPrice: compareAtPrice,
      stockQuantity: stockQuantity,
      unit: unit,
      categoryId: 'c1',
      categoryName: categoryName,
      departmentId: 'shopping',
      businessId: 'b1',
      businessName: businessName,
      businessArea: 'Nyeri Town',
    );
  }

  Future<void> pumpCard(
    WidgetTester tester,
    CatalogueProduct item, {
    ProductCardVariant variant = ProductCardVariant.standard,
    bool showMerchant = true,
    VoidCallback? onTap,
    double width = 320,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AppColors.midnight,
          body: Center(
            child: SizedBox(
              width: width,
              child: ProductCard(
                product: item,
                accent: AppColors.sky,
                variant: variant,
                showMerchant: showMerchant,
                onTap: onTap ?? () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('ProductCard facts', () {
    for (final ProductCardVariant variant in ProductCardVariant.values) {
      testWidgets('${variant.name} shows the name and the real price', (
        WidgetTester tester,
      ) async {
        await pumpCard(
          tester,
          product(),
          variant: variant,
          width: variant == ProductCardVariant.horizontal ? 360 : 300,
        );

        expect(find.textContaining('Maize Flour'), findsWidgets);
        expect(find.textContaining('KSh 185'), findsWidgets);
      });
    }

    testWidgets('discount badge appears only when a real previous price exists', (
      WidgetTester tester,
    ) async {
      await pumpCard(tester, product());
      expect(find.textContaining('%'), findsNothing);

      await pumpCard(tester, product(price: 150, compareAtPrice: 200));
      expect(find.text('-25%'), findsOneWidget);
      expect(find.text('KSh 200'), findsWidgets);
    });

    testWidgets('out of stock is stated in words, not only in colour', (
      WidgetTester tester,
    ) async {
      await pumpCard(tester, product(stockQuantity: 0));
      expect(find.text('OUT OF STOCK'), findsOneWidget);
      expect(find.textContaining('KSh 185'), findsWidgets);
    });

    testWidgets('merchant name is part of the standard card', (
      WidgetTester tester,
    ) async {
      await pumpCard(tester, product());
      expect(find.textContaining('Nyeri Fresh Mart'), findsOneWidget);

      await pumpCard(tester, product(), showMerchant: false);
      expect(find.textContaining('Nyeri Fresh Mart'), findsNothing);
    });

    testWidgets('tapping the card runs the callback', (WidgetTester tester) async {
      int taps = 0;
      await pumpCard(tester, product(), onTap: () => taps += 1);

      await tester.tap(find.byType(ProductCard));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('the accessibility label carries the name and price', (
      WidgetTester tester,
    ) async {
      final SemanticsHandle handle = tester.ensureSemantics();
      await pumpCard(tester, product());

      expect(
        find.bySemanticsLabel(RegExp(r'Maize Flour 2kg, KSh 185')),
        findsWidgets,
      );
      handle.dispose();
    });
  });

  group('ProductCard honesty', () {
    testWidgets('there is no wishlist, rating or cart control to fake', (
      WidgetTester tester,
    ) async {
      for (final ProductCardVariant variant in ProductCardVariant.values) {
        await pumpCard(
          tester,
          product(),
          variant: variant,
          width: variant == ProductCardVariant.horizontal ? 360 : 300,
        );

        // No reviews table, no wishlist, no cart: none of these may appear.
        expect(find.byIcon(Icons.favorite_border), findsNothing);
        expect(find.byIcon(Icons.favorite), findsNothing);
        expect(find.byIcon(Icons.star), findsNothing);
        expect(find.byIcon(Icons.star_half), findsNothing);
        expect(find.byIcon(Icons.add_shopping_cart), findsNothing);
        expect(find.textContaining('Add to cart'), findsNothing);
        expect(find.textContaining('reviews'), findsNothing);
        expect(find.textContaining('Popular'), findsNothing);
      }
    });

    testWidgets('the featured variant links through instead of adding to a cart', (
      WidgetTester tester,
    ) async {
      await pumpCard(tester, product(), variant: ProductCardVariant.featured);

      expect(find.text('View'), findsOneWidget);
      expect(find.textContaining('Add to cart'), findsNothing);
    });
  });

  testWidgets('ProductCardSkeleton renders without data', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: AppColors.midnight,
          body: const SizedBox(
            width: 300,
            child: ProductCardSkeleton(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ProductCardSkeleton), findsOneWidget);
  });
}
