-- The values a pilot can put under the ring, by the name that is stored: title, unit and where the
-- reading comes from. The settings page (configure.lua) offers the same names.
--
--   field, sensor  a field of `state` that stands at 0 until it is read, and the sensor that tells a
--                  reading of 0 from none
--   field alone    a field where 0 is no reading
--   source         a reading of `state.derived`, nil where there is none
--   heat, metres   the figure follows the pilot's unit
--   ground         only what values.lua puts there on the ground, not to be chosen
--   longest        how long the figure can get, where four digits are not enough
return {
  voltage = { title = "@i18n(app.pages.settings_audio_events.voltage_announce_pack):upper()@", unit = "V", digits = 1,
    field = "voltage" },
  cell_voltage = { title = "@i18n(widgets.dashboard.fields.cell_voltage_title)@", unit = "V" },
  current = { title = "@i18n(widgets.dashboard.fields.current_title)@", unit = "A", field = "current", sensor = "Curr" },
  watts = { title = "@i18n(widgets.dashboard.fields.watts_title)@", unit = "W", field = "watts", sensor = "Curr", longest = "88888" },
  esc_temp = { title = "@i18n(widgets.dashboard.fields.esc_temp_title)@", heat = true, source = "temp_esc" },
  mcu_temp = { title = "@i18n(widgets.dashboard.fields.mcu_temp_title)@", heat = true, source = "temp_mcu" },
  bec_voltage = { title = "@i18n(app.pages.setup_blackbox.log_bec)@", unit = "V", digits = 1, field = "bec_voltage" },
  bec_current = { title = "@i18n(widgets.dashboard.fields.bec_current_title)@", unit = "A", digits = 1, source = "Ibec" },
  bec_temp = { title = "@i18n(widgets.dashboard.fields.bec_temp_title)@", heat = true, source = "Tbec" },
  throttle = { title = "@i18n(widgets.dashboard.fields.throttle_title)@", unit = "%", field = "throttlePercent", sensor = "Thr%" },
  tail_speed = { title = "@i18n(widgets.dashboard.fields.tail_speed_title)@", unit = "rpm", source = "Tspd" },
  altitude = { title = "@i18n(widgets.dashboard.fields.altitude_title)@", metres = true, field = "altitude", sensor = "Alt" },
  link = { title = "@i18n(theme.link)@" },
  rssi = { title = "@i18n(app.pages.setup_blackbox.log_rssi)@", unit = "dBm", source = "1RSS" },
  tx_power = { title = "@i18n(theme.power)@", unit = "mW", source = "TPWR" },
  tq = { title = "@i18n(widgets.dashboard.fields.tq_title)@", unit = "%", source = "TQly" },
  rsnr = { title = "@i18n(widgets.dashboard.fields.rsnr_title)@", unit = "dB", source = "RSNR" },
  esc_load = { title = "@i18n(widgets.dashboard.fields.esc_load_title)@", unit = "%", source = "esc_load" },
  -- Not offered: what takes a place on the ground (values.lua).
  profile = { ground = true, title = "@i18n(widgets.dashboard.profile)@", unit = "" },
  flights = { ground = true, title = "@i18n(theme.flights)@", unit = "" },
}
