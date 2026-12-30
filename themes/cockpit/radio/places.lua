-- The values a pilot can put into the places of the screen, by the name that is stored: a short title,
-- the unit and where the reading comes from. The settings page (configure.lua) offers the same names.
--
--   field, sensor  a field of `state` that stands at 0 until it is read, and the sensor that tells a
--                  reading of 0 from none
--   field alone    a field where 0 is no reading
--   source         a reading of `state.derived`, nil where there is none
--   highest, of    the highest of this flight so far, and the sensor it is taken from
--   digits, point  for the rows with digits: how many, and how many of them behind the point. Without
--                  `digits` a value is for the small text only, as it can be longer than a row
--   decimals       decimals in the small text
--   record, tag    the flight's own figure of it, and whether that is the lowest or the highest
--   heat, metres   the figure follows the pilot's unit
--   longest        how long the figure can get in the small text, where that is not three digits
return {
  voltage = { title = "@i18n(app.pages.settings_audio_events.voltage_announce_pack):upper()@", unit = "V", digits = 4, point = 2, decimals = 1,
    field = "voltage", record = "minVoltage", tag = "min" },
  cell_voltage = { title = "@i18n(app.pages.settings_audio_events.voltage_announce_cell):upper()@", unit = "V", digits = 4, point = 2, decimals = 2,
    tag = "min" },
  bec_voltage = { title = "@i18n(app.pages.setup_blackbox.log_bec)@", unit = "V", digits = 4, point = 2, decimals = 1, field = "bec_voltage",
    record = "minBecVoltage", tag = "min" },
  bec_current = { title = "@i18n(theme.bec_current)@", unit = "A", digits = 3, point = 1, decimals = 1, source = "Ibec" },
  bec_temp = { title = "@i18n(theme.bec_temp)@", heat = true, digits = 3, source = "Tbec" },
  current = { title = "@i18n(theme.current)@", unit = "A", digits = 3, field = "current", sensor = "Curr", record = "maxCurrent", tag = "max" },
  max_current = { title = "@i18n(theme.max)@", unit = "A", highest = "maxCurrent", of = "Curr", record = "maxCurrent" },
  watts = { title = "@i18n(theme.watts)@", unit = "W", longest = "88888", field = "watts", sensor = "Curr", record = "maxWatts", tag = "max" },
  esc_temp = { title = "@i18n(theme.esc)@", heat = true, digits = 3, source = "temp_esc", record = "maxEscTemp", tag = "max" },
  esc_load = { title = "@i18n(theme.esc_load)@", unit = "%", digits = 3, source = "esc_load" },
  mcu_temp = { title = "@i18n(theme.fc)@", heat = true, digits = 3, source = "temp_mcu", record = "maxMcuTemp", tag = "max" },
  altitude = { title = "@i18n(theme.altitude)@", metres = true, digits = 4, longest = "8888", field = "altitude", sensor = "Alt", record = "maxAltitude", tag = "max" },
  tail_speed = { title = "@i18n(theme.tail)@", unit = "rpm", longest = "88888", source = "Tspd" },
  link = { title = "@i18n(theme.link)@", unit = "%", digits = 3, record = "minLq", tag = "min" },
  rssi = { title = "@i18n(app.pages.setup_blackbox.log_rssi)@", unit = "dBm", digits = 4, longest = "-888", source = "1RSS" },
  rsnr = { title = "@i18n(theme.snr)@", unit = "dB", digits = 3, source = "RSNR" },
  tq = { title = "@i18n(widgets.dashboard.fields.tq_title)@", unit = "%", digits = 3, source = "TQly" },
  tx_power = { title = "@i18n(theme.power)@", unit = "mW", digits = 4, longest = "8888", source = "TPWR" },
  -- Texts, for the small places.
  model = { title = "@i18n(theme.model)@", text = true },
  flights = { title = "@i18n(theme.flights)@", text = true },
  total = { title = "@i18n(theme.total)@", text = true, unit = "h" },
  battery_profile = { title = "@i18n(theme.battery_profile)@", text = true },
}
