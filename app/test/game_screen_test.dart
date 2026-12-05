import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Table;
import 'package:spoilt_supper_lotto_game/action_log.dart';
import 'package:spoilt_supper_lotto_game/card_frame.dart';
import 'package:spoilt_supper_lotto_game/discard_pile.dart';
import 'package:spoilt_supper_lotto_game/draw_pile.dart';
import 'package:spoilt_supper_lotto_game/drawn_card.dart';
import 'package:spoilt_supper_lotto_game/drawn_card_actions.dart';
import 'package:spoilt_supper_lotto_game/empty_slot.dart';
import 'package:spoilt_supper_lotto_game/game_notifier.dart';
import 'package:spoilt_supper_lotto_game/game_scope.dart';
import 'package:spoilt_supper_lotto_game/game_screen.dart';
import 'package:spoilt_supper_lotto_game/plate.dart';
import 'package:spoilt_supper_lotto_game/table.dart';

void main() {
  group(
    'GameScreen',
    () {
      /// Returns the notifier of the game on screen.
      GameNotifier notifierOf(WidgetTester tester) {
        return tester.widget<GameScope>(find.byType(GameScope)).notifier!;
      }

      /// Plays the game of [notifier] out, placing each card that can be
      /// placed, until a player has won.
      void playOut(GameNotifier notifier) {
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
      }

      testWidgets(
        'starts a game between the players named, in turn order',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(
              home: GameScreen(playerNames: ['Sam', 'Alex', 'Player 3']),
            ),
          );

          expect(
            notifierOf(tester).game.players.map((player) => player.name),
            ['Sam', 'Alex', 'Player 3'],
          );
        },
      );

      testWidgets(
        'starts the game with the first player',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          expect(notifierOf(tester).game.currentPlayerIndex, 0);
        },
      );

      testWidgets(
        'shuffles the deck with the random given',
        (tester) async {
          Future<List<String>> drawPileWith(int seed) async {
            await tester.pumpWidget(
              MaterialApp(
                home: GameScreen(
                  key: UniqueKey(),
                  playerNames: const ['Sam', 'Alex'],
                  random: Random(seed),
                ),
              ),
            );

            return [
              for (final card in notifierOf(tester).game.drawPile) card.id,
            ];
          }

          final first = await drawPileWith(1);

          expect(await drawPileWith(1), first);
          expect(await drawPileWith(2), isNot(first));
        },
      );

      testWidgets(
        'announces whose turn it is as a header in a live region',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          expect(
            tester.getSemantics(find.text("Sam's turn")),
            matchesSemantics(
              label: "Sam's turn",
              isHeader: true,
              isLiveRegion: true,
            ),
          );
        },
      );

      testWidgets(
        'announces the card played, then whose turn it is, in one live region',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );
          final notifier = notifierOf(tester);
          final card = notifier.game.drawPile.last;

          notifier
            ..drawFromDrawPile()
            ..placeDrawnCard();
          await tester.pump();

          expect(
            tester.getSemantics(find.text("Alex's turn")),
            matchesSemantics(
              label: "Sam placed ${card.name}.\nAlex's turn",
              isHeader: true,
              isLiveRegion: true,
            ),
          );
        },
      );

      testWidgets(
        'announces the winning card played, then who has won',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: GameScreen(
                playerNames: const ['Sam', 'Alex'],
                random: Random(1),
              ),
            ),
          );
          final notifier = notifierOf(tester);
          final game = notifier.game;

          playOut(notifier);
          await tester.pump();
          final winner = game.winner!.name;

          expect(
            tester.getSemantics(find.text('$winner wins!')),
            matchesSemantics(
              label: '${notifier.playedCards.last.description}.\n'
                  '$winner wins!',
              isHeader: true,
              isLiveRegion: true,
            ),
          );
        },
      );

      /// Shows a game between Sam and Alex, calling [onPlayAgain] when the
      /// play again button is pressed, and plays it out until a player has
      /// won.
      Future<GameNotifier> pumpFinishedGame(
        WidgetTester tester, {
        VoidCallback? onPlayAgain,
      }) async {
        await tester.pumpWidget(
          MaterialApp(
            home: GameScreen(
              playerNames: const ['Sam', 'Alex'],
              random: Random(1),
              onPlayAgain: onPlayAgain,
            ),
          ),
        );
        final notifier = notifierOf(tester);

        playOut(notifier);
        await tester.pump();

        return notifier;
      }

      testWidgets(
        "shows the winner's completed plate once a player has won",
        (tester) async {
          final notifier = await pumpFinishedGame(tester);
          final game = notifier.game;

          final plate = tester.widget<Plate>(find.byType(Plate));

          expect(plate.player, same(game.winner));
          expect(game.plateOf(game.winner!).isFull, isTrue);
          expect(find.bySemanticsLabel(RegExp(r', empty$')), findsNothing);
        },
      );

      testWidgets(
        'shows the play again button in place of the drawn card actions once '
        'a player has won',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          expect(find.widgetWithText(FilledButton, 'Play again'), findsNothing);

          await pumpFinishedGame(tester);

          expect(
            find.widgetWithText(FilledButton, 'Play again'),
            findsOneWidget,
          );
          expect(find.byType(DrawnCardActions), findsNothing);
        },
      );

      testWidgets(
        'calls onPlayAgain when the play again button is pressed',
        (tester) async {
          var calls = 0;
          await pumpFinishedGame(tester, onPlayAgain: () => calls++);
          final button = find.widgetWithText(FilledButton, 'Play again');
          await tester.ensureVisible(button);
          await tester.tap(button);

          expect(calls, 1);
        },
      );

      testWidgets(
        'disables the play again button without onPlayAgain',
        (tester) async {
          await pumpFinishedGame(tester);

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

      testWidgets(
        'shows the action log',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          expect(find.byType(ActionLog), findsOneWidget);
        },
      );

      testWidgets(
        'shows whose turn it is in the headlineSmall text style',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(
                textTheme: const TextTheme(
                  headlineSmall: TextStyle(fontFamily: 'Fredoka'),
                ),
              ),
              home: const GameScreen(playerNames: ['Sam', 'Alex']),
            ),
          );

          final text = tester.widget<Text>(find.text("Sam's turn"));

          expect(text.style?.fontFamily, 'Fredoka');
        },
      );

      testWidgets(
        "shows the current player's plate",
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );
          final game = notifierOf(tester).game;

          expect(
            tester.widget<Plate>(find.byType(Plate)).player,
            same(game.players[0]),
          );

          notifierOf(tester)
            ..drawFromDrawPile()
            ..placeDrawnCard();
          await tester.pump();

          expect(find.text("Alex's turn"), findsOneWidget);
          expect(
            tester.widget<Plate>(find.byType(Plate)).player,
            same(game.players[1]),
          );
        },
      );

      testWidgets(
        'shows the draw pile',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          final count = notifierOf(tester).game.drawPile.length;

          expect(find.byType(DrawPile), findsOneWidget);
          expect(find.text('$count cards'), findsOneWidget);
        },
      );

      testWidgets(
        'shows the drawn card and its actions',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          expect(find.byType(DrawnCard), findsOneWidget);
          expect(find.byType(DrawnCardActions), findsOneWidget);
        },
      );

      testWidgets(
        'shows the discard pile, empty at the start of the game',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          expect(find.byType(DiscardPile), findsOneWidget);
          expect(
            find.descendant(
              of: find.byType(DiscardPile),
              matching: find.text('0 cards'),
            ),
            findsOneWidget,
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

          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          expect(tester.takeException(), isNull);
          expect(
            tester.getRect(find.byType(Plate)).width,
            lessThanOrEqualTo(360 - 2 * 24),
          );
        },
      );

      testWidgets(
        'grows the plate and piles together to fill a large screen',
        (tester) async {
          tester.view
            ..physicalSize = const Size(1920, 1080)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          final plate = tester.getRect(find.byType(Plate));
          final pile = tester.getRect(
            find.descendant(
              of: find.byType(DrawPile),
              matching: find.byType(CardFrame),
            ),
          );
          final slot = tester.getRect(
            find
                .descendant(
                  of: find.byType(Plate),
                  matching: find.byType(EmptySlot),
                )
                .first,
          );

          expect(tester.takeException(), isNull);
          expect(slot.width, greaterThan(120));
          expect(pile.width, moreOrLessEquals(slot.width));
          final heading = tester.getRect(find.text("Sam's turn"));
          final actions = tester.getRect(find.byType(FilledButton));

          expect(plate.top, greaterThanOrEqualTo(heading.bottom));
          expect(
            tester.getRect(find.byType(DrawPile)).bottom,
            lessThanOrEqualTo(actions.top),
          );

          // The table is centred in the window, and grows until it fills
          // the width or the height of the space left for it, between the
          // action log and the drawn card's actions.
          final table = tester.getRect(find.byType(Table));
          final log = tester.getRect(find.byType(ActionLog));
          final drawnCardActions = tester.getRect(
            find.byType(DrawnCardActions),
          );
          final space = Rect.fromLTRB(
            24,
            log.bottom + 24,
            1920 - 24,
            drawnCardActions.top - 24,
          );

          expect(
            min(space.width / table.width, space.height / table.height),
            moreOrLessEquals(1),
          );
          for (final rect in [heading, log, table, drawnCardActions]) {
            expect(rect.center.dx, moreOrLessEquals(1920 / 2));
          }
        },
      );

      testWidgets(
        'keeps the cards readable in a short window, e.g. when zoomed in',
        (tester) async {
          // 1920×1080 at 200% browser zoom.
          tester.view
            ..physicalSize = const Size(960, 540)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          final pile = tester.getRect(
            find.descendant(
              of: find.byType(DrawPile),
              matching: find.byType(CardFrame),
            ),
          );
          final slot = tester.getRect(
            find
                .descendant(
                  of: find.byType(Plate),
                  matching: find.byType(EmptySlot),
                )
                .first,
          );

          // The table stops shrinking at three quarters of its natural size,
          // with cards 90 pixels wide, at which a placeholder card's name,
          // 14 pixels on a card 100 pixels wide, is 12.6 pixels.
          expect(tester.takeException(), isNull);
          expect(slot.width, moreOrLessEquals(90));
          expect(pile.width, moreOrLessEquals(slot.width));
        },
      );

      testWidgets(
        'fits the table and the actions on a phone without scrolling',
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          // The table, shrunk to fit the width, only takes the height that
          // it needs at that width, rather than the height that it would
          // need at its minimum scale, so the drawn card's actions stay on
          // screen.
          final table = tester.getRect(find.byType(Table));
          final actions = tester.getRect(find.byType(DrawnCardActions));

          expect(tester.takeException(), isNull);
          expect(table.width, moreOrLessEquals(360 - 2 * 24));
          expect(actions.bottom, lessThanOrEqualTo(740 - 24));
          expect(
            tester
                .state<ScrollableState>(find.byType(Scrollable))
                .position
                .maxScrollExtent,
            0,
          );
        },
      );

      testWidgets(
        "scrolls to what doesn't fit in a very short window",
        (tester) async {
          // 1920×1080 at 400% browser zoom.
          tester.view
            ..physicalSize = const Size(480, 270)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          expect(tester.takeException(), isNull);

          final actions = find.byType(DrawnCardActions);
          expect(tester.getRect(actions).bottom, greaterThan(270));

          await tester.ensureVisible(actions);
          await tester.pumpAndSettle();

          expect(tester.getRect(actions).bottom, lessThanOrEqualTo(270));
        },
      );

      testWidgets(
        "keeps the drawn card's actions full size on a narrow screen",
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          // Measures the actions, which keep their space while hidden.
          for (final button in [FilledButton, OutlinedButton]) {
            expect(
              tester.getSize(find.byType(button)).height,
              greaterThanOrEqualTo(kMinInteractiveDimension),
            );
          }
        },
      );

      testWidgets(
        "shrinks the piles with the plate, keeping them the plate's card size",
        (tester) async {
          tester.view
            ..physicalSize = const Size(360, 740)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          // Measures them on screen, after the plate has been shrunk.
          final pile = tester.getRect(
            find.descendant(
              of: find.byType(DrawPile),
              matching: find.byType(CardFrame),
            ),
          );
          final slot = tester.getRect(
            find
                .descendant(
                  of: find.byType(Plate),
                  matching: find.byType(EmptySlot),
                )
                .first,
          );

          final discardPile = tester.getRect(
            find.descendant(
              of: find.byType(DiscardPile),
              matching: find.byType(EmptySlot),
            ),
          );

          expect(tester.takeException(), isNull);
          expect(slot.width, lessThan(120));
          expect(pile.width, moreOrLessEquals(slot.width));
          expect(discardPile.width, moreOrLessEquals(slot.width));
        },
      );

      testWidgets(
        'gives the drawn card the keys of the plate and discard pile shown',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );

          final drawnCard = tester.widget<DrawnCard>(find.byType(DrawnCard));

          expect(
            drawnCard.plateKey,
            tester.widget<Plate>(find.byType(Plate)).key,
          );
          expect(
            drawnCard.discardPileKey,
            tester.widget<DiscardPile>(find.byType(DiscardPile)).cardKey,
          );
        },
      );

      testWidgets(
        'disposes of the game when removed',
        (tester) async {
          await tester.pumpWidget(
            const MaterialApp(home: GameScreen(playerNames: ['Sam', 'Alex'])),
          );
          final notifier = notifierOf(tester);
          await tester.pumpWidget(const SizedBox());

          expect(notifier.drawFromDrawPile, throwsStateError);
        },
      );
    },
  );
}
