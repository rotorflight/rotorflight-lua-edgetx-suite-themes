# Cockpit

A cockpit with digits like a segment display: the battery is a ring of blocks, throttle and current have
needle instruments, and beside them stands the picture of your model. A message points out a low battery, a
weak or lost link, a hot ESC and more. After the flight you see the lowest and the highest current, cell and
BEC voltage and ESC temperature, and the headspeed of up to three PID profiles. In full screen a press on the
ring, the link or the readings opens a page with more. Dark, or light for full sun.

Maintained by Rotorflight.

| Before the flight | In flight | After the flight |
| --- | --- | --- |
| ![Before the flight](screenshots/preflight.png) | ![In flight](screenshots/inflight.png) | ![After the flight](screenshots/postflight.png) |

## What it shows

| Screen | Readings |
| --- | --- |
| Before the flight | battery, its profile, cells, capacity and pack, capacity used; ready to arm, or what blocks arming; throttle, current, headspeed; pack, cell and BEC voltage; link; ESC temperature; model, flights, total flight time |
| In flight | battery, its profile and capacity used; flight time; headspeed and governor; throttle and current; pack, cell and BEC voltage; link; ESC temperature, highest current; model, flights, total flight time |
| After the flight | lowest battery level and capacity used; flight time; lowest link quality; highest current; and as bands with the figure now, the least and the most: headspeed for each PID profile, current, voltage per cell, BEC voltage, ESC temperature; voltage sags with the lowest cell voltage, highest temperature of the flight controller and power, transmitter power and skipped frames as they are now; model, flights, total flight time |

The PID and the rate profile stand at the top of these screens, the signal strength before and in the flight, and at the right end the
transmitter's own battery, amber from about the battery warning set on the radio on down. The flight screen appears as soon as the model
is armed. The voltage of a cell is that of the pack divided by the number of its cells, not a measurement of each one.

### After the flight

A band is a scale of blocks, lit from the least to the most of the flight, with a mark at the figure now. A
reading the flight has no figure for has no band, so there is one for each PID profile (P1 to P3) the suite has a headspeed of; the profile set now has a mark.
The capacity used is the highest count of this flight; after a second flight with the same pack the first one can be in it.
The voltage per cell takes the number of cells the pack had at the disarm. A voltage sag is counted when the pack
goes down to the flight controller's minimum cell voltage or below, and anew once it has recovered by 0.05 V per cell. With a sag the
least voltage per cell is red. The least headspeed of a profile and the least current are taken only while the motor drives the
rotor, as far as the suite can tell, so that a spool-up or an autorotation does not count.

On 800x480 all of it stands on one screen, in place of the picture. On the smaller screens the picture stays, with the highest
headspeed and the flight's figure in each row, marked MIN or MAX, and the bands are a page of their own: in full screen the button at the upper right opens it and closes it again, and so does
PAGE > once that key is left to the theme (see *Keys* under [Settings](#settings)) and nothing is set for it there.
A short press on RTN closes it too. Armed again, it shows the flight screen.

A zero in front of a figure is drawn weaker, so the figure is read at a glance. Dashes mean that a reading is
gone, or that a figure has more digits than its place.

### The message under the voltages

It stands there only when something is wrong, and names the worst there is:

| Message | When |
| --- | --- |
| LINK LOST with a time | The link to the helicopter is gone in flight, and for how long. |
| NO MAIN POWER | The main pack is gone while the flight controller still answers. The battery level and the pack voltage of the moment are dashes then. A lost link goes before it: the level is the last one from before then. |
| LAND NOW | Armed, and the battery is at the red level or below. |
| BATTERY LOW | Before and in the flight: the battery is at the yellow level or below; on the ground at the red one too. |
| LOW VOLTAGE | The pack is at the flight controller's minimum cell voltage or below. |
| LINK with its per cent, ESC HOT | At the levels of your own announcements under *Settings* → *Audio* → *Events*, whether they are switched on or not. |
| The ESC's own report | The ESC reports a warning or a fault. |
| PACK NOT FULL | Before the flight: the pack you plugged in was not full. |
| DISCONNECTED | After the flight: the link to the helicopter is gone. The figures of the flight stay. |

The ring and the figure in it turn amber and red at the levels set for all themes under *Settings* → *Dashboard* → *Theme*, *Battery
yellow at* and *Battery red at*, 30 and 15 % as the suite comes.

### The battery profiles

Under the ring stand the battery profiles of the flight controller like the places of a selector, before and in the flight:
a number for each one with a capacity, a dot for the others, and the one in use lit. They show the profile, the quick menu changes it. Below them are the number of cells and
the capacity in use. All of it stands there as soon as the profile in use and the battery settings have been read. Before the
flight the name of the pack you picked stands in the ring, until the used capacity takes that place. On 480x272 the cells and
the capacity stand in the ring as well, only before the flight, and give way to the used capacity too.

### In full screen

Two buttons stand at the top left: the first opens the quick menu, the second the suite's tool. The tool opens only while the model is
disarmed, so its button is grey while it is armed. Four places open a page with more:

| Press on | It opens |
| --- | --- |
| the battery ring | the battery: the ring stays, and beside it stand the cell voltage on a scale from a little under the flight controller's minimum to a full cell, with a mark at the minimum and at the warning, the least and the most of the flight, pack voltage, picked pack, profile, cells, capacity and reserve |
| the link | the link: at the left what the helicopter receives, at the right what the radio receives, each with its link quality and signal strength; the signal-to-noise ratio of both ways, transmitter power, the lowest link quality of the flight and the packet rate |
| the rows under the headspeed, on 800x480 after the flight the bands at the left | the telemetry: twelve readings, with the least (an angle down) and the most (an angle up) of the flight where the suite keeps them |
| the place of the message under the rows, on 800x480 after the flight under the figures at the left | the status: armed or not, what blocks arming, with the number of the reasons that find no room, governor, throttle and ESC, and at the right what happened last with its time |

After a flight a page stands on when the link goes: it says DISCONNECTED then, and its readings turn grey; the ring and what the flight
left keep their colour. The X at the upper right
or a short press on RTN closes a page.

They are there on the screens of the ground, of the flight and after it, not on the page with the bands. Two thin angles mark each of them;
the setting *Frames on tap areas* takes the angles away, the places stay. What the keys do is set on the
settings page *Keys*; a short press on RTN leaves full screen.

## Settings

They are at *System* → *Settings* → *Dashboard* → *Settings* → *Cockpit*, on the pages *Look*, *Value Rows* and *Keys*.

| Setting | Range | Default | What it does |
| --- | --- | --- | --- |
| Colour scheme | As the suite, Dark, Light | As the suite | *As the suite* follows *Settings* → *General* → *Appearance*. |
| Current scale | 150 A, 300 A | 300 A | The end of the current's dial. Above it the needle stays at the end and the digits go on. |
| Frames on tap areas | on, off | on | Two thin angles at each place one can press in full screen. |
| Row 1 to 3 | a value, or off | pack, cell, BEC voltage | The digits under the headspeed. On 800x480 the bands take their place after the flight. |
| Below the flight time 1 and 2 | a value, or off | ESC temperature, highest current | Two small values. A second one that finds no room is left out, as on the smaller screens. |
| Lower right 1 to 3 | a value, or off | model name, flights, total flight time | The three lines under the picture. |
| Top right | a value, or off | RSSI | The value at the top right. |
| Keys: PAGE >, PAGE <, MDL, SYS, TELE | Nothing, Quick menu, Main menu, Flight log, Exit fullscreen | Nothing | What a key does in full screen. It counts only for a key that stands on *Theme* at *System* → *Settings* → *Dashboard* → *Keys*; as the suite comes, that is MDL alone. Main menu and Flight log do nothing while the model is armed. |

## Good to know

- **It needs the suite 0.4.0 or later.** 0.3.0 and older cannot load it and show their *Default* theme instead.
- **To choose it:** *System* → *Settings* → *Dashboard* → *Theme*.
- **To install it:** with the Rotorflight updater, whose part for themes is a preview: [With the updater](../../README.md#with-the-updater).
- **On the card by hand:** the texts have to be put in first, then the theme goes into the folder
  `/SCRIPTS/RFSUITE/user/dashboard/cockpit/`. A card updated from an older suite may still use its old user folder.
  [By hand](../../README.md#by-hand) has the steps, and the start of that page says which folder counts.
- **The picture** is the one the suite finds for your model: a file in `/IMAGES` named like the craft (one that ends in
  the number of cells, as `My Heli-12S`, goes first), or the picture set in the radio's model settings. One without a background looks best. It keeps its proportions; a
  small one is enlarged and gets softer. Without one a helicopter in Rotorflight's design stands there.
- A reading your helicopter does not send leaves its place empty. One that stops becomes dashes, or keeps its
  last figure where the suite does; right after a new connection the suite still holds some figures of the one
  before until new ones arrive. Before the flight a battery consumption of 0 mAh is not shown; from the arming on it stands there
  where the helicopter sends its consumption.
- On a nitro without a battery level the ring stays unlit.
- **When the link is lost in flight** the screen stays until everything is read again: LINK LOST with the time since then stands in red, the helicopter's figures turn
  grey as the last ones there were, the battery level is the one from before, and what tells of the link itself is empty. The flight time and
  the transmitter's battery go on. The pages behind a press close, and can be opened again once the helicopter is back. A widget too small for
  the cockpit shows the red field alone. Armed but not flying yet, the suite shows its own waiting screen instead.
- The highest current of the flight can begin as dashes. The page of the telemetry shows the capacity used as the suite hands it over, also a
  0 that no helicopter has sent.
- Should the picture of a dial be missing on the card, its needle, its figures and the digits still stand there, and so does the lit
  part of the battery ring.
- From 100 minutes on the flight time is in hours and minutes, and says so.
- Temperatures and heights are shown in the units chosen under *Settings* → *Localization*.
- A widget too small for the cockpit shows the battery as a figure over a bar, with the headspeed and the
  flight time beside it where they fit, or a warning in their place.

## Origin of the pictures

The helicopter without a picture is rendered from the 3D model of the
[Rotorflight Configurator](https://github.com/rotorflight/rotorflight-configurator) (`resources/models/bell_cw`,
at 0647cbfc, GPL-3.0). The battery ring and the two dials are pictures made for this theme from the measures of its own layout.
Everything else is drawn by the theme.

## Changes

- **0.1.2** The battery ring and the two dials are drawn finer, the digits are bolder on 800x480,
  and between arming and lift-off the screen is built anew less often.
- **0.1.1** The throttle dial shows on the ground, also at 0 %.
- **0.1.0** First version.
