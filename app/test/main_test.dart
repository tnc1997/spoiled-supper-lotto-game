import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';
import 'package:spoiled_supper_lotto_game/card_images.dart';
import 'package:spoiled_supper_lotto_game/card_images_data.dart';
import 'package:spoiled_supper_lotto_game/game_scope.dart';
import 'package:spoiled_supper_lotto_game/game_screen.dart';
import 'package:spoiled_supper_lotto_game/home_screen.dart';
import 'package:spoiled_supper_lotto_game/main.dart';
import 'package:spoiled_supper_lotto_game/setup_screen.dart';
import 'package:spoiled_supper_lotto_game/win_screen.dart';

void main() {
  group(
    'MyApp',
    () {
      /// Returns the text theme of the app on screen.
      TextTheme textThemeOf(WidgetTester tester) {
        return Theme.of(tester.element(find.byType(HomeScreen))).textTheme;
      }

      /// Plays out the game on screen until a player has won, placing each
      /// card that can be placed, and returns the finished game.
      Future<engine.Game> playOut(WidgetTester tester) async {
        final notifier =
            tester.widget<GameScope>(find.byType(GameScope)).notifier!;
        final game = notifier.game;

        while (!game.isGameOver) {
          if (game.canDrawFromDrawPile) {
            notifier.drawFromDrawPile();
          } else {
            notifier.drawFromDiscardPile();
          }

          if (game.canPlaceDrawnCard) {
            notifier.placeDrawnCard();
          } else {
            notifier.discardDrawnCard();
          }
        }
        await tester.pumpAndSettle();

        return game;
      }

      testWidgets(
        'shows the home screen',
        (tester) async {
          await tester.pumpWidget(const MyApp());

          expect(find.byType(HomeScreen), findsOneWidget);
        },
      );

      testWidgets(
        'shows the setup screen when the play button is pressed',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();

          expect(find.byType(SetupScreen), findsOneWidget);
        },
      );

      testWidgets(
        'shows the game screen when the start button is pressed',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, 'Sam');
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();

          expect(
            tester.widget<GameScreen>(find.byType(GameScreen)).playerNames,
            ['Sam', 'Player 2'],
          );
        },
      );

      testWidgets(
        'replaces the game screen with the win screen once a player has won',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          final game = await playOut(tester);

          final winScreen = tester.widget<WinScreen>(find.byType(WinScreen));
          expect(winScreen.winner, same(game.winner));
          expect(winScreen.plate, game.plateOf(game.winner!));
          expect(find.byType(GameScreen), findsNothing);

          await tester.pageBack();
          await tester.pumpAndSettle();

          expect(find.byType(SetupScreen), findsOneWidget);
        },
      );

      testWidgets(
        'returns to the setup screen to start a new game when the play again '
        'button is pressed',
        (tester) async {
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();
          await tester.enterText(find.byType(TextField).first, 'Sam');
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          final finishedGame = await playOut(tester);
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Play again'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Play again'));
          await tester.pumpAndSettle();

          expect(find.byType(SetupScreen), findsOneWidget);
          expect(find.byType(WinScreen), findsNothing);

          // Starts a new game with the same players.
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();

          expect(
            tester.widget<GameScreen>(find.byType(GameScreen)).playerNames,
            ['Sam', 'Player 2'],
          );

          final game =
              tester.widget<GameScope>(find.byType(GameScope)).notifier!.game;

          expect(game, isNot(same(finishedGame)));
          expect(game.isGameOver, isFalse);
        },
      );

      testWidgets(
        'keeps the card images chosen for the whole session',
        (tester) async {
          final images =
              (await tester.runAsync(() => CardImagesData.load([])))!;
          await tester.pumpWidget(const MyApp());
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();

          // Chooses the images as the setup screen does, without opening the
          // platform's file picker.
          CardImages.of(tester.element(find.byType(SetupScreen))).images =
              images;

          // Goes back to the home screen, and then sets up and starts a game.
          await tester.pageBack();
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Play'));
          await tester.pumpAndSettle();
          await tester
              .ensureVisible(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();
          await tester.tap(find.widgetWithText(FilledButton, 'Start'));
          await tester.pumpAndSettle();

          expect(
            CardImages.of(tester.element(find.byType(GameScreen))).images,
            same(images),
          );
        },
      );

      testWidgets(
        'sets the displayLarge text style in Caprasimo',
        (tester) async {
          await tester.pumpWidget(const MyApp());

          expect(
            textThemeOf(tester).displayLarge?.fontFamily,
            startsWith('Caprasimo'),
          );
        },
      );

      testWidgets(
        'sets the labelLarge text style in Fredoka',
        (tester) async {
          await tester.pumpWidget(const MyApp());

          expect(
            textThemeOf(tester).labelLarge?.fontFamily,
            startsWith('Fredoka'),
          );
        },
      );
    },
  );
}
