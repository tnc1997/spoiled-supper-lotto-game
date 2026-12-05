import 'dart:math';

import 'package:flutter/rendering.dart';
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
  /// The smallest scale that the table shrinks to in a short window, e.g.
  /// when the browser is zoomed in, rather than shrinking until it's
  /// unreadable: three quarters of its natural size, at which its cards,
  /// 120 logical pixels wide at their natural size, are 90 wide, and a
  /// placeholder card's name, 14 logical pixels on a card 100 wide, is 12.6.
  static const _minimumTableScale = 0.75;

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
        // Scrolls the body when the window is too short for the table at its
        // minimum scale, rather than shrinking the table until it's
        // unreadable or overflowing.
        body: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              // Fills the height of the body, less the padding, so that the
              // table can grow to fill the space left when there's room.
              // Takes the full width of the body too, so that the column's
              // children are centred in the window, rather than the column
              // shrinking to its widest child at the window's left.
              constraints: BoxConstraints(
                minWidth: max(0, constraints.maxWidth - 2 * 24),
                minHeight: max(0, constraints.maxHeight - 2 * 24),
              ),
              // Keeps the column at least as tall as its children need, so
              // that the table doesn't shrink below its minimum scale.
              child: IntrinsicHeight(
                child: Builder(
                  builder: (context) {
                    final notifier = GameScope.of(context);
                    final game = notifier.game;
                    final player = game.currentPlayer;
                    final lastPlayedCard = notifier.playedCards.lastOrNull;

                    return Column(
                      spacing: 24,
                      children: [
                        // Announces each card played, then whose turn it is,
                        // or who has won, to a screen reader, in one live
                        // region, since a screen reader may only hear the
                        // last of two live regions that change at once. The
                        // card played is part of the heading, for the same
                        // reason.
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
                        // Scales the plate and piles together to fill the
                        // space left, growing them on large screens and
                        // shrinking them, rather than overflowing, on small
                        // ones, so that the piles' cards stay the size of the
                        // plate's. They shrink to fit the width, but no
                        // shorter than their minimum scale; below that, the
                        // body scrolls.
                        Expanded(
                          child: _MinimumScale(
                            scale: _minimumTableScale,
                            child: FittedBox(
                              child: Table(
                                player: player,
                                plateKey: _plateKey,
                                discardPileKey: _discardPileKey,
                              ),
                            ),
                          ),
                        ),
                        // Keeps the drawn card's actions, or once a player
                        // has won the play again button, full size, below the
                        // table, so that they're easy to tap.
                        if (game.isGameOver)
                          FilledButton(
                            onPressed: widget.onPlayAgain,
                            child: const Text('Play again'),
                          )
                        else
                          const DrawnCardActions(),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gives its [child], a [FittedBox], the height that it needs to show its
/// own child at its natural size scaled down to fit the width, but no
/// smaller than [scale], when an [IntrinsicHeight] above asks.
///
/// Lays out and paints its child as is.
class _MinimumScale extends SingleChildRenderObjectWidget {
  /// The smallest scale of the child's natural size.
  final double scale;

  const _MinimumScale({required this.scale, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderMinimumScale(scale);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMinimumScale renderObject,
  ) {
    renderObject.scale = scale;
  }
}

/// The render object of a [_MinimumScale].
class _RenderMinimumScale extends RenderProxyBox {
  double _scale;

  _RenderMinimumScale(this._scale);

  double get scale => _scale;

  set scale(double value) {
    if (value == _scale) {
      return;
    }

    _scale = value;
    markNeedsLayout();
  }

  /// The height that the child needs at [width].
  double _heightAt(double width) {
    final child = this.child;
    if (child == null) {
      return 0;
    }

    final size = child.getDryLayout(const BoxConstraints());
    if (size.isEmpty) {
      return 0;
    }

    return size.height * min(scale, width / size.width);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);
}
