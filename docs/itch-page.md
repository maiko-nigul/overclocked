# Overclocked: itch.io page

Target platform: **itch.io** (HTML5 game page). Everything below can be pasted into
*Dashboard → Create new project*.

## Cover image

![itch.io cover](cover-itch.png)

`docs/cover-itch.png`: **630 × 500 px**, the size itch.io recommends for the cover image
(minimum 315 × 250, shown at that ratio in browse lists and search). The title and the
tagline are large enough to read at the small 315 × 250 thumbnail size. The image shows the
maxed rig from the game (cryo cooler, triple-fan GPU, RGB RAM, 1600 W PSU) with the
overclock border and click income, so the genre is clear at a glance.

## Page fields

| Field | Value |
|---|---|
| Title | Overclocked |
| Short description / tagline | Click. Upgrade. Don't melt it. A PC-building clicker for the browser. |
| Classification | Games |
| Kind of project | HTML |
| Genre | Simulation (secondary: Strategy) |
| Tags | clicker, incremental, idle, pc-building, management, singleplayer, godot, short |
| Embed options | Embed in page, viewport **1280 × 720**, enable *Fullscreen button* |
| Input | Mouse |
| Average session | 10–15 minutes per run |

## Promo description

> **Your dusty office PC has one job: become a monster.**
>
> Click to run jobs, buy real parts and watch every upgrade appear inside the case: from a
> stock fan to a frosted cryo cooler and a triple-fan GPU. But power and heat fight back.
> Overload the PSU or push the temperature and your rig throttles or crashes. Pick the
> hottest job your cooling can handle, overclock at the right moment, then sell it all and
> build the next generation faster.
>
> **Why play it**
> - **See your build grow:** all 18 parts are visible in the case, RGB included
> - **Clicking with decisions:** power and heat turn greed into risk
> - **Short runs, real replay:** 10–15 minutes per rig, New Build bonuses, best time to beat
> - **Instant play:** runs in the browser, no install
>
> Made with Godot 4.3 by Glen Gregor Paas and Maiko Nigul for the TLÜ game design course.

## Unique selling points (for the presentation)

1. **Visible progress.** Most clickers only grow a number. Here every purchase changes the PC
   in front of you.
2. **Risk in a clicker.** The power limit and heat (throttling, crashes, power surges) make
   buying a decision, not just "buy the next thing".
3. **Short and replayable.** One rig takes 10–15 minutes. New Build bonuses change the
   strategy, and the best time is tracked.

## Uploading the build

1. In Godot: *Project → Export → Web → Export Project* into an empty folder (`index.html`
   must be at the top level).
2. Zip the contents of that folder (not the folder itself).
3. On itch.io upload the zip and tick *This file will be played in the browser*.
4. The export has threads turned off, so it works on itch.io without the
   SharedArrayBuffer setting.

Until the itch.io page exists, the game is also playable at
https://maiko-nigul.github.io/overclocked/.
