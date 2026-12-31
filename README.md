# Rotorflight Lua Suite for EdgeTX: dashboard themes

Dashboard themes for the [Rotorflight Lua Suite for EdgeTX](https://github.com/rotorflight/rotorflight-lua-edgetx-suite)
that are **not shipped with the suite**. Each theme lives in its own folder under `themes/`, has
a named maintainer, says which suite releases it was tested with, and comes with screenshots of
its three flight phases.

A dashboard theme draws the suite's dashboard. It is not one of EdgeTX's own colour themes, which
set the colours of the radio's menus and live in `/THEMES` on the card.

| | |
| --- | --- |
| Suite | `rotorflight/rotorflight-lua-edgetx-suite` |
| Theme folder on the radio | `/SCRIPTS/RFSUITE/user/dashboard/<id>/` |
| Screen sizes | 800x480, 480x320, 480x272 |
| Language tables | the suite's `src/rfsuite/i18n/<language>.lua` |
| Theme contract | the suite's `docs/developer/dashboard-themes.md` and `docs/dashboard/user-themes.md` |

A card updated from an older suite keeps using `/SCRIPTS/TOOLS/rfsuite.user/` as the user folder
until the suite has copied your data into `/SCRIPTS/RFSUITE/user/`. That happens on its own after
the update, and the new folder is used from the next start after the copy has finished. If
`/SCRIPTS/TOOLS/rfsuite.user/` exists and `/SCRIPTS/RFSUITE/user/moved.txt` does not, put themes
into the old folder.

**Themes here need suite release `snapshot/0.4.0` or a later one.** It is the first release with the
part of the theme contract that they are built on, the `suite` argument a theme's files are run with.
On an older suite a theme that uses it does not run, and the *Default* theme stands in its place.
A theme that needs more than any release has says so on its page. It needs the suite's current development state, and
cannot be installed with the updater yet.

**Themes here are not continuously tested by the Rotorflight team, unless they are marked as
maintained by Rotorflight** (`maintained.json`).

## Installing a theme

### With the updater

The [Rotorflight updater](https://github.com/rotorflight/radio-updater) installs, updates and removes
themes from this repository, from its version 0.3.0 on, on the web page and in the desktop app. It is a
preview and switched off at first: on the EdgeTX tab, open *Experimental* at the end of the page and
tick *Dashboard themes (preview)*. *Choose themes* then lists the themes; a press on one shows its
screenshots, screen sizes and tested suite releases, and the button to install it. After that, choose it on
the radio at *System* → *Settings* → *Dashboard* → *Theme*.

A theme comes in the language of the suite on the card, and in English where a text is missing. It needs
a published release of the suite on the card that is new enough for the theme. The list is made anew once a day, so a theme that has just
been added here can be missing until the next day.

### By hand

1. Download this repository (*Code* → *Download ZIP*) or the single theme folder.
2. Pick the theme under `themes/<id>/`. Check `theme.json`: the theme should list your screen
   size under `resolutions` and your suite release under `suite.tested`. `master` there stands for the suite's development state:
   no release has what the theme needs yet.
3. Replace the theme's translation markers with text (see below).
4. Copy the **contents of that copy of `radio/`** onto the radio into a new folder named exactly
   `<id>` inside the user theme folder from the table above, for example
   `/SCRIPTS/RFSUITE/user/dashboard/<id>/init.lua`. The suite stores the theme under its folder
   name.
5. On the radio, choose the theme at *System* → *Settings* → *Dashboard* → *Theme*.

**Every text in a theme is a translation marker** such as `"@i18n(<key>)@"`, which names a text
in the suite's language tables or, with `theme.` in front of the key, in the theme's `i18n/` folder. The suite does not replace the markers of a user theme on the
radio; the updater does it while it installs. Copied by hand as it is, a theme shows the markers as they are, for example
`@i18n(widgets.dashboard.fields.current_title)@` where a title should be. So before copying,
let `tools/fill_texts.py` make a copy of `radio/` with the texts put in, as
[CONTRIBUTING.md](CONTRIBUTING.md) describes for testing. That gives the theme in English, or with
`--language` in another language the theme has.

Do not copy `screenshots/`, `i18n/` or `theme.json` to the radio. They are for this repository and the
updater, and the radio does not need them.

If a theme cannot be loaded, the dashboard shows the suite's *Default* theme in its place. Your choice stays
stored, so the theme is back once its folder is. A theme copied onto the card while the suite's tool is open
stands in the theme selector after the tool has been closed and opened again.

## Support

**A theme belongs to its maintainer.** The maintainer named in the theme's `theme.json` answers
questions, fixes problems and decides on changes. Open an issue in this repository and mention
the maintainer.

The suite's team reviews what is added here (see [CONTRIBUTING.md](CONTRIBUTING.md)), but it does
not support third-party themes. Please do not open issues about a theme from this repository on
the suite's tracker. If you think the suite itself is at fault, first check whether the problem
also happens with the shipped *Default* theme.

A theme names the version of the suite's theme contract it needs, and the suite releases it was tested
with. A suite that keeps an older version of the contract cannot run it. On a release it was not tested
with it may work, but its maintainer has not said that it was tried there.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for how to add or update a theme, `template/my-theme/` for a
complete example to start from,
[THEME_JSON.md](THEME_JSON.md) for the manifest and [CI.md](CI.md) for the checks a pull request
has to pass.

## Licence

Everything in this repository is released under the GNU General Public License, version 3
(`GPL-3.0-only`), the licence of the suite. The full text is in [LICENSE](LICENSE).
