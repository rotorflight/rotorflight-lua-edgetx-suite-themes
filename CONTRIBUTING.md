# Contributing a theme

Thank you for sharing a theme. Pilots install it with the [Rotorflight
updater](https://github.com/rotorflight/radio-updater), whose part for themes is a preview, or by hand
([README](README.md#installing-a-theme)).

The rules below are kept short on purpose. Each one exists
because a pilot installs your theme on a radio with little memory and a hard limit on how much
work a widget may do per frame.

The facts about the suite (paths, screen sizes, language tables, contract pages) are in the table
in [README.md](README.md).

## Layout

```
themes/<id>/
  theme.json            the manifest (THEME_JSON.md)
  README.md             the page that presents the theme: screenshots, what it shows, its settings
  radio/                exactly what goes onto the radio, nothing else
    init.lua
    preflight.lua
    inflight.lua
    postflight.lua
    ...                 further modules, configure.lua, icon.png, pictures
  screenshots/
    preflight.png
    inflight.png
    postflight.png
    ...                 further screenshots, optional
```

- `radio/` is copied into `<user theme folder>/<id>/` on the radio, with its translation markers
  replaced (see *Text a pilot reads*). Whatever it holds is installed, so keep it to what the
  theme needs at run time.
- `README.md` presents the theme, and every theme has the same page: the three phase screenshots, which
  readings each screen shows, the settings, what a pilot should know, the changes. Take the headings
  of the template.
- `i18n/` holds the theme's own texts, one file per language (see *Text a pilot reads*). It is not
  copied to the radio.
- Nothing outside `theme.json`, `README.md`, `radio/`, `i18n/` and `screenshots/` goes in the theme
  folder.
- `maintained.json` at the top of the repository lists the ids of the themes that are maintained by
  Rotorflight: the Rotorflight team maintains them and tests them with each suite release they list.
  Only the team changes it, in a pull request of its own that also changes the line on the
  theme's page to *Maintained by Rotorflight.*
- One theme per pull request. A theme's pull request touches only its own theme folder.

## Start from the template

`template/my-theme/` is a small complete theme to copy to `themes/<id>/`: the manifest with every
field, a page that presents the theme, the three phases of a flight with a file they share, and a
settings page with one option. To make it yours:

1. Rename the folder to your id, and set `id`, `name`, `description`, `about`, `maintainers` and
   `suite.tested` in `theme.json`. `snapshot/0.0.0` there stands for the release you tested with.
2. Set the same `name` in `radio/init.lua`, and change the phases to what you want to show.
3. Take the three screenshots into `screenshots/`. The template has none.
4. Fill in `README.md` (the line *Not continuously tested ...* stays as it is): what each screen shows, the settings, what a pilot should know. Its
   first paragraph is `about` and its list of changes `changes`, both word for word as in `theme.json` where that has them
   ([THEME_JSON.md](THEME_JSON.md#what-the-updater-tells-a-pilot)). It does not
   repeat what else `theme.json` says (maintainer, screen sizes, languages, tested releases).

## What the theme must do

- **Follow the suite's theme contract** (see the README's table). This repository adds no API of
  its own.
- **Use only what that contract describes.** The suite's other files are its own and change
  without notice.
- **Use only the names below.** The CI check reads from the Lua compiler what a file takes from the
  radio, and refuses every other name, however it is written. If your theme needs something that is
  not here or not in the contract, ask for it in the suite's repository. The full list is `ALLOWED` in
  `tools/lint_themes.py`.

  | What | Names |
  | --- | --- |
  | Lua | `assert`, `error`, `ipairs`, `next`, `pairs`, `pcall`, `select`, `tonumber`, `tostring`, `type`; the libraries `math`, `string`, `table` |
  | Colours and text | `lcd.RGB`, `lcd.sizeText`; the named colours (`WHITE`, `BLACK`, `RED`, ..., `COLOR_THEME_...`), font sizes (`SMLSIZE`, `MIDSIZE`, ...) and alignments (`LEFT`, `CENTER`, `RIGHT`, ...) |
  | Screen | `LCD_W`, `LCD_H` |
  | Time | `getTime` for something that moves or blinks, `getDateTime` for a clock |
  | Suite | `suite` and what a function is handed (`state`, `ctx`), by the contract; `rfsuite.batteryPick` |

  - A table is used as `lcd.RGB(...)`, not kept or handed on whole; `local floor = math.floor` is fine.
  - Readings come through the suite: name a sensor in the theme's `sources` instead of asking the
    radio with `getValue`.
  - A file starts with `local suite = ...` where it needs it, keeps that name, and loads the theme's
    own files by a plain name: `suite.load("tiles.lua")`.
  - Nothing here writes: not to the pilot's model, not to the flight controller, not to the card.
    What a press may change goes through the contract's `ctx.run`.
- **Lua source only, no compiled chunks.** The EdgeTX suite loads user themes as text only.
- **English code.** Identifiers and comments are written in English.
- **Every text a pilot reads is a translation marker** (see *Text a pilot reads*), so the theme
  can be shown in every language the suite has.
- **Work on every screen size it declares.** The suite does not stop a pilot from selecting a
  theme on a screen it was not made for. If a layout only works at one size, declare only that
  size.
- **Stay inside the instruction budget** (see *Instruction budget* below).
- **Load your own files with the loader the suite hands your theme**, `suite.load("file.lua")`. It
  knows the folder the theme is installed in, so no path is written into the theme.
- **No globals and no file writes.** The suite loads and saves the theme's settings for you; the
  contract says how a settings page gets and stores them.
- **Release what you load.** Pictures and modules that only one phase needs should be loaded by
  that phase, not kept for the whole session.

## Text a pilot reads

Every title, label and other text on screen is a **translation marker** that names a text in the
suite's language tables (the table in the README says where they are) or in the theme's own. The updater replaces every
marker with the text in the pilot's language while it installs the theme, so the theme reads in
the same language as the suite around it. Numbers and units (`"V"`, `"%"`) are not text in this
sense. A settings page (`configure.lua`) names its labels the same way.

- **Two forms, inside one double-quoted Lua string:** `"@i18n(<key>)@"`, and
  `"@i18n(<key>):upper()@"` for the text in capitals, for example
  `title = "@i18n(widgets.dashboard.fields.current_title)@"`. A marker may stand inside a longer
  string, not in a comment and not right behind a backslash, `\z` or a number escape of one or two digits. No other form is accepted. Capitals are made when the marker is replaced, which handles
  every language; Lua's `string.upper` on the radio does not (it leaves letters with accents or umlauts small).
- **Take the suite's texts where it has them.** A key such as `widgets.dashboard.voltage` names a
  text in the suite's tables. It must exist in the suite's English table at every release listed in
  `suite.tested`; CI checks this against each of them (see [CI.md](CI.md)).
- **Bring your own texts for the rest**, in `i18n/<language>.json` beside `radio/`, one file per
  language. The code names them with `theme.` in front: `"@i18n(theme.battery_tile)@"` is
  `battery_tile` in these files. A text never stands in the code itself, so a language can be added
  later by adding a file.

  ```json
  {
    "battery_tile": "Battery tile"
  }
  ```

  - `en.json` is required as soon as the theme has a text of its own, and holds every key the code
    uses and no other. Any other language is up to you.
  - A key is lower case letters, digits and `_`, at most 48 characters. A text is at most 200
    characters; `\n` is a line break.
  - Where a text goes through `string.format`, every language keeps its `%d` or `%.1f`, in the same
    order, and writes a per cent sign as `%%`. CI compares them. Such a text is not put in with
    `:upper()`, and does not use the form with a space, `% d`, which the check takes for plain text.
- **`languages` in `theme.json` lists the languages the theme is fully translated in**, always
  including `en`, so that a pilot and the updater know what there is. CI checks that every text, the
  suite's and your own, is there in each of them. A text that is missing in the pilot's language is
  shown in English. A language the suite does not have can only be listed by a theme that takes no
  text from the suite, and the updater offers a theme in the suite's languages.
- **A hand install shows the markers as they are**, because nothing replaces them on the way to the radio (see
  the README).
- **To test a theme and take its screenshots**, let this repository's tool make a copy of `radio/`
  with the texts put in. It needs a checkout of the suite at a tested release tag (or its `master`, see
  [Tested suite release](#tested-suite-release)):

  ```
  python3 tools/fill_texts.py themes/<id> --suite-root <suite checkout> --out <new folder>
  ```

  `--language de` gives another language. It names every key it cannot find. Install that copy on
  the radio or in the simulator.

## Instruction budget

A widget that takes too long per call is stopped by the radio. CI measures each theme with the
suite's own tool, at the newest release in `suite.tested`, wherever that release has the tool,
the way the suite measures its own themes: the theme in its preflight phase, at every screen size
the theme declares ([CI.md](CI.md)).

The tool is `bin/accounting/measure.lua`, and the theme's row (its worst pass plus one full
sweep) must stay at or below **16 200** instructions, the target the suite gives its own shipped
author themes. The other phases are not measured by CI: run the theme on a radio or in the
simulator through every phase, watch for the radio stopping the widget, and say in the pull
request which phases ran (the template asks). A phase you could not run is named there, and the
reviewer runs it before approving.

## Size

| What | Limit |
| --- | --- |
| `radio/` in total | 1000 KB |
| Files in `radio/` | 400, Lua source and PNG pictures only, names in printable ASCII, at most 200 characters with their folder; no file or folder called `installed.json` or `.DS_Store`, beginning with `._` or ending with `.crswap`, as the updater leaves such a theme out |
| One picture in `radio/` | PNG, no larger in either direction than the largest screen size the theme declares |
| One screenshot | 300 KB |

Every file in `radio/` goes to every radio the theme is installed on, including pictures made
for other screen sizes. Prefer one set of pictures that scales, or few small ones.

The updater counts these files with the texts of a language put in, and takes 1024 KB. A theme that is
larger than that in any one language of the suite is left out of its list for everybody. So a theme
close to the limit keeps its own texts short.

**What costs is not the card but the radio's memory, and there the size of the file says nothing.**
EdgeTX unpacks a picture when it is drawn. While it does so it needs at least 7 bytes for each pixel, and
then it keeps 3; without an alpha channel it is 6 and 2. It keeps up to eight pictures, the suite's among
them, also ones that are no longer on screen; with more than eight in turn it can have to unpack them
from the card again and again. A picture of 800x480 with an alpha channel takes about 2.7 MB for a
moment and then 1.15 MB, however small its PNG is. So:

- few large pictures on one screen, and few different ones in a flight;
- no picture larger than it is drawn: a scaled one costs its full size;
- a ground in one colour is a rectangle, not a picture.

These figures are read from the source of EdgeTX 2.12.6, not measured on a radio.

## Screenshots

Every theme has screenshots, so a pilot can see it before installing it, in this repository and
in the updater.

- **Three are required**, one per phase: `screenshots/preflight.png`, `screenshots/inflight.png`
  and `screenshots/postflight.png`.
- **One screen size**, any of those the theme declares. Each screenshot is exactly that screen's
  pixel size (an 800x480 radio gives an 800x480 picture): the whole screen, uncropped and
  unscaled.
- **More are welcome** (other sizes, the settings page), as further PNG files in `screenshots/`
  named in lower case letters, digits and `-`, each the size of a declared screen.
- Taken with the radio's own screenshot function or the radio system's simulator, with the suite
  connected to a flight controller or showing realistic values. Say in the pull request which
  one you used.
- The radio and the suite set to English, with the theme's markers replaced by the English texts
  (`tools/fill_texts.py`, see *Text a pilot reads*), so no marker shows in a screenshot.
- At most 300 KB each.

When a change under `radio/` changes what a screen looks like, update its screenshot in the
same pull request.

## Tested suite release

`suite.tested` lists the published suite releases this exact version of the theme was run on,
by their full release tag (`snapshot/0.4.0`). Add a release only after you
have run the theme on it, on a radio or in the simulator. When a new suite release comes out, a
pull request that only adds the new tag is welcome; CI then runs the suite's checks at that
release.

**While no release has the version of the theme contract your theme needs, or a later one**, write `["master"]`, and nothing beside it: you
have run the theme on the suite's current `master`. Name the commit in the pull request, and put this line on the theme's page:

```
No release of the suite has what this theme needs yet.
```

CI checks such a theme on the suite's master as it is at each run, so a change of the suite can turn it red. Once a release has
that version of the contract, CI asks for the release: run the theme on it, name it in place of `master` and take the line
away. On a published release the updater does not offer a theme that names `master`. An update of a theme that pilots already
install from there therefore waits for the release, or they can no longer install the theme. What this page says of a tested
release holds for the master then.

## Licence

By contributing you release your theme under the GNU General Public License, version 3
(`GPL-3.0-only`), the licence of this repository and of the suite. Pictures, fonts and logos in
your theme must be your own work or licensed for redistribution under compatible terms. A
manufacturer's or club's logo needs that owner's permission; say in the pull request that you
have it.

## Pull requests and review

1. Fork, add or change `themes/<id>/`, open a pull request. The template lists what to check.
2. Both CI jobs must pass: the theme rules and the suite's own checks ([CI.md](CI.md)).
3. A maintainer of this repository reviews and merges. A merge needs both CI jobs green and one
   approving review.
4. **Everybody named in `maintainers` agrees in the pull request**, by being its author or with
   a review or a comment. That holds for a new theme and for a change to the list.
5. **A change to an existing theme needs its maintainer's approval**, unless the maintainer is
   the author of the change. The maintainer approves with a review or a comment on the pull
   request, and the repository maintainer who merges checks that it is there. If the theme's
   maintainer does not answer within 30 days, the repository's maintainers may decide.

Every change under `radio/` or `i18n/` raises `version` in `theme.json`. The updater uses it to offer an
update. A theme with `changes` says there what is new in that version; the updater shows it with the update.

A change to the rules, the checks or `tools/` is a pull request of its own, without a theme in
it.

## Handing a theme over

A maintainer can hand a theme over with a pull request that changes `maintainers` in
`theme.json`. The new maintainer confirms by approving or commenting on that pull request.

## After a suite release

The updater says of a theme whose `suite.tested` lists only releases newer than the one on the card that it is not tested
with it. A new release blocks no theme that lists releases; one that names `master` has to name a release instead once one has
the contract it needs ([Tested suite release](#tested-suite-release)). A run that checks every theme here against a new suite release and
opens one issue for the themes that fail is planned.

## When a theme is retired

A theme is marked `"status": "unmaintained"` by the repository's maintainers when an issue about
it, the release check's issue included, has had no answer from its maintainer for 60 days. A
theme that supports only older suite releases on purpose is not unmaintained.

The updater shows an unmaintained theme with a warning. Anybody may then take it over (see
above) and bring it back to `active`. A theme that has been unmaintained, and fails the checks
at the newest suite release, for six months is removed from this repository. It remains in the
history, and radios that already have it keep it; the updater still lists it there as removed
from the repository and can remove it from the card.
