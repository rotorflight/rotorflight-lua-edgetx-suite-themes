# Urban

Everything of a flight on one screen: the picture of your model with governor, throttle and profiles at the
left, a tall battery in the middle, five values of your choice at the right, link bars across the top and the
arm state at the foot. After the flight it shows a table with the lowest and the highest readings. In full
screen a press on the battery, the link, the values or the status opens a page with more. Light or dark. It is
the Urban theme that comes with the suite, as a theme of its own.

Not continuously tested by the Rotorflight team.

| Before the flight | In flight | After the flight |
| --- | --- | --- |
| ![Before the flight](screenshots/preflight.png) | ![In flight](screenshots/inflight.png) | ![After the flight](screenshots/postflight.png) |

## What it shows

| Screen | Readings |
| --- | --- |
| Before and in the flight | clock, link bars and the transmitter's battery at the top; model picture, flights, total flight time, governor, throttle, PID, rate and battery profile at the left; battery level, cells and capacity used in the middle; five values of your choice at the right; model name, arm state, transmitter power and skipped frames at the foot |
| After the flight | cell voltage, headspeed for each of three PID profiles, current, ESC temperature and BEC voltage, each now, at the lowest and at the highest; voltage sags with the lowest cell voltage; flight time, capacity used, lowest battery level; transmitter power, lowest link quality, highest temperature of the flight controller, skipped frames; model, flights, total flight time |

The screen does not change its shape when the model is armed or takes off.

- **The battery** fills from below, red at the red level and below, yellow at the yellow level and below, else green, or orange where the pack was not full when it was plugged in. Until the model has sent a battery level it is empty and says `--%`.
- **The link bars** are the link quality of the receiver (RQ) and of the transmitter (TQ) and the signal at each antenna of the receiver, the second one once it has been seen. They turn amber and red at the levels of your own announcements under *Settings* → *Audio* → *Events* → *Link*, whether those are switched on or not.
- **The status line** under the governor says the worst there is: the main pack lost while the flight controller still answers, what blocks arming, what the ESC reports, and else *No telemetry*, *Ready* or *Armed - OK*. A dash there means that the arm state or what blocks arming has not been read yet; one at the foot, and `-` at the throttle, that the arm state has not.
- **The foot** gives way to the reasons that block arming, one at a time, as long as there are any.
- The voltage of a cell is that of the pack divided by the number of its cells, not a measurement of each one. It turns red below the least pack voltage the suite works out for the model, the number of cells times the flight controller's minimum cell voltage.

### In full screen

A button at the top left opens the quick menu, the one beside it the suite's tool. Both also take a tap close beside them. The tool opens only while the model is disarmed, so its button is grey while it is armed. Five places open a page with more; the X at the upper right or a short press on RTN closes it. A long press on RTN leaves full screen.

| Press on | It opens |
| --- | --- |
| the battery | the battery: the voltage of a cell on a scale with the flight controller's minimum, warning and full voltage, the battery on its side, the profile with its cells and capacity and the picked pack, pack voltage, lowest cell voltage of the flight, reserve |
| the link bars | the link: quality and signal of both directions, signal-to-noise ratio, transmitter power, packet rate, lowest link quality of the flight |
| the five values | the telemetry: up to twelve readings of your choice, with the lowest and the highest of the flight where the suite keeps them; a plain telemetry sensor of the radio has those since the radio's telemetry was last reset |
| the governor or the status line | the status: arm state and what blocks arming, governor, throttle, ESC, and what happened last with its time |
| the three profiles | the battery profiles to choose from, while the model is disarmed, and the in-flight tuning where it is available |

On the screen after the flight only the two buttons take a press; a key can open the pages there too (*Keys* below).

## Settings

They are at *System* → *Settings* → *Dashboard* → *Settings* → *Urban*, on the pages *Look*, *Value Rows*, *Top Bar*, *Keys* and *Telemetry*.

| Setting | Range | Default | What it does |
| --- | --- | --- | --- |
| Colour scheme | Light, Dark | Light | The colours of this theme, whatever the suite's own scheme is. |
| Arm state colours | Green and red, Amber and grey | Green and red | The colours of armed and disarmed. With *Amber and grey* disarmed has the colour of the plain labels. |
| Frames on tap areas | On, Off | On | The radio's own frame around each place one can press in full screen. |
| Battery yellow at, Battery red at | As in the suite, 0 to 100 % | As in the suite | *As in the suite* takes the levels under *Settings* → *Dashboard* → *Theme*. Red never stands above yellow. |
| Row 1 to 5 | a value, or nothing | cell voltage, headspeed, current, ESC temperature, BEC voltage | The five values at the right. |
| Units beside the values | On, Off | Off | Off leaves the width to the figures. |
| Temperature colours | Off, Standard, Early | Off | Standard: ESC amber from 90 °C, red from 110 °C, flight controller from 75 °C and 90 °C. Early: 10 °C lower. |
| Clock | Time only, Date and time | Time only | The clock at the top. |
| RQ bar, TQ bar, RSSI bars, Transmitter battery, Status bar: TPWR | On, Off | On | Each of them on or off. TPWR is the one at the foot before and in the flight; the foot after the flight does not go by it. |
| Colour the bars | Always, Only on warning | Always | *Only on warning* leaves a good link in a neutral colour. |
| Link view switch | a switch position | none | Shows the link page while the switch is held there, in the widget as well. Closed with the X in full screen, it comes back when the switch is moved there anew. |
| Key PAGE >, PAGE <, MDL, SYS, TELE | Nothing, the pages of this theme, Quick menu, Main menu, Flight log, Exit full screen | Nothing | What a key does in full screen. It counts only for a key that stands on *Theme* at *System* → *Settings* → *Dashboard* → *Keys*; as the suite comes, that is MDL alone. |
| Tile 1 to 12 | a value, or nothing | voltage, cell voltage, current, capacity used, battery level, headspeed, ESC temperature, flight controller temperature, BEC voltage | The readings of the telemetry page. |

## Good to know

- **It looks and works like the Urban that comes with the suite, and takes its place.** Installed with the updater it is the one entry *Urban (installed)*, with everything you have set for Urban. Taken away with the updater, the one that came with the suite is back, with the same settings.
- **It needs the suite 0.4.1 or later.** With 0.4.0 it stands beside the shipped one as a second *Urban*, and its settings pages *Look* and *Keys* do not open.
- **To choose it:** *System* → *Settings* → *Dashboard* → *Theme*.
- **To install it:** with the Rotorflight updater, whose part for themes is a preview: [With the updater](../../README.md#with-the-updater).
- **On the card by hand:** the texts have to be put in first, then the theme goes into the folder `/SCRIPTS/RFSUITE/user/dashboard/urban/`. A card updated from an older suite may still use its old user folder. [By hand](../../README.md#by-hand) has the steps, and the start of that page says which folder counts. A copy put there by hand does not take the shipped one's place: it is an entry of its own, with settings of its own.
- **The picture** is the one the suite finds for your model: a file in `/IMAGES` named like the craft, or the picture set in the radio's model settings. Without one the Rotorflight logo stands there.
- A reading your helicopter does not send is shown as `-`; the battery level as `--%`, and the throttle beside the governor as `--` while the model is armed and `**` without a link. The cell voltage is `-` as well while the suite does not know how many cells the pack has.
- In the widget the link page shows the packet rate and the receiver's signal-to-noise ratio only while the five values have them, *Air Rate* and *RSNR*; in full screen it does whatever they are. Without an ExpressLRS module there is no packet rate, and rates of another modulation than LoRa, such as F1000, have no signal-to-noise ratio.
- **When the link is lost in flight** the suite shows its own waiting screen, as with its own themes.
- Temperatures and heights are shown in the units chosen under *Settings* → *Localization*.

## Changes

- **0.1.0** First version.
