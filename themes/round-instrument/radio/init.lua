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
  -- The pages in detail, drawn by the theme (pages.lua); loaded when one of them is opened.
  views = {
    { id = "detail_battery", module = "page_battery.lua" },
    { id = "detail_link", module = "page_link.lua" },
    { id = "detail_status", module = "page_status.lua" },
    { id = "detail_telemetry", module = "page_telemetry.lua" },
  },
  -- Each id has to stand in configure.lua too; "keys" is the suite's own page.
  pages = {
    { id = "look", title = "@i18n(app.pages.settings_dashboard_settings.urban_page_look)@" },
    { id = "rows", title = "@i18n(app.pages.settings_dashboard_settings.urban_page_rows)@" },
    { id = "keys", title = "@i18n(app.pages.settings_dashboard_settings.urban_page_keys)@" },
  },
}
