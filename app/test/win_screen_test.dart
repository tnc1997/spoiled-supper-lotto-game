import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Card;
import 'package:spoiled_supper_lotto_game/card.dart';
import 'package:spoiled_supper_lotto_game/plate.dart';
import 'package:spoiled_supper_lotto_game/win_screen.dart';

void main() {
  group(
    'WinScreen',
    () {
      const displayMedium = TextStyle(fontFamily: 'Caprasimo');
      const bodyLarge = TextStyle(fontFamily: 'Fredoka');
      const meal = [
        engine.Card(
          id: '1',
          type: engine.CardType.standard,
          category: engine.Category.main,
          name: 'Sausages',
        ),
        engine.Card(
          id: '2',
          type: engine.CardType.standard,
          category: engine.Category.vegetable,
          name: 'Peas',
        ),
        engine.Card(
          id: '3',
          type: engine.CardType.standard,
          category: engine.Category.carbohydrate,
          name: 'Chips',
        ),
        engine.Card(
          id: '4',
          type: engine.CardType.standard,
          category: engine.Category.drink,
          name: 'Milk',
        ),
        engine.Card(
          id: '5',
          type: engine.CardType.standard,
          category: engine.Category.dessert,
          name: 'Jelly',
        ),
      ];

      late engine.Player sam;

      setUp(() => sam = engine.Player(name: 'Sam'));

      /// Shows a [WinScreen] for Sam, with [meal] on their plate, with a text
      /// theme
      /// whose `displayMedium` style is [displayMedium] and whose
      /// `bodyLarge` style is [bodyLarge], calling [onPlayAgain] when the
      /// play again button is pressed.
      Future<void> pumpWinScreen(
        WidgetTester tester, {
        VoidCallback? onPlayAgain,
      }) {
        return tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              textTheme: const TextTheme(
                displayMedium: displayMedium,
                bodyLarge: bodyLarge,
              ),
            ),
            home: WinScreen(
              winner: sam,
              plate: engine.Plate(meal),
              onPlayAgain: onPlayAgain,
            ),
          ),
        );
      }

      testWidgets(
        'announces the winner as a header in a live region',
        (tester) async {
          await pumpWinScreen(tester);

          expect(
            tester.getSemantics(find.text('Sam wins!')),
            matchesSemantics(
              label: 'Sam wins!',
              isHeader: true,
              isLiveRegion: true,
            ),
          );
        },
      );

      testWidgets(
        'shows the winner in the displayMedium text style',
        (tester) async {
          await pumpWinScreen(tester);

          final text = tester.widget<Text>(find.text('Sam wins!'));

          expect(text.style?.fontFamily, displayMedium.fontFamily);
        },
      );

      testWidgets(
        'shows the supporting text in the bodyLarge text style',
        (tester) async {
          await pumpWinScreen(tester);

          final text = tester.widget<Text>(
            find.text('Sam served up a complete meal.'),
          );

          expect(text.style?.fontFamily, bodyLarge.fontFamily);
        },
      );

      testWidgets(
        "shows the winner's completed plate below the supporting text",
        (tester) async {
          await pumpWinScreen(tester);

          final plate = tester.widget<Plate>(find.byType(Plate));

          expect(plate.player, same(sam));
          expect(
            [
              for (final card in tester.widgetList<Card>(find.byType(Card)))
                card.card,
            ],
            unorderedEquals(meal),
          );
          expect(
            tester.getRect(find.byType(Plate)).top,
            greaterThan(
              tester
                  .getRect(find.text('Sam served up a complete meal.'))
                  .bottom,
            ),
          );
        },
      );

      testWidgets(
        'fits the plate on a narrow screen',
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await pumpWinScreen(tester);

          expect(tester.takeException(), isNull);
          expect(
            tester.getRect(find.byType(Plate)).width,
            lessThanOrEqualTo(360 - 2 * 24),
          );
        },
      );

      testWidgets(
        'calls onPlayAgain when the play again button is pressed',
        (tester) async {
          var calls = 0;
          await pumpWinScreen(tester, onPlayAgain: () => calls++);
          await tester.ensureVisible(
            find.widgetWithText(FilledButton, 'Play again'),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Play again'));

          expect(calls, 1);
        },
      );

      testWidgets(
        'disables the play again button without onPlayAgain',
        (tester) async {
          await pumpWinScreen(tester);

          expect(
            tester
                .widget<FilledButton>(
                  find.widgetWithText(FilledButton, 'Play again'),
                )
                .onPressed,
            isNull,
          );
        },
      );
    },
  );
}
