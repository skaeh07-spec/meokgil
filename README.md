<p align="center"><img src="docs/img/hero.jpg" width="100%" alt="Meokgil: three iPhone screens of the game next to its logo"></p>

<p align="center">
  <a href="https://apps.apple.com/app/id6834088536"><img src="https://img.shields.io/badge/Download%20on%20the-App%20Store-000000?style=for-the-badge&logo=apple&logoColor=white" height="50" alt="Download on the App Store"></a>
  &nbsp;&nbsp;
  <a href="https://skaeh07-spec.github.io/meokgil/play/"><img src="https://img.shields.io/badge/%E2%96%B6%20%20Play%20in%20your%20browser-232120?style=for-the-badge" height="50" alt="Play in your browser"></a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-15%2B-000000?logo=apple&logoColor=white" alt="iOS 15+">
  <img src="https://img.shields.io/badge/Three.js-r160-049EF4?logo=threedotjs&logoColor=white" alt="Three.js r160">
  <img src="https://img.shields.io/badge/JavaScript-no%20framework-F7DF1E?logo=javascript&logoColor=black" alt="JavaScript, no framework">
  <img src="https://img.shields.io/badge/Capacitor-8-119EFF?logo=capacitor&logoColor=white" alt="Capacitor 8">
  <img src="https://img.shields.io/badge/Swift-GameKit%20%C2%B7%20WidgetKit-F05138?logo=swift&logoColor=white" alt="Swift: GameKit and WidgetKit">
  <img src="https://img.shields.io/badge/languages-Korean%20%C2%B7%20English-c23a22" alt="Korean and English">
</p>

**먹길 Meokgil** ("the ink path") is a calm isometric puzzle game drawn in Korean ink-wash (수묵화) style. You guide a scholar across rocks floating in mountain mist to a pavilion. Where the path breaks, one drop of ink becomes a stepping stone, but there is never enough ink. The puzzle is where you place each drop and in what order you walk.

I designed, programmed and published it on my own. It is live on the App Store and gets a new season of chapters with each major update.

<table>
  <tr>
    <td align="center" width="25%"><h2>40</h2>hand-made chapters</td>
    <td align="center" width="25%"><h2>4</h2>seasons, each with a new rule</td>
    <td align="center" width="25%"><h2>5</h2>App Store releases</td>
    <td align="center" width="25%"><h2>1</h2>HTML file runs the game<br><sub>about 2,600 lines, no build step</sub></td>
  </tr>
</table>

## How it plays

<table>
  <tr>
    <td width="44%" align="center"><img src="docs/img/demo.gif" width="300" alt="Gameplay: turning the view lines up a bridge, then a drop of ink links the path"></td>
    <td>
      <p><b>Turn the view, turn the bridges.</b> The camera rotates in 90° steps, and stone discs with bridges on them rotate with it. Lining up a path often means looking at the island from another side.</p>
      <p><b>One drop, one stone.</b> Tap a faint circle to drop ink and make a stepping stone. Inkstones give you one more drop.</p>
      <p><b>Light the pavilion.</b> Collect every lantern, then reach the pavilion.</p>
      <p><b>Three seals per chapter.</b> Clear it, clear it without hints, and clear it within the step limit.</p>
      <p><b>Stuck?</b> A hint shows only your next move.</p>
    </td>
  </tr>
</table>

## Four seasons

Each set of ten chapters has its own paper colour, music and one new rule that changes how you plan.

<p align="center"><img src="docs/img/seasons.jpg" width="100%" alt="One chapter from each season: ink, spring, summer and autumn"></p>

## Endless Path

<table>
  <tr>
    <td>
      <p>After five chapters, the Endless Path opens. Every stage is generated from a seed, grows a little wider than the last, and cycles through the seasons.</p>
      <p>You have two lives. The run is saved after every move, so you can close the app and pick up the same stage later. Your best run goes on a <b>Game Center</b> leaderboard.</p>
      <p>Leftover ink and lucky pouches on the board turn into coins for the Market.</p>
    </td>
    <td width="52%" align="center"><img src="docs/img/endless.gif" width="400" alt="Endless Path stages growing wider and changing season"></td>
  </tr>
</table>

## Market

Hats, robes, footprints, lanterns, music and six companion pets that follow the scholar. Everything is bought with coins earned in play. There are no ads, no in-app purchases and no accounts. Tap an item to try it on in 3D, drag to turn the scholar around, and pinch to zoom in.

<p align="center"><img src="docs/img/market.jpg" width="100%" alt="The market: browsing, trying on a hat up close, and a baby crane companion"></p>

## Home-screen widget

<p align="center"><img src="docs/img/widget.jpg" width="100%" alt="Small and medium Meokgil widgets showing islands at day, night and dusk"></p>

## How it's built

```mermaid
flowchart LR
  subgraph WEB["play/index.html · one file, no build step"]
    direction TB
    UI["UI, saves, Korean/English"]
    ENG["Puzzle engine<br/>tiles · heights · turntables · leaves · bales"]
    SOL["Solver<br/>breadth-first search over game states"]
    GEN["Endless generator<br/>seeded, checked by the solver"]
    REN["Renderer<br/>Three.js · ink-wash shader · ink outlines"]
    AUD["Audio<br/>Web Audio synthesis + seasonal music"]
    UI --> ENG
    ENG --> SOL
    GEN --> SOL
    ENG --> REN
    ENG --> AUD
  end
  subgraph IOS["ios/ · Capacitor 8"]
    direction TB
    WV["WKWebView app shell<br/>haptics · status bar · safe areas"]
    GC["GameCenterPlugin (Swift)<br/>GameKit leaderboard"]
    WID["MeokgilWidget<br/>SwiftUI · WidgetKit"]
  end
  UI -- "bundled by cap sync" --> WV
  UI -- "signIn / submitScore / showLeaderboard" --> GC
```

### Ink wash in WebGL

The scene uses Three.js with an orthographic isometric camera. Instead of textures, standard Lambert materials are patched through `onBeforeCompile`. The lit brightness of each pixel becomes an amount of ink, broken up with fractal noise and stepped into a few washes the way a brush lays them down. Surfaces fade into the paper colour as they sink into the mist.

```glsl
float shade = clamp(1. - lum, 0., 1.);                     // darker light -> more ink
float tone  = smoothstep(.0, .58, shade + (n - .5) * .32);  // uneven, like a brush wash
tone = floor(tone * 3. + n * .7) / 3. * .5 + tone * .5;     // a few distinct washes
tone *= .72 + .56 * gr;                                     // paper grain
vec3 col = mix(diffuseColor.rgb, uInk, clamp(tone, 0., 1.) * uStr);
col = mix(col, uPaper, clamp((-vWY - 1.2) / 4.2, 0., .88)); // lower rock fades into mist
```

Edges are drawn as slightly wobbly ink lines with fat lines (`LineSegments2`). The hanji paper background and the brush strokes and seals in the UI are painted on a canvas at startup. The scholar, the pets and every prop are built from primitives in code, so the 3D scene needs no image files.

### Hints and the solver

The hint button runs a breadth-first search over the full game state: the scholar's tile, the camera rotation (which decides where the bridges point), which ink slots are filled, which lanterns are collected, where every straw bale stands, and how much ink is left. It returns only the first move of the shortest solution. The same search tells the game when a run can no longer be won, and every hand-made chapter was checked with it to make sure it can be solved.

### Procedural Endless stages

A seeded random generator builds candidate boards. A planner finds the minimum ink each one needs. Candidates that are too easy are thrown away, and boards with tempting dead ends are preferred. Seasonal extras like leaves and bales are placed so that the planned route never needs them, which makes them optional shortcuts that save ink.

### Sound

Sound effects are synthesized live with the Web Audio API from oscillators, filtered noise and envelopes, so the game ships no sound-effect files. Each season has its own original music track.

### The iOS app

The web game is wrapped with Capacitor 8. A custom Capacitor plugin in Swift bridges GameKit sign-in, score submission and the leaderboard screen. A SwiftUI/WidgetKit widget shows a different island every day, lit for the time of day. The app also handles haptics, safe areas and iPad scaling.

## Screens

<p align="center"><img src="docs/img/flow.jpg" width="100%" alt="Title screen, chapter select and a summer chapter"></p>

<details>
<summary><b>App Store screenshots from the 1.0 launch</b></summary>
<br>
<p align="center"><img src="docs/img/appstore.jpg" width="100%" alt="Five App Store screenshots"></p>
</details>

## Release history

| Version | What changed |
| --- | --- |
| 1.0 | Launch: ten ink chapters and the Endless Path |
| 1.1 – 1.2 | Spring chapters 11–20 (stairs and height), new chapter select, Game Center leaderboard, resumable Endless runs |
| 1.3 | Summer chapters 21–30 (lily leaves), the Market and coins, first companion pets |
| 1.4 (next) | Autumn chapters 31–40 (straw bales), Endless Path after five chapters, four new pets, redesigned Market with zoom |

## Project structure

| Path | Contents |
| --- | --- |
| [`play/`](play) | The whole game. [`index.html`](play/index.html) holds all the JavaScript, CSS and HTML. The folder also has the music, chapter thumbnails, Three.js and fonts. GitHub Pages serves it, and the iOS app bundles it. |
| [`ios/`](ios) | Xcode project (Capacitor): app delegate with the Game Center plugin, and the `MeokgilWidget` extension |
| [`assets/`](assets) | Source images for the app icon and splash screen |
| `index.html`, `privacy.html` | Support page and privacy policy linked from the App Store |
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

## License

© 2026 Dogeon Nam. All rights reserved. The source is public so you can read it, but please don't republish the game, its art or its music. Three.js (MIT) and the Hahmlet and Pretendard fonts (SIL Open Font License 1.1) keep their own licenses.
