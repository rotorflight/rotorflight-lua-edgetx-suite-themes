# Round Instrument

A calm dashboard around one round battery gauge, with the headspeed on its left and the flight time
on its right. Dark for the evening, light for full sun.

Not continuously tested by the Rotorflight team.

| Before the flight | In flight | After the flight |
| --- | --- | --- |
| ![Before the flight](screenshots/preflight.png) | ![In flight](screenshots/inflight.png) | ![After the flight](screenshots/postflight.png) |

**It needs suite release 0.4.0 or later.** An older release shows the *Default* theme in its place.

## What it shows

| Screen | Readings |
| --- | --- |
| Header of every screen | model name, arm state, the transmitter's own battery (*TX*, amber when it is low), the word at the top right |
| Before the flight | battery, voltage per cell, capacity used; pack voltage, battery profile in use and the name of the pack picked for this model; ready to arm, or what blocks arming; BEC voltage, current, ESC temperature, link quality |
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

The ring and the word change at the two marks on the ring, the warning mark and the critical one. They are the battery
levels you have set for every theme under *Settings* → *Dashboard* → *Theme*, 30 and 15 % as the suite comes. The word
names the worst there is:

| Word | When |
| --- | --- |
| NO MAIN POWER | The main pack is gone while the flight controller still answers. What is live of the battery's level and voltage is not shown then. |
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
report of the ESC that was there is missing. The theme goes by what the suite hands it, and that can be a last figure:
that of an ESC that has stopped, or, right after a new connection, a voltage or a link quality from the one before
(see *Good to know*). After the flight it is not shown.

## Settings

The settings have three pages. As it comes the theme shows the design, so there is no need to open them.

| Setting | Range | Default | What it does |
| --- | --- | --- | --- |
| **Look:** Colour scheme | As the suite, Dark, Light | As the suite | The colours and the picture of the ring. *As the suite* follows *Settings* → *General* → *Appearance*. |
| Frames on tap areas | On, Off | On | Two thin angles at each place that opens a page in full screen, see below. Off takes the angles away, not the presses. |
| **Value Rows:** Value 1 to 4 | the values below, or off | pack voltage, current, ESC temperature, link | The four values under the ring. |
| Small value 1 to 4 | the values below, or off | BEC voltage, throttle, RSSI, transmitter power | The second row, on the 800x480 screen only. |
| **Keys** | nothing, quick menu, main menu, flight log, leave full screen | nothing | What PAGE, MDL, SYS and TELE do in full screen, where the suite's own Keys page leaves a key to the theme. |

The values: voltage, cell voltage, current, power, throttle, ESC temperature, ESC load, MCU temperature, BEC
voltage, BEC current, BEC temperature, tail speed, altitude, link quality, RSSI, transmitter power,
transmitter link quality (TQ), RSNR.

A place shows the same value before and in flight, with two exceptions on the ground. The pack voltage stands large
on the left there, so its place shows the BEC voltage, and a second BEC voltage gives way to the profiles; and the
throttle gives way to the number of flights. The screen after the flight is the same for everybody; only the altitude takes
the place of the highest power where it has been chosen and recorded.

## Good to know

- A reading your helicopter does not send leaves its place empty. One that stops is shown as `--`, or keeps
  its last figure where the suite does.
- Without a battery level, on a nitro for example, the ring stays empty and the pack voltage stands in it.
- A receiver that reports its link as a signal strength in dBm never gets ALL OK, since there is no
  level to judge it by.
- While the link is gone in flight the suite shows its own waiting screen in place of any theme.
- Right after a new connection the suite still holds the last voltage and link quality of the one before
  until new ones arrive. So ALL OK waits until the link has been up for 5 seconds. Where a new reading takes longer, it
  can stand on the old one: nothing tells the theme how old a single reading is. A headspeed or a current of the
  helicopter before stays as long as the new one sends none.
- Temperatures and the altitude are shown in the units chosen under *Settings* → *Localization*.
- **In full screen four places open a page with more on the subject:** the ring opens the battery, the
  link's value the link (the telemetry, as long as no link value has been read), the word at the top right the
  status, also while no word stands there, and the values under the ring the telemetry. After the flight the first column opens the link; where you have chosen the link twice, the
  first of the two does. Two thin angles mark each place, unless you have switched them off. The pages only show, so
  they open while the model is armed too.
- In full screen two buttons stand at the top left. The first opens the quick menu. The second opens the
  suite's tool, which works only while the model is disarmed: while it is armed the button is grey and a press
  does nothing. A short press on RTN leaves full screen, or closes the page that is open. The keys can do the
  same, see *Keys* under *Settings*.
- A name too long for the header is left out; the arm state and the word at the right stay.
- A widget too small for the ring shows the battery as a figure over a bar, with the headspeed and the
  flight time beside it where they fit.

## Changes

- **0.1.0** First version.
