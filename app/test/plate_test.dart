import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spoiled_supper_lotto_game/card.dart';
import 'package:spoiled_supper_lotto_game/card_aspect_ratio.dart';
import 'package:spoiled_supper_lotto_game/category_label.dart';
import 'package:spoiled_supper_lotto_game/plate.dart';
import 'package:spoiled_supper_lotto_game/plate_aspect_ratio.dart';

void main() {
  group(
    'Plate',
    () {
      const sausages = engine.Card(
        id: '1',
        type: engine.CardType.standard,
        category: engine.Category.main,
        name: 'Sausages',
      );
      const pondWater = engine.Card(
        id: '2',
        type: engine.CardType.spoiled,
        category: engine.Category.drink,
        name: 'Pond Water',
      );
      late engine.Player alice;
      late engine.Player bob;

      setUp(
        () {
          alice = engine.Player(name: 'Alice');
          bob = engine.Player(name: 'Bob');
        },
      );

      /// Shows [player]'s plate, with [cards] on it.
      Future<void> pumpPlate(
        WidgetTester tester,
        engine.Player player, [
        List<engine.Card> cards = const [],
      ]) {
        return tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: Plate(player: player, plate: engine.Plate(cards)),
            ),
          ),
        );
      }

      testWidgets(
        'shows each card on the plate',
        (tester) async {
          await pumpPlate(tester, alice, [sausages, pondWater]);

          expect(
            [
              for (final card in tester.widgetList<Card>(find.byType(Card)))
                card.card,
            ],
            unorderedEquals([sausages, pondWater]),
          );
        },
      );

      testWidgets(
        'casts no shadow between neighbouring cards',
        (tester) async {
          await pumpPlate(tester, alice, [sausages, pondWater]);

          expect(
            [
              for (final box in tester.widgetList<DecoratedBox>(
                find.descendant(
                  of: find.byType(Plate),
                  matching: find.byType(DecoratedBox),
                ),
              ))
                (box.decoration as BoxDecoration).boxShadow,
            ],
            everyElement(isNull),
          );
        },
      );

      testWidgets(
        'shows each empty slot with its category',
        (tester) async {
          await pumpPlate(tester, alice, [sausages, pondWater]);

          expect(find.bySemanticsLabel('Vegetable, empty'), findsOneWidget);
          expect(find.bySemanticsLabel('Carbohydrate, empty'), findsOneWidget);
          expect(find.bySemanticsLabel('Dessert, empty'), findsOneWidget);
          expect(find.bySemanticsLabel('Main, empty'), findsNothing);
          expect(find.bySemanticsLabel('Drink, empty'), findsNothing);
          expect(find.text('Vegetable'), findsOneWidget);
        },
      );

      testWidgets(
        'shows an empty plate for a player with no cards',
        (tester) async {
          await pumpPlate(tester, bob);

          expect(find.byType(Card), findsNothing);
          for (final category in [
            'Drink',
            'Dessert',
            'Vegetable',
            'Main',
            'Carbohydrate',
          ]) {
            expect(find.bySemanticsLabel('$category, empty'), findsOneWidget);
          }
        },
      );

      testWidgets(
        'lays out the slots edge to edge in one row, like the physical board',
        (tester) async {
          await pumpPlate(tester, bob);

          final slots = [
            for (final category in [
              'Dessert',
              'Vegetable',
              'Main',
              'Carbohydrate',
              'Drink',
            ])
              tester.getRect(find.bySemanticsLabel('$category, empty')),
          ];

          for (var i = 1; i < slots.length; i++) {
            expect(slots[i].top, slots[0].top);
            // Split only by a hairline divider.
            expect(slots[i].left - slots[i - 1].right, 1);
          }
        },
      );

      testWidgets(
        'runs the slots across the full width of a 3:2 board, centred from '
        'top to bottom',
        (tester) async {
          await pumpPlate(tester, bob);

          final board = tester.getRect(find.byType(Plate));
          final dessert = tester.getRect(
            find.bySemanticsLabel('Dessert, empty'),
          );
          final drink = tester.getRect(find.bySemanticsLabel('Drink, empty'));

          expect(
            board.width / board.height,
            moreOrLessEquals(plateAspectRatio),
          );
          expect(dessert.left, board.left);
          expect(drink.right, board.right);
          expect(
            dessert.top - board.top,
            moreOrLessEquals(board.bottom - dessert.bottom),
          );
          expect(dessert.top, greaterThan(board.top));
        },
      );

      testWidgets(
        'gives where each slot is on the plate',
        (tester) async {
          await pumpPlate(tester, bob);

          final plate = tester.widget<Plate>(find.byType(Plate));
          final board = tester.getRect(find.byType(Plate));

          for (final category in engine.Category.values) {
            expect(
              board.topLeft + plate.slotOffsetOf(category),
              tester
                  .getRect(find.bySemanticsLabel('${category.label}, empty'))
                  .topLeft,
            );
          }
        },
      );

      testWidgets(
        'sizes every slot to a card of the width given',
        (tester) async {
          await pumpPlate(tester, alice, [sausages, pondWater]);

          const size = Size(120, 120 / cardAspectRatio);
          expect(tester.getSize(find.bySemanticsLabel('Dessert, empty')), size);
          for (final card in find.byType(Card).evaluate()) {
            expect(card.size, size);
          }
        },
      );

      testWidgets(
        "shows each empty slot plain, in the theme's lowest container colour",
        (tester) async {
          await pumpPlate(tester, bob);

          final colorScheme = Theme.of(
            tester.element(find.byType(Plate)),
          ).colorScheme;

          for (final category in [
            'Dessert',
            'Vegetable',
            'Main',
            'Carbohydrate',
            'Drink',
          ]) {
            final box = tester.widget<ColoredBox>(
              find.descendant(
                of: find.bySemanticsLabel('$category, empty'),
                matching: find.byType(ColoredBox),
              ),
            );

            expect(box.color, colorScheme.surfaceContainerLowest);
          }
        },
      );

      testWidgets(
        "is announced as the player's plate",
        (tester) async {
          await pumpPlate(tester, alice, [sausages, pondWater]);

          expect(find.bySemanticsLabel("Alice's plate"), findsOneWidget);
        },
      );
    },
  );
}
