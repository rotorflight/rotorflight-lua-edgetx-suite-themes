-- The manifest for the suite. Preflight and inflight share one file: the screen does not change shape at spool-up. `inflightStays`
-- says so, and no `armed` module is named, so nothing is loaded when the model is armed or the flight begins.
return {
  name = "Urban",
  contract = 2,
  preflight = "flight.lua",
  inflight = "flight.lua",
  inflightStays = true,
  postflight = "postflight.lua",
  configure = "configure.lua",
  fullscreen = "theme",
  -- No close control: a long press on RTN leaves full screen.
  fullscreenExit = "longRtn",
  -- The four pages are the theme's own under the suite's names. The link page also shows in the widget while the pilot's switch is
  -- held; 0 is no switch.
  views = {
    { id = "urban_menu", module = "toolsview.lua" },
    { id = "detail_battery", module = "battview.lua" },
    { id = "detail_status", module = "statusview.lua" },
    { id = "detail_telemetry", module = "telemview.lua" },
    { id = "detail_link", module = "linkview.lua", where = "both",
      openWhen = { switch = { pref = "link_switch", default = 0 } } },
  },
  -- Each id has to stand in configure.lua too.
  pages = {
    { id = "look",   title = "@i18n(theme.page_look)@",   icon = "icons/look.png" },
    { id = "rows",   title = "@i18n(theme.page_rows)@",   icon = "icons/rows.png" },
    { id = "topbar", title = "@i18n(theme.page_topbar)@", icon = "icons/topbar.png" },
    { id = "keys",   title = "@i18n(theme.page_keys)@",   icon = "icons/keys.png" },
    { id = "telemetry", title = "@i18n(theme.page_telemetry)@", icon = "icons/telemetry.png" },
  },
}
