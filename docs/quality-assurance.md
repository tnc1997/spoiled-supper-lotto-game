# Quality Assurance

A manual checklist for testing the web app in a desktop browser before a
release. The automated tests cover the rules and the widgets thoroughly, so
this checklist focuses on what only a real browser shows: real input, real
file pickers, fonts, layout at real window sizes, and assistive technology.
It still walks every rule path once, end to end, as a player would.

## Running the checklist

1. Open the release milestone's `Quality assurance` issue
   ([find it here](https://github.com/tnc1997/spoilt-supper-lotto-game/issues?q=is%3Aissue+in%3Atitle+%22Quality+assurance%22)),
   and paste in everything from [Setup](#setup) to the end of this file,
   below its description.
2. Work through it against the deployed app at
   [spoiltsupper.thomasclark.app](https://spoiltsupper.thomasclark.app), or
   against a local release build (`flutter build web` in `app/`, then serve
   `app/build/web`), ticking each item as it passes.
3. For each item that fails, open an issue describing what you did and what
   you saw, and link it from the run's issue.
4. Close the run's issue once every item has passed or has a linked issue.
   Add each linked issue that blocks the release to the release milestone,
   so the milestone, not the run's issue, tracks it.

Unless an item says otherwise, use Chrome at 1920×1080 with the browser zoom
at 100%.

Keep this file up to date: a pull request that adds or changes something a
player can see or do should update the checklist to match.

---

## Setup

### Home screen

- [ ] While the app loads, a splash screen shows the app icon, a white knife
      and fork, on a red background. From the moment the page appears until
      the home screen replaces the splash, the background is red, with no
      blank white page in between.
- [ ] The browser tab shows the title "Spoilt Supper" and the app icon as
      its favicon.
- [ ] The home screen shows the "Spoilt Supper" title and a **Play** button.
- [ ] Pressing **Play** opens the **Pass & Play** setup screen.

### Players

- [ ] The setup screen asks "How many players?", with 2 players chosen by
      default.
- [ ] Choosing 3, then 4, players adds a name field for each; choosing 2
      again removes them.
- [ ] Names typed before changing the player count are kept.
- [ ] Each name field is marked "Optional". Leaving one empty starts the
      game with the default name, e.g. "Player 2".
- [ ] Pressing Enter in a name field moves to the next field. In the last
      field, Enter takes the focus off the field without starting the game.
- [ ] Giving two players the same name, ignoring case, shows "Another
      player is called *name*. Add an initial to tell them apart." under
      both fields, each naming the other player, and disables **Start**. Changing either name clears the error and
      enables **Start** again.
- [ ] Pressing **Start** opens the game, titled **Pass & Play**, with the
      first player's turn shown as "*name*'s turn".
- [ ] Start a game with 2, 3 and 4 players. Each time, the turns go through
      the players in the order they were entered, then back to the first.

## Rule Paths

Each game is shuffled, so some of these only come up during play. Play as
many games as it takes to tick every item, using 2 players to get through
the deck quickly.

You play every seat, so you can steer a game towards an item you still
need. For example, choose **Discard** whenever it's offered to make a game
last longer, or discard a card the next player needs so that they can take
it from the discard pile.

### Drawing

- [ ] At the start of a game, the draw pile shows "30 cards", and the
      discard pile is marked "Empty", shows "0 cards" and can't be pressed.
- [ ] Pressing the draw pile turns its top card face up as the drawn card,
      and the draw pile's count goes down by 1.
- [ ] Pressing the discard pile takes its top card, already face up, as the
      drawn card, without turning it over.
- [ ] While a card is drawn, neither pile can be pressed.

### Playing a Standard Card

- [ ] A standard card whose slot on the player's plate is empty moves to
      that slot by itself, and the turn passes to the next player.
- [ ] A standard card whose slot already has a standard card shows
      **Place** and **Discard**.
  - [ ] **Place** moves it into the slot, the replaced card goes on top of
        the discard pile, and the turn passes.
  - [ ] **Discard** moves it on top of the discard pile, the slot keeps its
        card, and the turn passes.
- [ ] A standard card whose slot has a Spoilt card shows **Place** and
      **Discard**, and **Place** replaces the Spoilt card, which goes on
      top of the discard pile.

### Playing a Spoilt Card

- [ ] A Spoilt card drawn from the draw pile shakes, with a "Spoilt!"
      callout across it, once it's face up.
- [ ] A Spoilt card whose slot is empty moves to that slot by itself.
- [ ] A Spoilt card whose slot already has a card moves to the discard pile
      by itself, and the slot keeps its card.
- [ ] A Spoilt card drawn from the discard pile is played the same way,
      without the shake or callout.
- [ ] The placeholder for a Spoilt card is marked "SPOILT".

### Action Log

- [ ] Each card played is added to the action log above the table, e.g.
      "*name* placed Fish Fingers" or "*name* discarded Leather Boot".
- [ ] With a 20-character player name, the longest allowed, and the window
      narrowed to about 600px wide, an entry such as "*name* discarded
      Potato Peelings" is cut off with "…" on one line, and the table
      doesn't move.

### Refilling the Draw Pile

- [ ] While the last card drawn from the draw pile is being played, the
      draw pile is marked "Empty", shows "0 cards" and can't be pressed.
- [ ] Once that card has been played, every card under the discard pile's
      top card moves to the draw pile: the draw pile's count goes up by
      that many, the discard pile shows "1 card", and its top card stays
      face up. The draw pile's order can't be seen, so this doesn't check
      that the moved cards are shuffled.

### Winning

- [ ] A plate with a standard card in every slot (Main, Drink, Vegetable,
      Carbohydrate and Dessert) wins: the heading changes to "*name* wins!",
      and the winner's full plate is shown.
- [ ] A plate with a Spoilt card in any slot doesn't win, even with every
      slot filled.
- [ ] Win once with a card drawn from the draw pile, once with a card from
      the discard pile, and once by placing a standard card over a Spoilt
      one.
- [ ] Once the game is won, **Play again** replaces **Place** and
      **Discard**, and neither pile can be pressed.
- [ ] Pressing **Play again** returns to the setup screen with the same
      players and names, and **Start** begins a new, differently shuffled
      game.
- [ ] The app bar's back button returns from the game to the setup
      screen, and from the setup screen to the home screen.

## Your Own Card Images

Prepare a folder of images as described in
[Using Your Own Card Images](https://github.com/tnc1997/spoilt-supper-lotto-game#using-your-own-card-images),
with images for some cards, not all, at least one image that isn't 5:8, and
an image that isn't named after a card, e.g. `holiday.png`.

- [ ] The setup screen asks "Do you have your own card images?", with a
      **Choose card images** button.
- [ ] Pressing it opens the browser's file picker. Choosing every file in
      the folder shows "Using your images of *N* cards.", with *N* the
      number of cards with images.
- [ ] Choosing a single matching file shows "Using your image of 1 card."
- [ ] In a game, cards with an image show it, and the rest show their
      placeholder. An image that isn't 5:8 is cropped from its centre, not
      stretched.
- [ ] Choosing images again replaces the old ones.
- [ ] Choosing only images that aren't named after a card, e.g.
      `holiday.png`, shows "None of the files you chose are named after a
      card, so your card images are unchanged.", and the previous images are
      kept. The file picker only offers `.png`, `.jpg`, `.jpeg` and `.webp`
      files.
- [ ] Cancelling the file picker keeps the previous images, with no message.
- [ ] A damaged image, e.g. a text file renamed to `fish-fingers.png`, is
      shown as a placeholder, the other images still show, and the "Using
      your images of *N* cards." count leaves it out.
- [ ] After reloading the page, the images are gone and every card shows its
      placeholder.

## Desktop Screen Sizes

Play a few turns, including a **Place**/**Discard** choice and a Spoilt
card, at each size. Resize the browser window to each size, or use the
developer tools' device toolbar with a custom size.

- [ ] 1280×720
- [ ] 1366×768
- [ ] 1920×1080
- [ ] 2560×1440

At every size:

- [ ] Nothing overflows or is cut off on the game screen. The plate and
      piles grow to fill large windows, and their cards stay the same size
      as each other. In windows too short for the plate and piles at their
      smallest readable size, about 800 pixels or less, e.g. at 1280×720
      and 1366×768, the game screen scrolls instead of shrinking them
      further; at larger sizes, it doesn't scroll.
- [ ] The setup screen's fields stay a readable width, centred, rather than
      stretching across a wide window.
- [ ] **Place**, **Discard** and **Play again** stay full size below the
      table.

And also:

- [ ] Resizing the window during a game, down to as narrow as the browser
      allows and back, reflows the layout without losing the game's state,
      including mid-animation.
- [ ] At 1920×1080 with the browser zoom at 200%, everything is still
      usable without horizontal scrolling, and the names on the cards are
      still readable: at least 12 pixels. The game screen may scroll.

## Browsers

Run [Setup](#setup) and one full game, including a win, in each browser.

- [ ] Chrome
- [ ] Edge
- [ ] Firefox

## Look and Feel

- [ ] The theme is red: the **Play**, **Start**, **Place** and **Play
      again** buttons, the text of **Choose card images** and **Discard**,
      and the card back on the draw pile.
- [ ] Each category's placeholder cards have their own colour, and none is
      easily confused with the red card back.
- [ ] The duplicate-name error is clearly an error, despite its red being
      close to the theme's.
- [ ] The "Spoilt Supper" title on the home screen and the "Spoilt!"
      callout use the Caprasimo font, a heavy, chunky display serif
      ([specimen](https://fonts.google.com/specimen/Caprasimo)). Everything
      else, including the turn heading and "*name* wins!", uses Fredoka, a
      rounded sans-serif
      ([specimen](https://fonts.google.com/specimen/Fredoka)).
- [ ] Cards turn over when drawn from the draw pile, then move smoothly to
      their slot or the discard pile.

## Accessibility

### Keyboard

- [ ] A whole game can be played with the keyboard alone: Tab and
      Shift+Tab move between controls, and Enter or Space presses them.
- [ ] Every focused control, including the draw and discard piles, shows a
      visible focus highlight.
- [ ] Disabled controls, such as an empty pile or the hidden **Place** and
      **Discard** buttons, can't be focused.

### Screen Reader

Use NVDA with Chrome or Firefox. Flutter only builds the page's
accessibility tree once it's enabled, so press Tab once after the page has
loaded, then Enter on "Enable accessibility".

- [ ] The home screen's title and **Play** button are read out.
- [ ] On the setup screen, each control is read with its label, and the
      duplicate-name error is read for the field.
- [ ] The draw and discard piles are read as buttons with their counts, and
      the discard pile with its top card.
- [ ] A drawn card is read out once it's face up, e.g. "Drawn card, Fish
      Fingers, Main", or "Drawn card, Fish Bone, Main, Spoilt" for a Spoilt
      card. While it's still turning over, it may first be read as just
      "Drawn card".
- [ ] After each play, the card played and then whose turn it is are read
      out, e.g. "*name* placed Fish Fingers. *name*'s turn".
- [ ] The win is read out with the card that won it, e.g. "*name* placed
      Fish Fingers. *name* wins!".
- [ ] Each slot on the plate is read with its category and card, or as
      empty.

### Reduced Motion

Turn on the operating system's reduced motion setting, e.g. on Windows,
**Settings** > **Accessibility** > **Visual effects** > **Animation
effects** off, then reload the app.

- [ ] Drawn cards appear face up without turning over.
- [ ] A Spoilt card shows its "Spoilt!" callout without shaking.
- [ ] Played cards go straight to their slot or the discard pile without
      sliding, and the game can be played as normal.
