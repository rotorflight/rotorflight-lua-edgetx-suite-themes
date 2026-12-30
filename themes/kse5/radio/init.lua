-- The theme's manifest for the suite: its name, the version of the suite's theme contract it needs, and the file
-- for each phase of a flight. There is no file for `armed` and `offline`: the suite shows the screen before and the
-- one after the flight then, and both say what is different.
return {
  name = "KSE5",
  contract = 1,
  preflight = "preflight.lua",
  inflight = "inflight.lua",
  postflight = "postflight.lua",
  configure = "configure.lua",
  fullscreen = "theme",
  -- The colours of the suite's four pages in detail, which the tiles open in full screen.
  look = "detail.lua",
  -- Each id has to stand in configure.lua too; "keys" is the suite's own page.
  pages = {
    { id = "look", title = "@i18n(app.pages.settings_dashboard_settings.urban_page_look)@" },
    { id = "keys", title = "@i18n(app.pages.settings_dashboard_settings.urban_page_keys)@" },
  },
}
