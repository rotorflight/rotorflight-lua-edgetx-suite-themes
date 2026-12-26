#!/usr/bin/env python3
"""Makes a copy of a theme's radio/ folder with every text put in, for a radio or the simulator.

    python3 tools/fill_texts.py themes/foo --suite-root ../suite --out /tmp/foo
    python3 tools/fill_texts.py themes/foo --suite-root ../suite --out /tmp/foo --language de

A radio does not replace translation markers, so a theme copied to it as it is shows them. This puts
in the theme's own texts (i18n/<language>.json, else the English ones), then runs the suite's own
resolver for the rest, from a checkout of the suite at a release the theme is tested with. The theme
folder is left as it is.
"""

import argparse
import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import lint_themes as lint  # noqa: E402

OWN_RE = re.compile(r"@i18n\(\s*" + re.escape(lint.OWN_PREFIX) + r"([a-z0-9_]+)\s*\)(:upper\(\))?@")


def lua_text(text, upper):
    """`text` as it stands inside a double-quoted Lua string."""
    if upper:
        text = text.upper()
    return text.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n")


def fill(source, english, table, missing):
    """The Lua source with the theme's own texts put in; a key without a text goes into `missing`."""
    def one(m):
        text = table.get(m.group(1), english.get(m.group(1)))
        if text is None:
            missing.add(m.group(1))
            return m.group(0)
        return lua_text(text, bool(m.group(2)))
    return OWN_RE.sub(one, source)


def self_test():
    english, table = {"a": 'x "y" \\ 1\n2', "b": "left"}, {"b": "\u00fcbrig gro\u00df"}
    missing = set()
    got = fill('"@i18n(theme.a)@|@i18n(theme.b):upper()@|@i18n(theme.c)@|@i18n(widgets.b)@"', english, table, missing)
    want = '"x \\"y\\" \\\\ 1\\n2|\u00dcBRIG GROSS|@i18n(theme.c)@|@i18n(widgets.b)@"'
    ok = got == want and missing == {"c"}
    print("self-test: " + ("ok" if ok else f"FAIL, got {got!r}, missing {missing}"))
    return ok


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("theme", nargs="?", help="the theme's folder")
    ap.add_argument("--suite-root", help="a checkout of the suite, for the texts the theme takes from it")
    ap.add_argument("--language", default="en")
    ap.add_argument("--out", help="the folder to make; it must not exist yet")
    ap.add_argument("--self-test", action="store_true")
    a = ap.parse_args()
    if a.self_test:
        return 0 if self_test() else 1
    if not (a.theme and a.suite_root and a.out):
        ap.error("the theme's folder, --suite-root and --out are required")
    if os.path.exists(a.out):
        ap.error(f"{a.out} exists already")
    table = os.path.join(a.suite_root, *lint.language_table("edgetx", a.language).split("/"))
    if not os.path.isfile(table):
        ap.error(f"the suite has no table for {a.language!r}: {table}")
    tables, problems = lint.own_texts(a.theme)
    if problems:
        print("\n".join("RED  " + p for p in problems))
        return 1
    shutil.copytree(os.path.join(a.theme, "radio"), a.out)
    missing = set()
    for base, _, files in os.walk(a.out):
        for name in files:
            if name.lower().endswith(".lua"):
                path = os.path.join(base, name)
                with open(path, encoding="utf-8", newline="") as f:
                    source = f.read()
                with open(path, "w", encoding="utf-8", newline="") as f:
                    f.write(fill(source, tables.get("en", {}), tables.get(a.language, {}), missing))
    if missing:
        print("RED  not in i18n/en.json: " + ", ".join(sorted(missing)))
        return 1
    resolver = os.path.join(a.suite_root, ".vscode", "scripts", "resolve_i18n_tags.py")
    return subprocess.run([sys.executable, resolver, "--json", table, "--root", a.out]).returncode


if __name__ == "__main__":
    sys.exit(main())
