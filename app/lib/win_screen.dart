import 'package:game_engine/game_engine.dart' as engine;
import 'package:material_ui/material_ui.dart';

import 'heading.dart';
import 'plate.dart';

/// The screen shown once a player has won the game, announcing the winner
/// and showing their completed plate.
///
/// The announcement is set in the `displayMedium` text style, which is
/// reserved for it, and everything else in the theme's other styles.
class WinScreen extends StatelessWidget {
  /// The player who won the game.
  final engine.Player winner;

  /// The [winner]'s completed plate.
  final engine.Plate plate;

  /// Called when the play again button is pressed, or `null` to disable it.
  final VoidCallback? onPlayAgain;

  /// Shows that [winner] has won the game with [plate], calling
  /// [onPlayAgain] when the play again button is pressed.
  const WinScreen({
    super.key,
    required this.winner,
    required this.plate,
    this.onPlayAgain,
  });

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
              // Announces the winner to a screen reader as the game screen
              // is replaced by this one.
              Semantics(
                liveRegion: true,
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
              // Shrinks the plate to fit a narrow screen, like the game
              // screen's table.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Plate(player: winner, plate: plate),
              ),
              FilledButton(
                onPressed: onPlayAgain,
                child: const Text('Play again'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
