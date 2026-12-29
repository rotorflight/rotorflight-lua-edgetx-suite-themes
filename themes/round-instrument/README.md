# Round Instrument

A calm dashboard around one round battery gauge. In flight the headspeed stands on its left and the flight
time on its right, with readings of your choice below. The top right names the most urgent problem. Before and
in flight it says ALL OK, but only when battery, voltage and link have been read and are good. After the
flight the lowest and the highest readings stand beside the gauge. In full screen a press on the gauge, the
link or the readings opens a page with more. Dark for the evening, light for full sun.

Not continuously tested by the Rotorflight team.

| Before the flight | In flight | After the flight |
| --- | --- | --- |
| ![Before the flight](screenshots/preflight.png) | ![In flight](screenshots/inflight.png) | ![After the flight](screenshots/postflight.png) |

The pictures show full screen at 800x480 in the dark look. The two buttons at the top left and the thin angles
are there in full screen only.

**It needs suite release 0.4.0 or later.** An older release shows the *Default* theme in its place.

## What it shows

| Screen | Readings |
| --- | --- |
| Header | model name, arm state, the transmitter's own battery (*TX*, amber when it is low), the word at the top right |
| Before the flight | battery, voltage per cell, capacity used and the pack's capacity; pack voltage, battery profile in use and the name of the pack picked for this model; ready to arm, or what blocks arming; BEC voltage, current, ESC temperature, link quality |
| In flight | battery, voltage per cell, capacity used and the pack's capacity; headspeed and governor; flight time and profiles; pack voltage, current, ESC temperature, link quality |
| After the flight | lowest battery level, capacity used, flight time; lowest, highest and present cell voltage, headspeed, current, ESC temperature and BEC voltage; voltage sags with their lowest cell voltage; lowest link quality, highest MCU temperature, highest power, transmitter power, skipped frames, number of flights, total time, clock |

At 800x480 there is a second row of small values before and in flight: the profiles, the number of flights,
RSSI and transmitter power on the ground, BEC voltage and throttle in place of the first two in flight. That
is how the theme comes; the values under the ring can be chosen (see *Settings*). The flight screen appears as
soon as the model is armed.

### Four pages in full screen

Four places on the screen open a page with more on the subject, also while the model is armed. Two thin angles
mark each place, unless you have switched them off.

| Press on | Page | What it shows |
| --- | --- | --- |
| the ring | Battery | level, voltage per cell, capacity used; battery profile, pack, cells, pack voltage, lowest voltage per cell of the flight, the warning and the minimum voltage of a cell, the reserve |
| the link's value | ELRS | link quality in both directions, air rate, signal strengths, SNR, transmitter power, lowest link quality of the flight |
| the word at the top right, also while none stands there | Status | arm state, governor, throttle, the ESC's report; every reason that blocks arming, as far as there is room; the last events |
| the values under the ring | Telemetry | twelve readings, with the lowest and the highest of the flight where the suite records them |

| Battery | ELRS |
| --- | --- |
| ![The page on the battery](screenshots/page-battery.png) | ![The page on the link](screenshots/page-link.png) |

| Status | Telemetry |
| --- | --- |
| ![The page on the status](screenshots/page-status.png) | ![The page on the telemetry](screenshots/page-telemetry.png) |

After the flight the first column under the ring opens the page on the link. Where the link is chosen twice,
the first of the two does; where it is not chosen, or has not been read yet, its place opens the telemetry.
The box at the top right or a short press on RTN closes a page. A reading nobody has taken is a dash there or
is left out.

### After the flight

Beside the ring each reading stands as a pair, the lowest and the highest of the flight with a line between
them; a side without a figure is `--`. The small grey figure beside it is what the reading is now, or was
*last* once the helicopter no longer answers. Where there is little room the grey figure stands without its
word, or is left out. On a nitro there is no line of a flight battery; the voltage of the receiver pack stands
in the ring, or beside it where a battery level is reported. The headspeed has a pair for each of the PID
profiles 1 to 3 that was flown, and one for the whole flight where none was recorded; the grey figure stands
at the profile in use. The lowest current and the headspeed of a profile are taken while the rotor is under
power. *V SAGS* counts how often the pack fell to the flight controller's minimum cell voltage, the next time
once it has recovered by 0.05 V per cell; it is red with the lowest cell voltage reached, or 0. A pair the
flight has no figure for is left out; a small value below without one is `--`. The cell voltage is worked out
with the cells of the pack that was flown. All of it stands on one screen, so it can be read in the widget as
well, where nothing can be pressed.

### The word at the top right

Before and in flight the ring changes its colour at the two marks on it, the warning mark and the critical
one, and the word takes the battery up. The marks are the battery levels you have set for every theme under
*Settings* → *Dashboard* → *Theme*, 30 and 15 % as the suite comes. After the flight the ring has the colour
of the lowest level, and a low level is no matter for the word any more. The word names the worst there is; of
two equally bad the one that stands higher in this table:

| Word | When |
| --- | --- |
| NO MAIN POWER | The main pack is gone while the flight controller still answers. The battery's level and the voltage per cell of now are not shown then; what is still measured as pack voltage stands in red on the pages. |
| LAND NOW | Armed, and the battery is at the critical mark or below. |
| BATTERY | The battery is at the warning mark or below; on the ground at the critical mark too. |
| LOW VOLTAGE | The pack voltage for each cell is at the flight controller's minimum cell voltage or below. |
| LINK with its per cent, then ESC HOT | At the levels of your own announcements under *Settings* → *Audio* → *Events*, whether they are switched on or not. |
| The ESC's own report | The ESC reports a warning or a fault now. |
| PACK NOT FULL | Before the flight, where nothing above is to be said: the pack you plugged in was not full. |
| DISCONNECTED | After the flight: the helicopter no longer answers. The figures of the flight stay. |

**ALL OK is a promise.** It speaks for the battery level, the pack voltage and the link, for the ESC's
temperature where it is sent, and before the flight for arming; and it says that the ESC reports no warning
and no fault, as far as it reports any. It stands there only while each of them has been read and the last
reading is good. If the battery level, the voltage or the link has not been read, or cannot be judged, *ALL
OK* does not stand there; nor once a temperature or a report of the ESC that was there is missing. After the
flight it is not shown.

What it cannot know is how old a reading is. The suite can keep the last figure of a sensor that has stopped,
and hands it on without saying so.

## Settings

You find them under *System* → *Settings* → *Dashboard* → *Settings* → *Round Instrument*, on three pages. As
it comes the theme shows the design, so there is no need to open them.

| Setting | Range | Default | What it does |
| --- | --- | --- | --- |
| **Look:** Colour scheme | As the suite, Dark, Light | As the suite | The colours and the picture of the ring. *As the suite* follows *Settings* → *General* → *Appearance*. |
| Frames on tap areas | On, Off | On | Two thin angles at each place that opens a page in full screen. Off takes the angles away, not the presses. |
| **Value Rows:** Value 1 to 4 | the values below, or (off) | pack voltage, current, ESC temperature, link | The four values under the ring. |
| Small value 1 to 4 | the values below, or (off) | BEC voltage, throttle, RSSI, transmitter power | The second row, on the 800x480 screen only. |
| **Keys** | Nothing, Quick menu, Main menu, Flight log, Exit fullscreen | Nothing | What PAGE >, PAGE <, MDL, SYS and TELE do in full screen. It counts only for a key that is set to *Theme* under *Settings* → *Dashboard* → *Keys*; as the suite comes that is MDL alone. |

The values: voltage, cell voltage, current, power, throttle, ESC temperature, ESC load, MCU temperature, BEC
voltage, BEC current, BEC temperature, tail speed, altitude, link quality, RSSI, transmitter power, TQ (the
link quality at the transmitter), RSNR.

A place shows the same value before and in flight, with two exceptions on the ground. The pack voltage stands
large on the left there, so its place shows the BEC voltage, and a second BEC voltage gives way to the
profiles; and the throttle gives way to the number of flights. The screen after the flight is the same for
everybody; only the altitude takes the place of the highest power where it has been chosen and recorded.

## Good to know

- Under the ring a reading your helicopter does not send leaves its place empty. One that stops is shown as
  `--`, or keeps its last figure where the suite does.
- Without a battery level, on a nitro for example, the ring stays empty and the pack voltage stands in it.
- The voltage per cell is the pack voltage divided by the number of cells. No cell is measured on its own, so a
  single weak one does not show.
- A receiver that reports its link as a signal strength in dBm never gets ALL OK, since there is no level to
  judge it by.
- While the link is gone in flight the suite shows its own waiting screen in place of this theme.
- Right after a new connection the suite still holds the last voltage and link quality of the one before until
  new ones arrive. So *ALL OK* waits until the link has been up for 5 seconds; where a new reading takes
  longer, it can stand on the old one. A headspeed or a current of the helicopter before stays as long as the
  new one sends none.
- Temperatures and the altitude are shown in the units chosen under *Settings* → *Localization*.
- In full screen two buttons stand at the top left. The first opens the quick menu. The second opens the
  suite's tool, which works only while the model is disarmed: while it is armed the button is grey and a press
  does nothing. A short press on RTN leaves full screen, or closes the page that is open.
- A press can be lost where the screen is built anew in just that moment, for example as a reason that blocks
  arming comes or goes. Press again then.
- A name too long for the header is left out; the arm state and the word at the right stay.
- A widget too small for the ring shows the battery as a figure over a bar, with the headspeed and the flight
  time beside it where they fit, or what is wrong in their place.

## Changes

- **0.1.1** The throttle shows at 0 % too.
- **0.1.0** First version.
