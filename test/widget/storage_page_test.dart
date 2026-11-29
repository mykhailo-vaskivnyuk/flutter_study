import 'package:flutter/material.dart';
import 'package:flutter_app_first/my/router.dart';
import 'package:flutter_app_first/my/providers/storage_page_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/shared_preferences.dart';

Future<void> _pumpPastStorageDelay(
  WidgetTester tester, [
  Duration delay = const Duration(seconds: 2),
]) async {
  await tester.pump();
  await tester.pump(delay);
}

Future<void> _pumpStoragePage(WidgetTester tester) async {
  final router = routerConfig..go('/storage');
  await tester.pumpWidget(
    StoragePageProviders(
      prefs: MockSharedPreferencesAsync(),
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  // StorageCubit + CartCubit initialize (each LocalStorage getData ~1s).
  await _pumpPastStorageDelay(tester);
}

Future<void> _addItem(WidgetTester tester, String name) async {
  await tester.tap(find.byType(FloatingActionButton));
  await tester.pumpAndSettle();

  await tester.enterText(find.byType(TextFormField), name);
  await tester.tap(find.text('Save'));
  // createItem -> LocalStorage.saveData (~1s); may show loading spinner.
  await _pumpPastStorageDelay(tester);
  await tester.pumpAndSettle();
}

const _icons = {
  'storage': Icons.inventory_2_outlined,
  'cart': Icons.shopping_cart_outlined,
  'add_to_cart': Icons.add_shopping_cart,
  'delete': Icons.delete_outline,
};

IconData _icon(String icon) => _icons[icon]!;

Badge _badgeOf(WidgetTester tester, String icon) {
  final badge = find.ancestor(
    of: find.byIcon(_icon(icon)),
    matching: find.byType(Badge),
  );
  return tester.widget<Badge>(badge);
}

String? _badgeCount(Badge badge) => (badge.label! as Text).data;

void main() {
  group('StoragePage', () {
    testWidgets('shows an empty message when there are no items', (
      WidgetTester tester,
    ) async {
      await _pumpStoragePage(tester);

      expect(find.text('Storage Page'), findsOneWidget);
      expect(find.text('Storage is empty'), findsOneWidget);
      expect(find.byType(ListTile), findsNothing);
    });

    testWidgets('adds an item through the create item form', (
      WidgetTester tester,
    ) async {
      await _pumpStoragePage(tester);

      var storageBadge = _badgeOf(tester, 'storage');
      expect(storageBadge.isLabelVisible, isFalse);
      expect(_badgeCount(storageBadge), '0');

      await _addItem(tester, 'Item name');

      expect(find.text('Storage Page'), findsOneWidget);
      expect(find.text('Storage is empty'), findsNothing);
      expect(find.text('Item name'), findsOneWidget);
      expect(find.text('item added to storage'), findsOneWidget);

      storageBadge = _badgeOf(tester, 'storage');
      expect(storageBadge.isLabelVisible, isTrue);
      expect(_badgeCount(storageBadge), '1');
    });

    testWidgets('does not save an empty name', (WidgetTester tester) async {
      await _pumpStoragePage(tester);

      await _addItem(tester, '');

      expect(find.text('Create Item'), findsOneWidget);
      expect(find.text('Please enter a name'), findsOneWidget);
    });

    testWidgets('highlights an item that is added to the cart', (
      WidgetTester tester,
    ) async {
      await _pumpStoragePage(tester);
      await _addItem(tester, 'Item name');

      var listTile = tester.widget<ListTile>(find.byType(ListTile));
      var cartBadge = _badgeOf(tester, 'cart');

      expect(listTile.selected, isFalse);
      expect(cartBadge.isLabelVisible, isFalse);
      expect(_badgeCount(cartBadge), '0');

      await tester.tap(find.byIcon(_icon('add_to_cart')));
      // addItemId -> LocalStorage.saveData (~1s); CartLoading shows a spinner.
      await _pumpPastStorageDelay(tester);
      await tester.pumpAndSettle();

      listTile = tester.widget<ListTile>(find.byType(ListTile));
      cartBadge = _badgeOf(tester, 'cart');

      expect(listTile.selected, isTrue);
      expect(cartBadge.isLabelVisible, isTrue);
      expect(_badgeCount(cartBadge), '1');
    });

    testWidgets('deletes an item', (WidgetTester tester) async {
      await _pumpStoragePage(tester);
      await _addItem(tester, 'Item name');

      await tester.tap(find.byIcon(_icon('delete')));
      // removeItem -> LocalStorage.saveData (~1s).
      await _pumpPastStorageDelay(tester);
      await tester.pumpAndSettle();

      expect(find.text('Item name'), findsNothing);
      expect(find.text('Storage is empty'), findsOneWidget);
    });

    testWidgets('deletes an item by dismissing the tile', (
      WidgetTester tester,
    ) async {
      await _pumpStoragePage(tester);
      await _addItem(tester, 'Item name');

      final tile = find.ancestor(
        of: find.text('Item name'),
        matching: find.byType(Dismissible),
      );
      expect(tile, findsOneWidget);

      await tester.drag(tile, const Offset(-500, 0));
      await _pumpPastStorageDelay(tester);
      await tester.pumpAndSettle();

      expect(find.text('Item name'), findsNothing);
      expect(find.text('Storage is empty'), findsOneWidget);
      expect(find.text('item removed from storage'), findsOneWidget);
      expect(tile, findsNothing);
    });
  });
}
