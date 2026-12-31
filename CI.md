# CI checks

Every pull request runs two jobs, and **both are required**: a merge needs both green. Both also
run on every push to the default branch and once a day. Neither uses a path filter: a pull request that changes
no theme still runs both jobs, and each says so and passes, because a required check that never
reports would block the merge. A pull request that changes `tools/` or `.github/` changes the
checks themselves, so the second job then checks every theme (with none yet, a fixture: see
below) before the change can merge.

Both jobs run on `pull_request` with read-only permissions. The second runs Lua from the pull
request, so it never runs with a token that can write.

## Job 1: theme rules (`lint`)

`python3 tools/lint_themes.py --suite edgetx --base origin/master`

It reads every theme folder and fails on:

| Check | Rule |
| --- | --- |
| Manifest | `theme.json` present and valid; every required field with the right type and form; `id` equal to the folder name; ids unique; `about` and `changes`, where a theme has them, within their limits, and `changes` from the current version down ([THEME_JSON.md](THEME_JSON.md)) |
| Folder | nothing besides `theme.json`, `README.md`, `radio/`, `screenshots/`, `i18n/` |
| Name | `name` in `radio/init.lua` equal to `name` in `theme.json` |
| Lua | every `.lua` in `radio/` accepted by `luac5.3 -p`; no compiled chunks; no string naming the suite's shipped-theme folder (`dashboard/themes/`), which a theme running from the user folder cannot reach |
| Contract | every name a file takes from the radio's Lua is on the list in [CONTRIBUTING.md](CONTRIBUTING.md#what-the-theme-must-do), read from the compiler's listing (`luac5.3 -l -l -p`), not from the text of the source; no global is set; `suite` keeps its name, is used only by names the contract has, `suite.log` only where `contract` is 2 or higher or the theme asks for `suite.contract` somewhere, and `suite.load` names a file in `radio/` as a plain string |
| Contract version | `contract` in `theme.json` and in `radio/init.lua` the same whole number; at each tested suite release (job 2) not above the version that release keeps |
| Markers | every translation marker is one of the two accepted forms, `@i18n(<key>)@` or `@i18n(<key>):upper()@`, inside one double-quoted string; not in a comment, not right after a backslash, `\z` or an escape of one or two digits; two in a row have an `@` each (`...)@@i18n(...`) |
| Own texts | `i18n/<language>.json`: valid, no key twice; `en.json` with exactly the `theme.` keys the code uses; no key in another language that English lacks; every key in each language of `languages`; the same `%` sequences in every language |
| Text | no plain string written straight into a `title`, `subtitle`, `label` or `text` field outside `configure.lua` (whose labels are keys by the suite's contract); a unit such as `V` or `mAh` is no text; text a theme draws by other routes is the review's to check |
| Page | `README.md` present, showing the three phase screenshots, with the line *Not continuously tested by the Rotorflight team.*, or *Maintained by Rotorflight.* for a theme in `maintained.json`, and the line *No release of the suite has what this theme needs yet.* if and only if `suite.tested` is `["master"]`; its first paragraph is `about` and what stands under `## Changes` is `changes`, for a theme that has them |
| Marked themes | `maintained.json` is a sorted list of ids, none twice, each with a folder under `themes/`; a pull request that changes it changes nothing else of a theme but its `README.md` |
| Screenshots | `preflight.png`, `inflight.png` and `postflight.png` in `screenshots/`, the three of one size; every PNG there exactly the pixel size of a declared resolution, named in lower case, at most 300 KB |
| Files | `radio/` holds `.lua` and `.png` files only, at most 400, names in printable ASCII, no file or folder called `installed.json` or `.DS_Store`, beginning with `._` or ending with `.crswap`: the updater leaves such a theme out |
| Size | `radio/` at most 1000 KB; no picture larger than the largest declared screen |
| Version | when `radio/` or `i18n/` changed against the base branch, `version` went up |

**What the list cannot show.** The check sees what a theme takes from the radio, not what it reads
from the tables the suite hands it. Of these only `state.<name>` is compared with the suite's page on
the contract, at each tested release (job 2). A field of `ctx`, a field inside another one
(`state.flight.<name>`), `state["<name>"]`, or `state` under another name passes; the review looks for it.

`init.lua` is read as text, never run: some themes load suite modules from it, so it cannot run
outside the suite. The job also runs `--self-test`, which builds a valid theme and one broken copy
per rule (all but the Lua syntax itself), and fails unless the valid one passes and every broken one is refused with its own
message. Without `luac5.3` the check fails rather than skipping the syntax check.

## Job 2: the suite's own checks (`suite-checks`)

For every theme the pull request adds or changes (on a push: every theme), the job checks out the
suite and runs the suite's own tools on the theme. Nothing of the suite is changed in this
repository.

The job is `python3 tools/suite_checks.py --suite edgetx --base origin/master`.

**Which suite release.** `suite.tested` names the suite's release tags in full
(`snapshot/0.4.0`); a tag the suite's repository does not have fails the job. The suite is checked
out **at that tag**:

- at **every** listed release, the translation keys and the languages:
  `lint_themes.py --suite-root <checkout>` looks every marker key of the suite's up in the English table with the
  suite's own resolver code and fails on every key that is not there, and on every language in
  `languages` whose table lacks a key (the suite falls back to English for it). It also fails on a
  field `state.<name>` the suite's page on the theme contract does not describe at that release;
- at the **newest** listed release, the theme as it is installed: its texts are put in with
  `tools/fill_texts.py`, for every language in `languages`, and every file has to compile. A language that fails
  there is red and does not stop the others; without an English copy that compiles, what follows is not run. The theme
  rules and the instruction cost below run on the English copy. A theme that the rules refuse at a listed
release is not copied and not run.

**A theme on the suite's master.** While no release has the version of the theme contract a theme needs, its
`suite.tested` is `["master"]` ([CONTRIBUTING.md](CONTRIBUTING.md#tested-suite-release)). The job then
reads the version of the contract in every release. If one has the theme's version or a later one, the job is red and
names that release, which belongs in `suite.tested` instead. If none has it, the suite is checked out at the `master` of
its own repository as it is at that moment, and what this page says of a tested release holds for it. The log names the commit.
That master moves, so such a theme can turn red without a change here, and with it a pull request that changes the checks, since
that runs every theme. Both jobs therefore also run once a day over every theme.
When a daily run fails, GitHub tells the person who last changed its time in `checks.yml`; no issue is opened.

A tag does not move, so for a theme that lists releases the result of a pull request depends only on that pull request. A new
suite release turns none of these red by itself: a theme is checked against a new version only when a
pull request adds that version to its `suite.tested`, and if the check fails there, that pull
request does not merge until the theme is fixed or the version is left out. An open pull request
that changes only themes which list releases is not affected by a suite release.

| | |
| --- | --- |
| Theme rules | from the suite's root, `lua5.3 bin/themes/validate.lua <path to radio/> --size <WxH>` for every declared resolution. It checks the `views` a theme registers, and for a theme that takes full screen (`fullscreen = "theme"`) it builds every phase module and checks its fullscreen duties. A theme that does not take full screen has only its views checked here. |
| Instruction cost | the theme is copied into the checkout's shipped-theme folder as `under-test` (in the CI run only) and `tools/measure_theme.lua` runs the suite's `bin/accounting/measure.lua` in report mode, once per declared resolution. That row measures what the suite measures for its own themes: the theme selected for the preflight phase, its worst pass plus one full sweep. The job fails when the run does not finish, when the theme's preflight module did not run to the end and return a theme (the widget shows *Default* in place of a theme it cannot load, and the row would then be Default's), and when the `theme.under-test` row is missing or above 16 200. (`--check` cannot be used as it is, because it fails on any theme without a row in `budgets.lua`.) |

A tool the tagged suite does not have yet is not run, and the job says so in its log; every
published suite release from `snapshot/0.2.0` on has both.

The instruction tool measures shipped themes only, which is why the theme is copied in. The copy
is loaded from the shipped-theme folder, while a theme from this repository loads its own helper
files from the user theme folder. The measurement answers user-folder paths from a card
of its own in the temp directory, which it empties when it starts, so `tools/measure_theme.lua`
puts the theme onto that card as well, from the first time the card is emptied to the second.

`tools/measure_theme.lua` changes two things in the run and nothing else, and says so here
because `measure.lua` itself is not written for them:

- **The screen size.** `measure.lua` measures in one widget zone, 800x458, the zone of an
  800x480 radio. For 800x480 that zone is kept, so the theme's row compares with the suite's own
  rows. For a smaller screen the scene that measures this theme runs in a zone of that screen's
  full size (480x320, 480x272), the largest zone a widget can have there. Every other scene keeps
  the suite's zone, because some of them check a layout made for it. The line that measures the
  themes is changed before the file is run, and when it is not found exactly once, or the theme's
  scene did not run at the size, the measurement stops and the job is red. The width of a letter
  stays that of the 800x480 screen in the suite's stand-in for the radio.
  A parameter for the size in `measure.lua` itself would be the better instrument, and is a
  possible later change to the suite.
- **Whether the theme loaded.** It records that the theme's preflight module ran to the end and
  returned a table, and prints the answer with the completion line below.

The measurement runs the theme's code in the same Lua process as the tool. The job therefore
takes only a run that finished: `tools/measure_theme.lua` prints a completion line with a token
the theme cannot read once the tool has returned, and output without it is red. That guards
against mistakes and against a theme that ends the run early; it is not a defence against a
contributor who sets out to deceive the check, which the review is for.

## A change to the checks

A pull request that changes `tools/` or `.github/` runs the second job over every theme in the
repository. While the repository has no theme yet, the job builds a fixture (with blank screenshots):
`template/my-theme`, where the newest suite release has the theme contract, or the suite's shipped
`rfstatus` theme where it has none, which is then let off the contract rule. It runs the suite checks on it, so a broken check shows before the merge rather than after it. The fixture
lives only in the CI run; it is never a theme of this repository and never offered to a pilot.

## One set of tools for two repositories

`tools/` also checks the themes for the Ethos suite, in a repository of their own; `--suite` names the one that is meant. A
change is made here first and copied there. `measure_theme.lua` is for EdgeTX, `measure_theme_ethos.lua` for Ethos.

## After a suite release

Planned: a scheduled run that checks every theme at a new
suite release, whatever its `suite.tested` says, and opens one issue naming the themes that fail and
their maintainers. That run will block nothing.
