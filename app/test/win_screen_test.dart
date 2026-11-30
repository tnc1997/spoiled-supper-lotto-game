import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';
import 'package:spoiled_supper_lotto_game/win_screen.dart';

void main() {
  group(
    'WinScreen',
    () {
      const displayMedium = TextStyle(fontFamily: 'Caprasimo');
      const bodyLarge = TextStyle(fontFamily: 'Fredoka');

      /// Shows a [WinScreen] for a winner named Sam, with a text theme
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
              winner: engine.Player(name: 'Sam'),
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
        'calls onPlayAgain when the play again button is pressed',
        (tester) async {
          var calls = 0;
          await pumpWinScreen(tester, onPlayAgain: () => calls++);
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
