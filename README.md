<p align="center"><img src="docs/img/banner.jpg" alt="A floating ink-wash island with a pavilion" width="100%"></p>

# 먹길 Meokgil · The Ink Path

A calm isometric puzzle game drawn in Korean ink-wash (수묵화) style. You guide a scholar across rocks floating in mountain mist to a pavilion. Where the path breaks, one drop of ink becomes a stepping stone, but there is never enough ink. The puzzle is where you place each drop and in what order you walk.

**[App Store](https://apps.apple.com/app/id6834088536)** · **[Play in your browser](https://skaeh07-spec.github.io/meokgil/play/)** · [Support](https://skaeh07-spec.github.io/meokgil/) · [Privacy](https://skaeh07-spec.github.io/meokgil/privacy.html)

I designed, programmed and published it on my own. It launched on the App Store in November 2026. There have been five releases so far (1.0 to 1.3), and updates add a new season of chapters.

<p align="center"><img src="docs/img/demo.gif" width="280" alt="Gameplay: turning the view lines up a bridge, then a drop of ink links the path"></p>

## The game

- **40 hand-made chapters in four seasons.** Each season adds one new rule:
  - 墨 **Ink:** ink drops become stepping stones, inkstones refill your ink, and stone discs turn when you turn the camera
  - 春 **Spring:** stairs and height
  - 夏 **Summer:** lily leaves that carry you once and then sink
  - 秋 **Autumn:** straw bales you push into gaps (or off the edge, by mistake)
- **Three seals per chapter:** clear it, clear it without hints, and clear it within the step limit.
- **Endless Path:** procedurally generated stages that get wider as you go and cycle through the seasons. You have two lives, the run is saved after every move, and the best run goes on a Game Center leaderboard.
- **Market:** hats, robes, footprints, lanterns, music and companion pets that follow the scholar. You buy them with coins earned in play and try them on in 3D before buying. There are no ads, no in-app purchases and no accounts.
- **Korean and English**, works offline, and runs on iPhone and iPad.

<p align="center"><img src="docs/img/seasons.jpg" alt="One chapter from each season: ink, spring, summer and autumn" width="100%"></p>

## Technical highlights

**Ink wash in WebGL.** The scene uses Three.js with an orthographic isometric camera that turns in 90° steps. Lambert materials are patched through `onBeforeCompile` to add paper grain and ink-wash shading. Every edge is drawn as a slightly wobbly ink line using fat lines (`LineSegments2`). The hanji paper background and the brush strokes and seals in the UI are painted on a canvas when the game starts, so the 3D scene needs no image files. The scholar, the pets and the props are built from primitives in code.

**Puzzle engine and solver.** Each level is a small grid of tiles with heights, turntables, ink slots, leaves and bales. The hint button runs a breadth-first search over the full game state: position, camera rotation, which slots hold ink, which lanterns are collected, where the bales are, and how much ink is left. It shows only the next move. The same search detects when the player can no longer win, and every hand-made chapter was checked with it to make sure it can be solved.

**Procedural Endless mode.** Stages come from a seeded random generator. A planner computes the minimum ink each candidate needs. Candidates that are too easy are rejected, and the generator prefers layouts with tempting dead ends. Seasonal extras (leaves, bales) are placed so that the planned route never needs them, so they work as optional shortcuts that save ink.

**Sound.** All sound effects are synthesized live with the Web Audio API from oscillators, filtered noise and envelopes. Each season has its own original background track.

**iOS app.** The web game is wrapped with Capacitor 8. A custom Capacitor plugin in Swift (`GameCenterPlugin`) bridges GameKit sign-in, score submission and the leaderboard screen. A SwiftUI/WidgetKit home-screen widget shows a different island every day, lit for the time of day. Haptics, safe areas and iPad scaling are handled in the app.

<p align="center"><img src="docs/img/screens.jpg" alt="Title screen, chapter select and the market" width="80%"></p>

## Project structure

| Path | Contents |
| --- | --- |
| [`play/`](play) | The whole game: [`index.html`](play/index.html) is a single file of about 2,600 lines of JavaScript, CSS and HTML, with no framework and no build step. The folder also holds the music, chapter thumbnails, Three.js and fonts. GitHub Pages serves it, and the iOS app bundles it. |
| [`ios/`](ios) | Xcode project (Capacitor): app delegate with the Game Center plugin, and the `MeokgilWidget` extension |
| [`assets/`](assets) | Source images for the app icon and splash screen |
| `index.html`, `privacy.html` | Support page and privacy policy linked from the App Store (GitHub Pages) |
| [`docs/img/`](docs/img) | Images for this README |

## Running it

In a browser, serve `play/` with any static server:

```bash
cd play
python3 -m http.server 8000   # then open http://localhost:8000
```

On iOS (needs Xcode and Node.js):

```bash
npm install
npx cap sync ios   # copies play/ into the Xcode project
npx cap open ios
```

## Built with

Three.js r160 · plain JavaScript · Web Audio API · Capacitor 8 · Swift (GameKit, WidgetKit, SwiftUI)

## License

© 2026 Dogeon Nam. All rights reserved. The source is public so you can read it, but please don't republish the game, its art or its music. Three.js (MIT) and the Hahmlet and Pretendard fonts (SIL Open Font License 1.1) keep their own licenses.
