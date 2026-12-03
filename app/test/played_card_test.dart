import 'package:flutter_test/flutter_test.dart';
import 'package:game_engine/game_engine.dart' as engine;
import 'package:spoilt_supper_lotto_game/game_notifier.dart';
import 'package:spoilt_supper_lotto_game/played_card.dart';

void main() {
  group(
    'PlayedCard',
    () {
      const fishBone = engine.Card(
        id: '1',
        type: engine.CardType.spoilt,
        category: engine.Category.main,
        name: 'Fish Bone',
      );

      final alice = engine.Player(name: 'Alice');

      test(
        'describes a card placed',
        () {
          final playedCard = PlayedCard(
            player: alice,
            card: fishBone,
            play: DrawnCardPlay.place,
          );

          expect(playedCard.description, 'Alice placed Fish Bone');
        },
      );

      test(
        'describes a card discarded',
        () {
          final playedCard = PlayedCard(
            player: alice,
            card: fishBone,
            play: DrawnCardPlay.discard,
          );

          expect(playedCard.description, 'Alice discarded Fish Bone');
        },
      );
    },
  );
}
