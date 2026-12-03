/// Whether a [Card] is a regular food card or a Spoilt card.
enum CardType {
  /// A food or drink card that completes a place on the plate.
  standard,

  /// A Spoilt card, which can only be placed into an empty slot, and keeps
  /// the meal incomplete until a food card replaces it.
  spoilt,
}
