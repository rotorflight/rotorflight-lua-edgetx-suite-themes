# KSE5

A dashboard after Kyle Stacy's KSE5: four thin rings for the battery, the headspeed, the current and the ESC
temperature over the picture of your model and four tiles. In flight the last three have their highest value
of the flight below them. After the flight the same places show what it reached. His 22 colour themes are
there, and one that follows the colour scheme of the suite. In full screen a press on a ring, a tile or the
link opens a page with more.

Not continuously tested by the Rotorflight team.

| Before the flight | In flight | After the flight |
| --- | --- | --- |
| ![Before the flight](screenshots/preflight.png) | ![In flight](screenshots/inflight.png) | ![After the flight](screenshots/postflight.png) |

## Credits

**KSE5 is a dashboard by Kyle Stacy: https://github.com/kylestacy2/KSE-Dashboards.** The design is his: the four rings with
a line of figures below each, the tiles with the bar at their side, the picture with the number of flights, and the 22 colour
themes with their names. The code is not: this theme is written anew for the suite's theme contract, after his description
and his published pictures. It holds none of his files, neither code nor pictures nor sounds. The colours were measured
from those pictures, and in five of the themes a few were changed so that they can be read (below).

His own KSE5 is a widget that runs without the suite. This theme runs inside the suite and leaves to it what the suite does already.

The suite brings a theme named *@KSE5* as well. That one is made of the suite's own tiles, with other screens in and after the
flight, and has no colour themes. This one keeps the original's one screen for the whole flight and its colours. Both can be on the card.

## What it shows

| Screen | Readings |
| --- | --- |
| Before and in the flight | rings: battery with its profile, cells and pack voltage; headspeed, current and ESC temperature, once armed each with its highest value since then; tiles: governor, BEC voltage, voltage per cell or of the pack, capacity used in mAh; at the top the model's name, the flight time, the PID and the rate profile, the link, the transmitter's battery; below the picture the number of flights |
| After the flight | rings: lowest battery level with the highest pack voltage; highest headspeed with the lowest, highest current with the highest power, highest and lowest ESC temperature; tiles: lowest link quality, BEC voltage and voltage per cell or of the pack, capacity used; flight time |

- **Warnings:** the title of a ring stands on a filled strip when something is wrong, and the ring changes its colour. The battery's does it
  in two steps, at the levels set for all themes under *Settings* → *Dashboard* → *Theme*, the ESC temperature's at those of its announcement
  under *Settings* → *Audio* → *Events*. The strips are amber and red; on a light ground the first is brown, and on grounds where red is not seen the
  second is white or black. Before the flight the battery's first step also means that the pack was not full when it was plugged in, and the second,
  with dashes, that the main pack is gone while the flight controller still answers.
- **The four bars of the link** change their colour at the levels of the link quality's announcement. On a receiver that sends a signal strength alone they do not.
- **Before the flight,** as soon as the arm state has been read, the governor's tile says *DISARMED*, or *BLOCKED* with the number of reasons that block arming and the first of them.
- **After the flight,** once the link to the helicopter is gone, *DISCONNECTED* stands at the top of the whole screen and the figures of the flight stay. After an arming without a flight the
  screen from before it comes back. The capacity used is the highest count of this flight; after a second flight with the same pack the first one can be in it.
- **No cell is measured:** *V/CELL* is the voltage of the pack divided by the number of its cells. Where that number is only estimated or in doubt, the voltage of
  the pack stands there. After the flight *MIN V/CELL* goes by the number the flight was flown with, if the theme saw it stand from the
  ground to the landing without a gap of more than three seconds, else *MIN PACK VOLT*.
- **A helicopter that reports a wrong number of cells** can still get a wrong voltage per cell here: in a second flight with the same pack and after it, when the link
  dropped or the reported number changed or was gone for a moment between the two flights. *Whole pack* in the settings does without that number.
- A reading whose sensor is silent shows dashes and an empty ring.

### In full screen

| Press on | It opens |
| --- | --- |
| the three lines at the top left | the quick menu |
| the battery | the page with the battery |
| headspeed, current, ESC temperature | the page with the telemetry |
| the four tiles | the page with the status |
| the link and the transmitter's battery | the page with the link |

The four pages are the suite's, in the colours chosen here; the quick menu looks as it does with every theme. A short press on RTN closes a page, and leaves full screen where none is open.

## Settings

They are at *System* → *Settings* → *Dashboard* → *Settings* → *KSE5*, on the pages *Look* and *Keys*.

| Setting | Range | Default | What it does |
| --- | --- | --- | --- |
| Colour scheme | As the suite, or one of Kyle Stacy's 22: Dark, Light, Arctic Blue, Midnight Violet, Orange, Red, Blue, Pink, Green, Purple, Reef, Royal, Ember, Graphite, Glacier, Sunset, Synthwave, Gulf, Voltage, Titanium Ember, Aurora, Desert Night | Dark | *As the suite* is a light or a dark look close to the suite's colours, whichever is chosen under *Settings* → *General* → *Appearance*. |
| Voltage | Per cell, Whole pack | Per cell | What the tile of the voltage shows, in and after the flight. |
| Headspeed: ring full at | 500 to 6000 rpm | 3000 rpm | Where the ring is closed. The figure goes on above it. |
| Current: ring full at | 10 to 500 A | 150 A | The same, where the suite has no current limit of the ESC on file; with one the ring is full at that limit. |
| ESC temperature: ring full at | 40 to 150 °C | 100 °C | The same. |
| Keys: PAGE >, PAGE <, MDL, SYS, TELE | Nothing, Quick menu, Main menu, Flight log, Exit fullscreen | Nothing | What a key does in full screen. It counts only for a key that stands on *Theme* at *System* → *Settings* → *Dashboard* → *Keys*. |

**Another colour for each helicopter:** *System* → *Settings* → *Dashboard* → *Settings* → *Per-Model Settings*, choose the model, switch its own settings on, then this theme. *Allow per-model settings* on the page *Theme* has to be on.

In *Light*, *Red*, *Pink*, *Sunset* and *Gulf* a few of his colours are made lighter or darker, as far as it takes to read them on their ground.

## If you come from the KSE5 widget

| Setting of the widget | In the suite |
| --- | --- |
| Theme | *Colour scheme*, above, also for each model |
| Heli Type | Not needed: the theme shows what the helicopter sends. Without a battery level its voltage stands in the first ring, after the flight the lowest; on a nitro (governor mode *NITRO*) that of the BEC where there is no pack voltage. |
| Battery Reserve % | *Setup* → *Power* → *Battery*, *Consumption reserve* |
| Battery Voice | *Settings* → *Audio* → *Events*, *SmartFuel* and *Voltage* |
| Motor Switch | Not needed: the suite reads from the flight controller whether the model is armed and what the governor does. |
| Flight Counter | The flights the flight controller counts, or those the suite has seen where it sends none; to correct the number: *Setup* → *Controls* → *Stats* |
| KSE Counter Min | Not there: the flight controller decides what counts as a flight |
| TX Battery | The battery range in the radio's own settings |
| Rx Pack Minimum, Maximum | Not there: the voltage is shown without a percentage |
| A tap for the battery profile | The quick menu, *Battery Profile*, offered while the model is disarmed, fully connected and has a battery profile with a capacity. A press on the battery opens the page with the battery |
| Model image | A file in `/IMAGES` named like the craft, one with the number of cells behind it first (`My Heli-12S`), else the picture in the radio's model settings |

OMPHOBBY models without Rotorflight are not supported by the suite.

## Good to know

- **It needs the suite 0.4.0 or later.** An older one shows its *Default* theme instead.
- **To choose it:** *System* → *Settings* → *Dashboard* → *Theme*.
- **To install it:** with the Rotorflight updater, whose part for themes is a preview: [With the updater](../../README.md#with-the-updater).
  By hand the texts have to be put in first: [By hand](../../README.md#by-hand).
- **It reads the sensors by the names Rotorflight gives them:** `Hspd`, `Curr`, `Gov`, `Vbec`, `Capa`. A helicopter that sends them under other
  names shows dashes there. The capacity used is the figure of the suite, so that of *SmartFuel* where it works.
- The suite keeps the last pack voltage and link of the helicopter before. They can stand for one that sends neither.
- A lowest voltage of six tenths of the highest or less is left out, and one of 2 V per cell or less where the number of cells is known: it is taken for a pack that came
  off or gave out. The voltage of one that gave out above that stands there.
- When the link is lost in flight, the suite's waiting screen takes the place of the theme until it is connected again. An open quick menu stays.
- Without a picture of the model the suite's logo stands there, all in white where its blue cannot be read on the ground.
- A smaller widget shows the rings alone, as many as find room, and a very small one the battery as a figure over a bar.

## Origin of the pictures

`logo-white.png` is the Rotorflight logo of the suite (`src/rfsuite/widgets/dashboard/gfx/logo.png`, GPL-3.0) with all its letters in white. Everything else is
drawn by the theme.

## Changes

- **0.1.0** First version.
