-- The theme's manifest for the suite: its name, the version of the suite's theme contract it needs,
-- and the file for each phase of a flight. Armed on the ground shows the flight screen already, since
-- the headspeed is what a pilot watches while the rotor spools up. There is no file for `armed` all the
-- same: the suite would load it in the pass that runs its own tasks of the arming, the dearest there is,
-- so preflight.lua draws that screen itself. Without an `offline` file the suite shows the screen after
-- the flight, which then says that the helicopter is gone.
return {
  name = "Round Instrument",
  contract = 1,
  preflight = "preflight.lua",
  inflight = "inflight.lua",
  postflight = "postflight.lua",
  configure = "configure.lua",
  fullscreen = "theme",
  -- Each id has to stand in configure.lua too; "keys" is the suite's own page.
  pages = {
    { id = "look", title = "@i18n(app.pages.settings_dashboard_settings.urban_page_look)@" },
    { id = "rows", title = "@i18n(app.pages.settings_dashboard_settings.urban_page_rows)@" },
    { id = "keys", title = "@i18n(app.pages.settings_dashboard_settings.urban_page_keys)@" },
  },
}
