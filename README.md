# Spoilt Supper

**Spoilt Supper** is a from-scratch Flutter recreation of the 1983 Orchard
Toys / Macdonald 345 card game *Tummy Ache*. Players race to build a complete
meal on their place-setting board (Main, Drink, two Sides, Dessert) by drawing
cards from a shared pile, while avoiding — or laughing at — the "Spoilt"
cards mixed into the deck.

Ships as a web app first, designed for desktop screen sizes, with a
mobile-responsive PWA, computer opponents, native desktop/mobile app builds,
and online multiplayer following on the roadmap below. Open source, MIT
licensed.

This is an independent, fan-made project. It is **not affiliated with,
endorsed by, or sponsored by** Orchard Toys or Macdonald 345 — see
[Assets & Copyright Policy](#assets--copyright-policy) below.

---

## Table of Contents

- [Roadmap](#roadmap)
- [Repository Layout](#repository-layout)
- [Getting Started](#getting-started)
- [Using Your Own Card Images](#using-your-own-card-images)
- [Key Technical Decisions](#key-technical-decisions)
- [Assets & Copyright Policy](#assets--copyright-policy)
- [Out of Scope / Non-Goals](#out-of-scope--non-goals)
- [Contributing](#contributing)

---

## Roadmap

| Version    | Milestone                                                          |
|------------|--------------------------------------------------------------------|
| **v0.1.0** | Pass & Play (2–4 players, one device) — Web (desktop screen sizes) |
| **v0.2.0** | Mobile-responsive PWA                                              |
| **v0.3.0** | Computer opponents                                                 |
| **v0.4.0** | Native platform builds (Android, Windows/Linux desktop)            |
| **v0.5.0** | Online multiplayer                                                 |

iOS and macOS native builds are out of scope (see
[Out of Scope / Non-Goals](#out-of-scope--non-goals)); iOS users are served
by the v0.2.0 PWA via Safari's "Add to Home Screen."

For the full design rationale behind these decisions, see
[`SPECIFICATION.md`](SPECIFICATION.md).

Before each release, the web app is tested by hand against the checklist in
[Quality Assurance](docs/quality-assurance.md).

---

## Repository Layout

This repository is structured as a Dart/Flutter monorepo from the start,
even though online play isn't planned until v0.5.0, so the rules engine
stays decoupled from UI code and can be reused by a server later without a
rewrite:

```
spoilt-supper-lotto-game/
├── packages/
│   └── game_engine/     # pure Dart: Card, Category, Player, GameController, rules
├── app/                 # Flutter client (web first, then PWA/desktop/mobile)
├── server/              # Dart WebSocket server (added in v0.5.0)
├── SPECIFICATION.md      # full project specification and key decisions
└── README.md             # this file
```

- **`packages/game_engine`** — the shared, pure-Dart rules engine (cards,
  categories, players, game state, turn logic). Has no dependency on
  Flutter or the UI, so it can be used unmodified by both the app and the
  future server.
- **`app`** — the Flutter client. See [`app/README.md`](app/README.md) for
  app-specific setup and run instructions.
- **`server`** — a lightweight, self-hosted Dart WebSocket server (`shelf` +
  `web_socket_channel`), arriving in v0.5.0 to support online multiplayer.

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Dart SDK
  `^3.0.0`, bundled with Flutter)
- A web browser (Chrome recommended) for running the v0.1.0 web target

### Running the app

```bash
cd app
flutter pub get
flutter run -d chrome
```

See [`app/README.md`](app/README.md) for more detail on the Flutter client,
including build and test commands.

### Deploying the app

Every push to `main` builds the web app and deploys it to GitHub Pages at
[spoiltsupper.thomasclark.app](https://spoiltsupper.thomasclark.app), using
the [Deploy workflow](.github/workflows/deploy.yml). To deploy a fork, set
your fork's Pages source to **GitHub Actions** in its repository settings,
and enable workflows in its **Actions** tab, as GitHub disables them on
forks. To redeploy without a push, e.g. after changing the custom domain,
run the Deploy workflow from the **Actions** tab.

The web build is a static site, so it runs on any static host too. Build it
with `flutter build web` in `app/` and serve `app/build/web`. If the site
isn't served from the root of its domain, pass the path with `--base-href`,
e.g. `flutter build web --base-href /spoilt-supper/`.

---

## Using Your Own Card Images

By default, every card is shown as an original placeholder: a plain card in
its category's colour with the food's name as text. If you own a copy of the
physical game, you can show your own images of the cards instead, e.g.
photographed or scanned from your copy.

Your images stay on your device. The app reads them from the files you
choose and never uploads, syncs, or shares them, and they aren't bundled
into any build. See the [Assets & Copyright Policy](#assets--copyright-policy).

### Cropping scans with `tools/crop-cards.sh`

If you've scanned your cards as A4 pages (`.jpg`) with each card in the
top-left corner, [`tools/crop-cards.sh`](tools/crop-cards.sh) crops them to
the 260×416px card template as `.png` files. It needs
[ImageMagick](https://imagemagick.org/) (`magick`) on your `PATH`:

```bash
./tools/crop-cards.sh --input ~/scans --output ~/card-images --dpi 300
```

Each cropped image keeps its scan's name (e.g. `scan-001.jpg` becomes
`scan-001.png`), so rename each one to its card's name when preparing your
folder, below.

### Preparing a folder of images

Put one image per card in a folder of your choice, named after the card
using the names in the [table below](#card-image-file-names), e.g.
`fish-fingers.png` for Fish Fingers. You don't need an image for every card;
any card without one is shown as a placeholder.

- **File types** — `.png`, `.jpg`, `.jpeg`, or `.webp`. If you have more
  than one image of a card, the first in that order is used, e.g.
  `fish-fingers.png` over `fish-fingers.jpg`.
- **Case** — names are matched case-insensitively, so `Fish-Fingers.PNG`
  works on every platform.
- **Shape and size** — cards are 5:8 (width:height). An image of another
  shape is cropped from its centre to fit. The crop template is 260×416px;
  images are kept at up to 520×832px, so anything larger looks no sharper
  and only takes longer to load.
- **Other files** — files whose names don't match a card are ignored, so
  the folder can hold other things too.

If you're contributing to this repository, keep the folder outside your
clone, so your images can't be committed by accident (see
[Contributing](#contributing)).

### Choosing your images in the app

On the **Pass & Play** setup screen, press **Choose card images**, under
"Do you have your own card images?", and choose **all** the files in your
folder. On the web, browsers can't open a whole folder, so open the folder
and select every file in it (e.g. Ctrl+A / Cmd+A).

The app tells you how many cards it found images for, and uses them for
every card in the game. To use other images, press **Choose card images**
again; the new ones replace the old. If you cancel, or none of the files
you choose are named after a card, the images you already chose are kept.

Your images last for the current session only; choose them again next time
you open the app.

If an image can't be read or decoded, e.g. because the file is damaged or
was moved after you chose it, that card is shown as a placeholder and the
others are unaffected. The number of cards the app tells you it found
images for leaves it out.

### Card image file names

These names are fixed and won't change in future versions, so a folder you
prepare now keeps working. Add any of the supported extensions.

| Category     | Card            | File name         | Spoilt?  |
|--------------|-----------------|-------------------|----------|
| Carbohydrate | Baked Potato    | `baked-potato`    |          |
| Carbohydrate | Boiled Potatoes | `boiled-potatoes` |          |
| Carbohydrate | Chips           | `chips`           |          |
| Carbohydrate | Mashed Potato   | `mashed-potato`   |          |
| Carbohydrate | Mouldy Potato   | `mouldy-potato`   | Yes      |
| Carbohydrate | Potato Peelings | `potato-peelings` | Yes      |
| Dessert      | Apple Core      | `apple-core`      | Yes      |
| Dessert      | Banana Skin     | `banana-skin`     | Yes      |
| Dessert      | Fruit Salad     | `fruit-salad`     |          |
| Dessert      | Ice Cream       | `ice-cream`       |          |
| Dessert      | Jelly           | `jelly`           |          |
| Dessert      | Strawberries    | `strawberries`    |          |
| Drink        | Bug Soda        | `bug-soda`        | Yes      |
| Drink        | Grape Soda      | `grape-soda`      |          |
| Drink        | Milk            | `milk`            |          |
| Drink        | Orange Soda     | `orange-soda`     |          |
| Drink        | Pond Water      | `pond-water`      | Yes      |
| Drink        | Water           | `water`           |          |
| Main         | Fish Bone       | `fish-bone`       | Yes      |
| Main         | Fish Fingers    | `fish-fingers`    |          |
| Main         | Lamb Chops      | `lamb-chops`      |          |
| Main         | Leather Boot    | `leather-boot`    | Yes      |
| Main         | Sausages        | `sausages`        |          |
| Main         | Steak Pie       | `steak-pie`       |          |
| Vegetable    | Baked Beans     | `baked-beans`     |          |
| Vegetable    | Carrots         | `carrots`         |          |
| Vegetable    | Dandelions      | `dandelions`      | Yes      |
| Vegetable    | Mouldy Lettuce  | `mouldy-lettuce`  | Yes      |
| Vegetable    | Peas            | `peas`            |          |
| Vegetable    | Tomatoes        | `tomatoes`        |          |

The names are defined in
[`app/lib/card_image_name.dart`](app/lib/card_image_name.dart), and the
loader in [`app/lib/card_images_data.dart`](app/lib/card_images_data.dart).

---

## Key Technical Decisions

A short summary of the decisions that shape this codebase — see
[`SPECIFICATION.md`](SPECIFICATION.md) for full rationale on each:

- **Framework** — Flutter, single codebase targeting Web, Android, and
  Windows/Linux desktop. iOS and macOS native builds are excluded (see
  [Out of Scope](#out-of-scope--non-goals)).
- **State management** — a top-level `StatefulWidget` + `InheritedWidget`;
  no external state management package.
- **Card art** — original placeholder assets (text and colour-coded cards)
  ship in the repo. Users may optionally supply their own locally sourced
  images via a local override system — never bundled, synced, or shared
  in-app. See [Using Your Own Card Images](#using-your-own-card-images).
- **Card data** — confirmed against the maintainer's physical 1983 copy; see
  Appendix A of [`SPECIFICATION.md`](SPECIFICATION.md) for the full card
  list.
- **Online architecture (v0.5.0)** — a shared `game_engine` package used by
  both the Flutter client and a self-hosted Dart WebSocket server. There is
  no centrally hosted "official" server — every deployer self-hosts their
  own instance.
- **Access control (v0.5.0)** — a shared, env-configured passcode is
  required to *create* a room; joining an existing room by code stays open.
- **Typography** — **Caprasimo** (Google Fonts) reserved for two fixed,
  dramatic moments (home-screen title, Spoilt reveal callout); **Fredoka**
  (Google Fonts) for everything else — card labels, buttons, selectors, turn
  banner (including the winner's announcement), action log, settings text,
  and any persistent in-game headers.
- **License** — MIT.

---

## Assets & Copyright Policy

- This repository contains **no** Orchard Toys / Macdonald 345 artwork,
  branding, or trademarks.
- Spoilt Supper is an independent, fan-made project and is not affiliated
  with, endorsed by, or sponsored by Orchard Toys or Macdonald 345.
- Default cards are original placeholders (plain background, category
  colour, food name as text).
- Card names used throughout this project are the maintainer's own original
  descriptions of imagery on the physical cards, not printed text from
  them — the physical cards display only images, with no text at all.
- Users may personally supply their own card images (e.g. photographed or
  scanned from a copy they own) by choosing files from a local folder (see
  [Using Your Own Card Images](#using-your-own-card-images)). This is a
  personal, local-only feature — the app never uploads, syncs, or shares
  these files.
- Contributors **must not** submit copyrighted third-party art, scans, or
  trademarked assets to this repository.

---

## Out of Scope / Non-Goals

These are deliberate exclusions from the current roadmap (v0.1.0 – v0.5.0),
not oversights — noted here so they don't get silently proposed or
half-built by a future contributor. Any of these could be revisited, but
that should be a deliberate scope decision, not an assumption.

- **User accounts / authentication** — play is via room codes and a
  creation passcode only; no persistent player identity or login system is
  planned.
- **AI difficulty levels** — a single baseline strategy only. Difficulty
  tiers were considered and deliberately cut given how little strategic
  depth the game has to tier.
- **Spectator mode** — online multiplayer (v0.5.0) is participants-only.
- **In-game chat** — not part of the v0.5.0 online multiplayer MVP scope.
- **Reconnection / session resume** — v0.5.0 disconnect handling is
  intentionally basic (detect and notify only); resuming a dropped player's
  session mid-game is not planned.
- **Native iOS / macOS builds** — excluded from v0.4.0's native platform
  builds (both require a Mac to build on; iOS also needs a paid Apple
  Developer account). iOS is still reachable via the v0.2.0 PWA.
- **A centrally hosted "official" server** — by design, no default or
  maintainer-run server is bundled or pointed to; every deployer (including
  the maintainer) self-hosts their own instance.

---

## Contributing

This project is in early development (pre-v0.1.0). Issues and pull requests
are welcome — please read [`SPECIFICATION.md`](SPECIFICATION.md) first to
understand the design decisions already made, especially around scope
(see [Out of Scope / Non-Goals](#out-of-scope--non-goals)) and the
[Assets & Copyright Policy](#assets--copyright-policy) if you're
contributing artwork or card data.
