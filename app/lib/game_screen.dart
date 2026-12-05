import 'dart:math';

import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Table;

import 'action_log.dart';
import 'drawn_card_actions.dart';
import 'game_notifier.dart';
import 'game_scope.dart';
import 'heading.dart';
import 'table.dart';

/// The screen for playing a new Pass & Play game between players with the
/// names given, which sets up the game and exposes it through a [GameScope]
/// to the widgets below it.
///
/// Once a player has won, it shows who has won with their completed plate,
/// as the table was left, and offers to play again.
class GameScreen extends StatefulWidget {
  /// The names of the players, in turn order.
  final List<String> playerNames;

  /// The source of randomness for shuffling the deck, or `null` for a
  /// different game each time.
  final Random? random;

  /// Called when the play again button, shown once a player has won, is
  /// pressed, or `null` to disable it.
  final VoidCallback? onPlayAgain;

  /// Shows a new game between players named [playerNames], in turn order,
  /// with the deck shuffled by [random], calling [onPlayAgain] when the
  /// play again button is pressed once a player has won.
  const GameScreen({
    super.key,
    required this.playerNames,
    this.random,
    this.onPlayAgain,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

/// The state of a [GameScreen], owning the game being played.
class _GameScreenState extends State<GameScreen> {
  /// The smallest height of the body, below which it scrolls rather than
  /// shrinking the table further: the height at which, in a wide window,
  /// the table's cards are 90 logical pixels wide, and a placeholder
  /// card's name, 14 logical pixels on a card 100 wide, 12.6.
  static const _minimumBodyHeight = 745.0;

  /// The padding around the body.
  static const _padding = EdgeInsets.all(24);

  late final GameNotifier _notifier;

  /// The key of the plate, so that the drawn card can find its slot on it.
  final _plateKey = GlobalKey();

  /// The key of the discard pile's top card, so that the drawn card can
  /// find where to go when it's discarded.
  final _discardPileKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    _notifier = GameNotifier(
      engine.GameController.start(
        [for (final name in widget.playerNames) engine.Player(name: name)],
        random: widget.random,
      ),
    );
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameScope(
      notifier: _notifier,
      child: Scaffold(
        appBar: AppBar(title: const Text('Pass & Play')),
        body: LayoutBuilder(
          builder: (context, constraints) {
            final notifier = GameScope.of(context);
            final game = notifier.game;
            final player = game.currentPlayer;
            final lastPlayedCard = notifier.playedCards.lastOrNull;

            // Scrolls the body when it's shorter than its minimum height,
            // e.g. when the browser is zoomed in, rather than shrinking the
            // table until it's unreadable or overflowing.
            return SingleChildScrollView(
              padding: _padding,
              // Takes the full width of the body, whose width is loose, so
              // that the column's children are centred in the window, rather
              // than the column shrinking to its widest child at the window's
              // left.
              child: SizedBox(
                width: double.infinity,
                height: max(constraints.maxHeight, _minimumBodyHeight) -
                    _padding.vertical,
                child: Column(
                  spacing: 24,
                  children: [
                    // Announces each card played, then whose turn it is, or
                    // who has won, to a screen reader, in one live region,
                    // since a screen reader may only hear the last of two live
                    // regions that change at once. The card played is part of
                    // the heading, for the same reason.
                    Semantics(
                      liveRegion: true,
                      label: lastPlayedCard == null
                          ? null
                          : '${lastPlayedCard.description}.',
                      child: Heading(
                        game.isGameOver
                            ? '${player.name} wins!'
                            : "${player.name}'s turn",
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    const ActionLog(),
                    // Scales the plate and piles together to fill the space
                    // left, growing them on large screens and shrinking them,
                    // rather than overflowing, on small ones, so that the
                    // piles' cards stay the size of the plate's.
                    Expanded(
                      child: FittedBox(
                        child: Table(
                          player: player,
                          plateKey: _plateKey,
                          discardPileKey: _discardPileKey,
                        ),
                      ),
                    ),
                    // Keeps the drawn card's actions, or once a player has
                    // won the play again button, full size, below the table,
                    // so that they're easy to tap.
                    if (game.isGameOver)
                      FilledButton(
                        onPressed: widget.onPlayAgain,
                        child: const Text('Play again'),
                      )
                    else
                      const DrawnCardActions(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
