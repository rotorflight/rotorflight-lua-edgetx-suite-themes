-- The readings a row of the flight screen and a tile of the telemetry page can show, from one list, so that both name a reading alike
-- and format it the same way. Called with the helpers it draws with (their colours are taken from there on every frame) and
-- `setting(state, key)`.

return function(UD, setting)
local C, num = UD.C, UD.num

local R = {}

local function intGetter(field)
  return function(state)
    return UD.fieldGetter(state, field, UD.integer)
  end
end

local function decimalGetter(field, places)
  return function(state)
    return UD.scaledField(state, field, places)
  end
end

-- A reading that is not a fixed field of the suite's state but a DERIVED one: the suite resolves
-- it into `state.derived` under its own name, and only for a theme or a view that has declared it. The
-- table is indexed per call and never captured, because the suite replaces the snapshot rather
-- than filling the one a build happened to see.
local function derivedGetter(source, format)
  return function(state)
    return UD.getter(function()
      local d = state.derived
      return d and d[source] or nil
    end, format)
  end
end

-- Settings > Localization, *Altitude Unit* and *Temperature Unit*, 1 being feet and Fahrenheit. The
-- altitude readings (`altitude = true` below) come in metres and the temperatures (unit "C") in
-- Celsius; with the other unit chosen their figure, their range and their unit are drawn in it, the
-- figures whole but for the statistics, which keep their decimal. A colour goes on judging the reading
-- itself. Read when the page is built: a change of the setting reloads the preferences and rebuilds it.
--
-- The factor, the offset and the unit to draw a reading in, or nil to draw it as it comes.
function R.conversion(def)
  local altitude = def.altitude
  if not altitude and def.unit ~= "C" then return nil end
  local units = UD.units
  if type(units) ~= "table" then return nil end
  if altitude then
    if units.altitude == "ft" then return 3.28084, 0, "ft" end
  elseif units.temperature == "F" then
    return 1.8, 32, "F"
  end
  return nil
end

-- What the statistics convert by, whose temperatures are no reading of the list below.
R.CELSIUS = { unit = "C" }

function R.unitOf(def)
  local _, _, unit = R.conversion(def)
  return unit or def.unit
end

-- The `make` of a reading that can be drawn in another unit: `plain` -- the getter in the reading's
-- own unit and decimals -- or, with the other unit chosen, the reader `read(state)` returns, whole.
local function convertedMake(def, plain, read)
  def.make = function(state)
    local k, offset = R.conversion(def)
    if not k then return plain(state) end
    return UD.getter(read(state), function(v)
      local n = tonumber(v)
      return UD.integer(n and n * k + offset)
    end)
  end
  return def
end

-- A temperature of the suite's state, in Celsius there.
local function temperature(def, field)
  def.unit = "C"
  return convertedMake(def, intGetter(field), function(state) return UD.field(state, field) end)
end

-- A reading straight off one of the radio's telemetry sensors, by the name EdgeTX gives it. The
-- suite has no field for these: naming the sensor as a source makes it resolve the name with
-- `getValue` on its own pass, and the closure reads the snapshot. `places` is the number
-- of decimals drawn. The telemetry view's range for such a reading is the radio's own least and
-- most of the sensor since its last telemetry reset -- the `-` and `+` forms of the same name --
-- because the flight record keeps none of them. `altitude` marks a sensor in metres.
local function rawSource(id, label, sensor, unit, sample, places, altitude)
  local format
  if places == 0 then
    format = UD.integer
  else
    format = function(v) return UD.decimals(v, places) end
  end
  local def = { id = id, label = label, unit = unit, sample = sample, source = sensor, rawRange = true,
    places = places, make = derivedGetter(sensor, format) }
  if altitude or unit == "C" then
    def.altitude = altitude
    convertedMake(def, def.make, function(state)
      return function()
        local d = state.derived
        return d and d[sensor] or nil
      end
    end)
  end
  return def
end

-- Every source reads a state field the runtime's telemetry pass fills; nothing here probes.
-- The order is that of the theme's settings page, `id` the value it stores, `label` the reading's name
-- as a translation marker -- the settings page lists it as the option and the screen draws it, so
-- the two cannot name a reading differently. This list is the one
-- extension point a new value needs: `make` returns the reactive getter over `state`,
-- `color` (optional) its reactive colour, `sample` the widest string the font is picked against.
--
-- `source` (optional) is the name the HOST knows the reading by, and it is what a theme's
-- `sources` and a view's (R.tileSources) name for a reading a pilot chose. An
-- entry without one reads a fixed field of the state and costs the suite nothing to supply; an entry
-- with one is a reading the suite resolves only because it was asked for.
--
-- `minKey` / `maxKey` (optional) name the flight record's extremes of the reading
-- (tasks/events/telemetry/flight_record.lua, FLIGHT_STATS), which the telemetry view and
-- a theme's own screens print under the figure at `places` decimals. A side the record does not keep
-- is absent and prints `-`; a reading with neither is not in the record at all and its tile has
-- no range line.
R.SOURCES = {
  { id = "cell_voltage", label = "@i18n(theme.cell_voltage)@", unit = "V", sample = "4.20",
    minKey = "minVoltage", maxKey = "maxVoltage", places = 2, perCell = true,
    make = function(state)
      -- The cell count is a term of the render key, so it is a constant of this build. UD.cells
      -- answers a count even when the suite has none (from the configured full-pack voltage), so
      -- whether the count is KNOWN is read live: a pack voltage divided by a guessed count is not a
      -- cell voltage, and the row shows "-" until the suite has a count.
      local cells = UD.cells(state)
      return UD.scaledGetter(function()
        local v, known = state.voltage, state.batteryCellCount
        if type(v) ~= "number" or v <= 0 or type(known) ~= "number" or known <= 0 then return nil end
        return v / cells
      end, 2)
    end,
    -- Below the theme's own minimum (`v_min`, where one is on file) the figure turns.
    color = function(state)
      return function()
        -- The pack being gone outranks the pack being low: the figure beside this colour is
        -- no longer a measurement of the main pack at all.
        if state.mainPowerLost == true then return C.crit end
        -- No cell count, no cell voltage to judge: the row shows "-" and is not coloured.
        local known = num(state.batteryCellCount)
        if known == nil or known <= 0 then return C.text end
        local v = num(state.voltage)
        local cfg = state.themeConfig
        local vMin = cfg and num(cfg.v_min) or nil
        if v ~= nil and v > 0 and vMin ~= nil and v < vMin then return C.crit end
        return C.text
      end
    end },
  { id = "voltage", label = "@i18n(app.pages.logs.voltage_title)@", unit = "V", sample = "99.9", make = decimalGetter("voltage", 1),
    minKey = "minVoltage", maxKey = "maxVoltage", places = 1,
    -- The pack voltage turns when the main pack is gone.
    -- This reading has no minimum of its own -- the cell figure is the one the theme's configured
    -- bounds apply to -- so this is its only colour.
    color = function(state) return UD.packColor(state, C.text) end },
  { id = "rpm", label = "@i18n(app.pages.logs.rpm_title)@", unit = "rpm", sample = "9999", make = intGetter("rpm"),
    minKey = "minRpm", maxKey = "maxRpm", places = 0 },
  { id = "current", label = "@i18n(app.pages.logs.current_title)@", unit = "A", sample = "999.9", make = decimalGetter("current", 1),
    minKey = "minCurrent", maxKey = "maxCurrent", places = 1 },
  -- The two temperature rows are the only ones with a ladder a pilot sets: the colour comes from
  -- the theme's `temp_colors` setting, which answers nil while it is off -- so the row
  -- then carries no colour closure at all and the setting costs nothing per frame. helpers.lua
  -- holds the ladders and the reasoning for their being one row rather than four.
  temperature({ id = "esc_temp", label = "@i18n(app.pages.logs.temp_title)@", sample = "9999",
    minKey = "minEscTemp", maxKey = "maxEscTemp", places = 0,
    color = function(state) return UD.tempColor(setting(state, "temp_colors"), state, "esc", "escTemp") end }, "escTemp"),
  temperature({ id = "mcu_temp", label = "@i18n(theme.mcu_temp)@", sample = "9999",
    maxKey = "maxMcuTemp", places = 0,
    color = function(state) return UD.tempColor(setting(state, "temp_colors"), state, "mcu", "mcuTemp") end }, "mcuTemp"),
  { id = "bec_voltage", label = "@i18n(theme.bec_voltage)@", unit = "V", sample = "99.99",
    make = decimalGetter("bec_voltage", 2), minKey = "minBecVoltage", maxKey = "maxBecVoltage", places = 2 },
  { id = "watts", label = "@i18n(app.pages.logs.tpl_power)@", unit = "W", sample = "8888", make = intGetter("watts"),
    maxKey = "maxWatts", places = 0 },
  { id = "throttle", label = "@i18n(app.pages.logs.throttle_title)@", unit = "%", sample = "888", make = intGetter("throttlePercent"),
    maxKey = "maxThrottlePercent", places = 0 },
  -- Nothing until the suite has seen a fuel reading.
  { id = "fuel", label = "@i18n(app.pages.settings_audio_events.section_fuel)@", unit = "%", sample = "888",
    minKey = "minFuel", places = 0,
    make = function(state)
      return UD.getter(function() return UD.fuel(state) end, UD.integer)
    end },
  { id = "consumed", label = "@i18n(theme.used)@", unit = "mAh", sample = "8888", make = intGetter("consumedMah"),
    maxKey = "maxConsumedMah", places = 0 },
  convertedMake({ id = "altitude", label = "@i18n(theme.altitude)@", unit = "m", sample = "888.8", altitude = true,
    maxKey = "maxAltitude", places = 1 }, decimalGetter("altitude", 1),
    function(state) return UD.field(state, "altitude") end),
  { id = "link", label = "@i18n(app.pages.logs.tpl_link)@", unit = "%", sample = "888", make = intGetter("lq"),
    minKey = "minLq", maxKey = "maxLq", places = 0 },

  -- The readings below are the suite's DERIVED ones. Each names the source it needs.

  -- The current as a percentage of the limit the speed controller is set to allow: a figure a
  -- pilot can judge without knowing the controller. Where no limit is on file the suite resolves
  -- it to nil and the row reads "-", which is the state every model is in until the limit has
  -- been typed in or read off the controller -- which is why this is an option and not a
  -- default. The interesting part is above 100, so the row is not clamped to it.
  { id = "esc_load", label = "@i18n(theme.esc_load)@", unit = "%", sample = "888", source = "esc_load",
    make = derivedGetter("esc_load", UD.integer) },

  -- The speed controller's health in words. Two properties decide how it is drawn: the reading
  -- is the WORST the controller has reported since the flight controller connected rather than
  -- what it is reporting this second -- a fault the controller has since cleared is still why a
  -- flight ended early -- and it is a translated string, which is why the colour comes from a
  -- second reading rather than from a threshold on the text.
  --
  -- THIS READING KEEPS THE RECORD, AND A SCREEN'S LIVE STATE DELIBERATELY DOES NOT. The suite publishes
  -- both readings; what says how things stand now takes `esc_status_live` and this reading takes `esc_status`, so on
  -- a controller that faulted and recovered the two say different things at the same time.
  -- That is the design and not a bug to tidy away: the one answers "what is wrong now" and would
  -- be lying if it held a withdrawn alarm, while this reading answers "what has this flight seen" and
  -- would be useless if it forgot the fault that ended the flight. Changing either one to match
  -- the other destroys a reading nothing else on the screen provides.
  --
  -- Truncated at build-time-fixed length rather than sized against the longest status there is:
  -- the longest of them is three times the width of this column, and a font picked against it
  -- would make the row unreadable for the ninety-nine passes out of a hundred that say nothing
  -- is wrong. One cut per value change, in the format path, never per frame.
  -- The sample is not a word, and that is deliberate: the row cuts its string at twelve
  -- characters and every string it can be handed is capitals, so a sample spelled as a word
  -- would measure a mixed-case string of that length and the row would clip after its own
  -- truncation. Twelve of the widest capital is the bound the cut actually guarantees. It costs
  -- this row a font class -- the sample is wider than any real status of that length -- and a
  -- row of words reads perfectly well one class down, where a clipped one does not read at all.
  { id = "esc_status", label = "@i18n(theme.esc_status)@", unit = "", sample = "WWWWWWWWWWW.",
    source = "esc_status",
    make = derivedGetter("esc_status", function(v)
      if type(v) ~= "string" or v == "" then return "-" end
      if #v > 12 then return string.sub(v, 1, 11) .. "." end
      return v
    end),
    -- 1 nothing wrong, 2 a warning, 3 a fault, nil where nothing answered. Naming either of the
    -- pair declares both on the suite's side, so this closure costs no second sensor read.
    color = function(state)
      return function()
        local d = state.derived
        local level = d and d.esc_status_level
        if level == 3 then return C.crit end
        if level == 2 then return C.warn end
        return C.text
      end
    end },

  -- The air rate the link is running, spelled as ExpressLRS spells it. "-" on a link that is not
  -- ExpressLRS, and while the suite does not know yet which version the transmitter module runs.
  { id = "link_rate", label = "@i18n(theme.air_rate)@", unit = "", sample = "100Hz Full",
    source = "link_packet_rate",
    make = derivedGetter("link_packet_rate", function(v)
      if type(v) ~= "string" or v == "" then return "-" end
      return v
    end) },

  -- The receiver sensitivity that rate is specified down to, in dBm and negative. It is the
  -- floor as ExpressLRS states it. The reading shows the floor itself; the signal bars
  -- draw the headroom above it.
  { id = "link_floor", label = "@i18n(theme.rate_floor)@", unit = "dBm", sample = "-888",
    source = "link_floor",
    make = derivedGetter("link_floor", UD.integer) },

  -- Readings the suite has no field for, straight off the radio's telemetry sensors (rawSource
  -- above). Each costs the suite a sensor read per telemetry pass only while a row or a tile shows
  -- it, and a tile showing it two more for its range. The names are the ones the suite's own
  -- decoder creates; TQly, TPWR and RSNR are the link's own.
  rawSource("bec_temp", "@i18n(theme.bec_temp)@", "Tbec", "C", "999", 0),
  rawSource("tail_speed", "@i18n(theme.tail_speed)@", "Tspd", "rpm", "9999", 0),
  rawSource("vario", "@i18n(theme.vario)@", "Var", "m/s", "-99.9", 1),
  rawSource("tq", "@i18n(theme.tq)@", "TQly", "%", "888", 0),
  rawSource("tx_power", "@i18n(theme.tx_power)@", "TPWR", "mW", "8888", 0),
  rawSource("esc_bec_temp", "@i18n(theme.esc_bec_temp)@", "BecT", "C", "999", 0),
  rawSource("bec_current", "@i18n(theme.bec_current)@", "Ibec", "A", "99.9", 1),
  rawSource("esc_voltage", "@i18n(theme.esc_voltage)@", "EscV", "V", "99.99", 2),
  rawSource("esc_current", "@i18n(theme.esc_current)@", "EscI", "A", "999.9", 1),
  rawSource("esc_used", "@i18n(theme.esc_used)@", "EscC", "mAh", "8888", 0),
  rawSource("esc_rpm", "@i18n(theme.esc_rpm)@", "EscR", "rpm", "99999", 0),
  rawSource("esc_pwm", "@i18n(theme.esc_pwm)@", "EscP", "%", "100.0", 1),
  rawSource("esc_telem_load", "@i18n(theme.esc_telem_load)@", "Esc%", "%", "100.0", 1),
  rawSource("gps_sats", "@i18n(theme.gps_sats)@", "Sats", "", "88", 0),
  rawSource("gps_speed", "@i18n(theme.gps_speed)@", "GSpd", "m/s", "99.9", 1),
  rawSource("gps_alt", "@i18n(theme.gps_alt)@", "GAlt", "m", "888.8", 1, true),
  rawSource("gps_dist", "@i18n(theme.gps_dist)@", "GDis", "m", "8888", 0),
  rawSource("pitch", "@i18n(theme.pitch)@", "Ptch", "deg", "-180", 0),
  rawSource("roll", "@i18n(theme.roll)@", "Roll", "deg", "-180", 0),
  rawSource("yaw", "@i18n(theme.yaw)@", "Yaw", "deg", "-180", 0),
  rawSource("cpu_load", "@i18n(theme.cpu_load)@", "CPU%", "%", "888", 0),
  rawSource("sys_load", "@i18n(theme.sys_load)@", "SYS%", "%", "888", 0),
  rawSource("rt_load", "@i18n(theme.rt_load)@", "RT%", "%", "888", 0),
  rawSource("bus_voltage", "@i18n(theme.bus_voltage)@", "Vbus", "V", "99.99", 2),
  rawSource("mcu_voltage", "@i18n(theme.mcu_voltage)@", "Vmcu", "V", "9.99", 2),
  rawSource("rsnr", "@i18n(theme.rsnr)@", "RSNR", "dB", "-88", 0),

  { id = "none", label = "@i18n(theme.off)@", unit = "", sample = "8888",
    make = function() return function() return "" end end },
}

R.BY_ID = {}
for i = 1, #R.SOURCES do R.BY_ID[R.SOURCES[i].id] = R.SOURCES[i] end

-- The telemetry view's tiles (telemview.lua), chosen on the theme's Telemetry settings page. Up to
-- twelve, three to a row; a tile set to `none` is left out and the others close up. Nine are on by
-- default, the pack, the drive and the electronics, so a page nobody has configured is already worth
-- opening.
R.TILE_COUNT = 12
R.DEFAULT_TILES = {
  "voltage", "cell_voltage", "current",
  "consumed", "fuel", "rpm",
  "esc_temp", "mcu_temp", "bec_voltage",
  "none", "none", "none",
}

return R
end
