-- The theme's manifest for the suite: its name, the version of the suite's theme contract it needs,
-- and the file for each phase of a flight. The ground and the flight share one, which looks at the state for
-- the screen to draw, and `armed` is not named: the suite then has nothing to load in the very pass the model is
-- armed in, which has enough to do. It loads the file anew when the flight begins. Without an `offline` file the suite shows the screen after the flight,
-- which then says that the helicopter is gone.
return {
  name = "Cockpit",
  contract = 1,
  preflight = "preflight.lua",
  inflight = "preflight.lua",
  postflight = "postflight.lua",
  configure = "configure.lua",
  fullscreen = "theme",
  -- The flight screen shows a lost link itself, so the suite leaves it standing (screen.lua, `message`).
  linkLost = true,
  -- The figures of the last flight, a page of their own on the small screens.
  -- And the four pages in detail, drawn by the theme out of what the suite hands over for them.
  views = {
    { id = "flight", module = "flightview.lua" },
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
