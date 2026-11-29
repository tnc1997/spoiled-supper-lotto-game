import 'dart:math';

import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart' hide Table;

import 'action_log.dart';
import 'drawn_card_actions.dart';
import 'game_notifier.dart';
import 'game_scope.dart';
import 'heading.dart';
import 'played_card.dart';
import 'table.dart';

/// The screen for playing a new Pass & Play game between players with the
/// names given, which sets up the game and exposes it through a [GameScope]
/// to the widgets below it.
///
/// Once a player has won, it calls [onWin], e.g. to show a `WinScreen`.
class GameScreen extends StatefulWidget {
  /// The names of the players, in turn order.
  final List<String> playerNames;

  /// The source of randomness for shuffling the deck, or `null` for a
  /// different game each time.
  final Random? random;

  /// Called once, when a player wins, with the [engine.Player] who won and
  /// the card that won the game, or `null` to stay on this screen, which
  /// then shows who has won.
  final void Function(engine.Player winner, PlayedCard? winningCard)? onWin;

  /// Shows a new game between players named [playerNames], in turn order,
  /// with the deck shuffled by [random], calling [onWin] once a player has
  /// won.
  const GameScreen({
    super.key,
    required this.playerNames,
    this.random,
    this.onWin,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

/// The state of a [GameScreen], owning the game being played.
class _GameScreenState extends State<GameScreen> {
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
    )..addListener(_handleMove);
  }

  @override
  void dispose() {
    _notifier.dispose();
    super.dispose();
  }

  /// Calls [GameScreen.onWin] after the move that wins the game, which is
  /// the last move, since no move can be made once the game is over.
  void _handleMove() {
    final winner = _notifier.game.winner;

    if (winner != null) {
      widget.onWin?.call(winner, _notifier.playedCards.lastOrNull);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameScope(
      notifier: _notifier,
      child: Scaffold(
        appBar: AppBar(title: const Text('Pass & Play')),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Builder(
            builder: (context) {
              final notifier = GameScope.of(context);
              final game = notifier.game;
              final player = game.currentPlayer;
              final lastPlayedCard = notifier.playedCards.lastOrNull;

              return Column(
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
                  // Keeps the drawn card's actions full size, below the
                  // table, so that they're easy to tap.
                  const DrawnCardActions(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
