import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';

import 'heading.dart';
import 'played_card.dart';

/// The screen shown once a player has won the game, announcing the winner.
///
/// The announcement is set in the `displayMedium` text style, which is
/// reserved for it, and everything else in the theme's other styles.
class WinScreen extends StatelessWidget {
  /// The player who won the game.
  final engine.Player winner;

  /// The card that won the game, announced before the winner, or `null` if
  /// no card has been played.
  final PlayedCard? winningCard;

  /// Shows that [winner] has won the game, having played [winningCard].
  const WinScreen({super.key, required this.winner, this.winningCard});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pass & Play')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            spacing: 24,
            children: [
              // Announces the winning card, then the winner, to a screen
              // reader as the game screen is replaced by this one, as the
              // game screen's turn heading announces each card played.
              Semantics(
                liveRegion: true,
                label:
                    winningCard == null ? null : '${winningCard!.description}.',
                child: Heading(
                  '${winner.name} wins!',
                  style: textTheme.displayMedium,
                ),
              ),
              Text(
                '${winner.name} served up a complete meal.',
                style: textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
