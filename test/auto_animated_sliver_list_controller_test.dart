import 'package:chatview_utils/src/controller/auto_animated_sliver_list_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AutoAnimateSliverListController<String> controller;

  setUp(() {
    controller = AutoAnimateSliverListController<String>(
      items: ['bob', 'eve', 'sam'],
      itemKeyExtractor: (item) => item,
    )..initialize(tickerProvider: const TestVSync());
  });

  tearDown(() => controller.dispose());

  // What the ChatList widget does when the chat list changes.
  void update(List<String> items) => controller
    ..updateItems(items)
    ..updateItemsWithAnimation(
      tickerProvider: const TestVSync(),
      updatedItems: items,
    );

  for (final isPinned in [false, true]) {
    testWidgets(
      'an item added back while it is being removed stays in the list '
      '(${isPinned ? 'below pinned items' : 'at the top'})',
      (tester) async {
        controller
          ..removeItem('bob')
          ..addItem('bob', isPinned: (item) => isPinned && item == 'eve');
        final expected = isPinned
            ? ['eve', 'bob', 'sam']
            : ['bob', 'eve', 'sam'];
        // Two items with the same key would share a GlobalKey.
        expect(controller.currentItems, expected);

        await tester.pumpAndSettle();
        expect(controller.currentItems, expected);
      },
    );
  }

  testWidgets('other items are still removed when one is added back', (
    tester,
  ) async {
    controller
      ..removeItem('bob')
      ..removeItem('eve')
      ..addItem('bob', isPinned: (_) => false);

    await tester.pumpAndSettle();
    expect(controller.currentItems, ['bob', 'sam']);
  });

  testWidgets('an item is still removed when another is added at the top', (
    tester,
  ) async {
    controller
      ..removeItem('eve')
      ..addItem('zoe', isPinned: (_) => false);

    await tester.pumpAndSettle();
    expect(controller.currentItems, ['zoe', 'bob', 'sam']);
  });

  testWidgets('updates are applied after an item is added back', (
    tester,
  ) async {
    controller
      ..removeItem('bob')
      ..addItem('bob', isPinned: (_) => false);
    await tester.pumpAndSettle();

    update(['bob', 'eve', 'sam', 'zoe']);
    expect(controller.currentItems, ['bob', 'eve', 'sam', 'zoe']);
  });

  testWidgets('an update during removals is applied when the last one ends', (
    tester,
  ) async {
    controller.removeItem('bob');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    controller.removeItem('eve');

    // Adds zoe, and brings bob back without addItem().
    update(['bob', 'sam', 'zoe']);
    expect(controller.currentItems, ['bob', 'eve', 'sam']);

    await tester.pumpAndSettle();
    expect(controller.currentItems, ['bob', 'sam', 'zoe']);
  });

  testWidgets('updates are applied after a removal is finished early', (
    tester,
  ) async {
    controller
      ..removeItem('bob')
      ..removeItem('bob', shouldAnimate: false);

    update(['eve', 'sam', 'zoe']);
    expect(controller.currentItems, ['eve', 'sam', 'zoe']);
  });
}
