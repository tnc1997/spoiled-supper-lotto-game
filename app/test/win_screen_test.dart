import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';
import 'package:spoiled_supper_lotto_game/game_notifier.dart';
import 'package:spoiled_supper_lotto_game/played_card.dart';
import 'package:spoiled_supper_lotto_game/win_screen.dart';

void main() {
  group(
    'WinScreen',
    () {
      const displayMedium = TextStyle(fontFamily: 'Caprasimo');
      const bodyLarge = TextStyle(fontFamily: 'Fredoka');

      /// Shows a [WinScreen] for a winner named Sam, who played
      /// [winningCard], with a text theme whose `displayMedium` style is
      /// [displayMedium] and whose `bodyLarge` style is [bodyLarge].
      Future<void> pumpWinScreen(
        WidgetTester tester, {
        PlayedCard? winningCard,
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
              winningCard: winningCard,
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
        'announces the winning card before the winner',
        (tester) async {
          final sam = engine.Player(name: 'Sam');
          const jelly = engine.Card(
            id: '1',
            type: engine.CardType.standard,
            category: engine.Category.dessert,
            name: 'Jelly',
          );

          await pumpWinScreen(
            tester,
            winningCard: PlayedCard(
              player: sam,
              card: jelly,
              play: DrawnCardPlay.place,
            ),
          );

          expect(
            tester.getSemantics(find.text('Sam wins!')),
            matchesSemantics(
              label: 'Sam placed Jelly.\nSam wins!',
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
    },
  );
}
