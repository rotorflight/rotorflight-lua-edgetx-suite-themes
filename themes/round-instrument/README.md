# Round Instrument

A calm dashboard around one round battery gauge, with the headspeed on its left and the flight time
on its right. Dark for the evening, light for full sun.

Not continuously tested by the Rotorflight team.

| Before the flight | In flight | After the flight |
| --- | --- | --- |
| ![Before the flight](screenshots/preflight.png) | ![In flight](screenshots/inflight.png) | ![After the flight](screenshots/postflight.png) |

## Trying it before suite release 0.4.0

The theme needs the suite's theme contract, and no release of the suite has that yet: `snapshot/0.4.0` is meant to be
the first. Until it is out the theme takes a suite packed from its `master` at `c2ea02a`, where it was tested, or later; the
suite's [DEVELOPMENT.md](https://github.com/rotorflight/rotorflight-lua-edgetx-suite/blob/master/DEVELOPMENT.md) says
how to build that package. Release 0.3.0 shows the *Default* theme in its place. The theme has run in the simulator only,
not on a real radio yet, so try it on the bench first, with the main blades off.

To put it on the card by hand, from a copy of this repository with a checkout of the suite beside it:

1. `python3 tools/fill_texts.py themes/round-instrument --suite-root ../suite --out ../round-instrument` makes a copy
   with the texts put in; `../suite` is the suite's folder, and the folder behind `--out` must not exist yet. Add
   `--language de` for German.
2. Copy the contents of the new folder to `/SCRIPTS/RFSUITE/user/dashboard/round-instrument/` on the card. A card
   updated from an older suite can still use the older user folder, see this repository's [README](../../README.md).
3. On the radio choose *Round Instrument* under *System* → *Settings* → *Dashboard* → *Theme* and save.

## What it shows

| Screen | Readings |
| --- | --- |
| Before the flight | battery, voltage per cell, capacity used; pack voltage; ready to arm, or what blocks arming; BEC voltage, current, ESC temperature, link quality |
| In flight | battery, voltage per cell, capacity used; headspeed and governor; flight time and profiles; pack voltage, current, ESC temperature, link quality |
| After the flight | lowest battery level, capacity used, flight time; lowest, highest and present cell voltage, headspeed for each PID profile flown, current, ESC temperature and BEC voltage; voltage sags with their lowest cell voltage; lowest link quality, highest MCU temperature, highest power, transmitter power, skipped frames, number of flights, total time, clock |

That is how the theme comes; the values under the ring can be chosen for the screens before and in flight
(see *Settings*). The 800x480 screen has a
second row of small ones. The flight screen appears as soon as the model is armed.

### After the flight

Beside the ring each reading stands as a pair, the lowest and the highest of the flight with a line between them. The
small grey figure beside it is what the reading is now, or was *last* once the helicopter no longer answers. Where
there is little room the grey figure stands without its word. On a nitro there is no line of a flight battery; the
voltage of the receiver pack stands in the ring, or beside it where a battery level is reported. The headspeed has a
pair for each of the PID profiles 1 to 3 that was flown, and one for the whole flight where none was recorded. *V
SAGS* counts how often the pack fell to the flight controller's minimum cell voltage; it is red with the lowest cell
voltage reached, or 0. A reading the flight has no figure for is left out. The cell voltage is worked out with the
cells of the pack that was flown. All of it stands on one screen, so it can be read in the widget as well, where
nothing can be pressed.

### The word at the top right

The ring and the word change at the two marks on the ring. The word names the worst there is:

| Word | When |
| --- | --- |
| NO MAIN POWER | The main pack is gone while the flight controller still answers. |
| LAND NOW | Armed, and the battery is at the critical mark or below. |
| BATTERY | The battery is at the warning mark or below; on the ground at the critical mark too. |
| LOW VOLTAGE | The pack is at the flight controller's minimum cell voltage or below. |
| LINK with its per cent, ESC HOT | At the levels of your own announcements under *Settings* → *Audio* → *Events*, whether they are switched on or not. |
| The ESC's own report | The ESC reports a warning or a fault. |
| PACK NOT FULL | Before the flight: the pack you plugged in was not full. |
| DISCONNECTED | After the flight: the link to the helicopter is gone, the figures are final. |

**ALL OK is a promise.** It speaks for the battery level, the pack voltage and the link, for the ESC's temperature
where it is sent, and before the flight for arming; and it says that the ESC reports no warning and no fault, as far
as it reports any. It stands there only while each of them has been read and is good. If the battery level, the
voltage or the link has not been read, or cannot be judged, *ALL OK* does not stand there; nor once a temperature or a
report of the ESC that was there is missing. The theme goes by what the suite hands it: an ESC that has stopped can
keep its last figure there, or count as one without a report. After the flight it is not shown.

## Settings

The settings have three pages. As it comes the theme shows the design, so there is no need to open them.

| Setting | Range | Default | What it does |
| --- | --- | --- | --- |
| **Look:** Colour scheme | As the suite, Dark, Light | As the suite | The colours and the picture of the ring. *As the suite* follows *Settings* → *General* → *Appearance*. |
| Battery yellow at | 0 to 100 % | 25 % | The first mark on the ring: from here on the ring is amber. |
| Battery red at | 0 to 100 % | 10 % | The second mark: from here on the ring is red. It never stands above the first. |
| **Value Rows:** Value 1 to 4 | the values below, or off | pack voltage, current, ESC temperature, link | The four values under the ring. |
| Small value 1 to 4 | the values below, or off | BEC voltage, throttle, RSSI, transmitter power | The second row, on the 800x480 screen only. |
| **Keys** | nothing, quick menu, main menu, flight log, leave full screen | nothing | What PAGE, MDL, SYS and TELE do in full screen, where the suite's own Keys page leaves a key to the theme. |

The values: voltage, cell voltage, current, power, throttle, ESC temperature, ESC load, MCU temperature, BEC
voltage, BEC current, BEC temperature, tail speed, altitude, link quality, RSSI, transmitter power,
transmitter link quality (TQ), RSNR.

A place shows the same value before and in flight, with two exceptions on the ground. The pack voltage stands large
on the left there, so its place shows the BEC voltage, and a second BEC voltage gives way to the profiles; and the
throttle gives way to the number of flights. The screen after the flight is the same for everybody; only the altitude takes
the place of the highest power where it has been chosen.

## Good to know

- A reading your helicopter does not send leaves its place empty. One that stops is shown as `--`, or keeps
  its last figure where the suite does.
- Without a battery level, on a nitro for example, the ring stays empty and the pack voltage stands in it.
- A receiver that reports its link as a signal strength in dBm never gets ALL OK, since there is no
  level to judge it by.
- While the link is gone in flight the suite shows its own waiting screen in place of any theme.
- Right after a new connection the suite still holds the last voltage and link quality of the one before
  until new ones arrive, so for that moment ALL OK can rest on them. A headspeed or a current of the
  helicopter before stays as long as the new one sends none.
- Temperatures and the altitude are shown in the units chosen under *Settings* → *Localization*.
- In full screen two buttons stand at the top left. The first opens the quick menu. The second opens the
  suite's tool, which works only while the model is disarmed: while it is armed the button is grey and a press
  does nothing. A short press on RTN leaves full screen. The keys can do the same, see *Keys* under *Settings*.
- A name too long for the header is left out; the arm state and the word at the right stay.
- A widget too small for the ring shows the battery as a figure over a bar, with the headspeed and the
  flight time beside it where they fit.

## Changes

- **0.1.0** First version.
