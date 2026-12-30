-- What the screens say, worked out twice a second in the widget's own pass, so that the functions on the screen only hand on
-- a finished text and the screen is not built anew for a figure.
--
--   v.ring[i]  the four rings: title, text, unit, foot, angle (0 to 360) and level (0 good, 1 warning, 2 critical)
--   v.tile[i]  the four tiles: title, text and, for the governor's, active
local suite = ...
local Options = suite.load("options.lua")

local Values = {}

local floor, format, max, min = math.floor, string.format, math.max, math.min

-- The governor's states by the flight controller's own number. In 4 and 9 it drives the rotor.
local GOVERNOR = {
  [0] = "@i18n(app.pages.settings_audio_events.governor_state_thr_off):upper()@",
  "@i18n(app.pages.settings_audio_events.governor_state_idle):upper()@",
  "@i18n(app.pages.settings_audio_events.governor_state_spoolup):upper()@",
  "@i18n(app.pages.settings_audio_events.governor_state_recovery):upper()@",
  "@i18n(app.pages.settings_audio_events.governor_state_active):upper()@",
  "@i18n(widgets.dashboard.urban_gov_throttle_hold):upper()@",
  "@i18n(widgets.dashboard.urban_gov_fallback):upper()@",
  "@i18n(app.pages.settings_audio_events.governor_state_autorot):upper()@",
  "@i18n(app.pages.settings_audio_events.governor_state_bailout):upper()@",
  "@i18n(app.pages.settings_audio_events.governor_state_bypass):upper()@",
}

-- Four bars, each from its figure on: a link quality in per cent, or a signal strength in dBm where the receiver has no quality.
local QUALITY, STRENGTH = { 1, 50, 70, 90 }, { -120, -100, -85, -70 }

--- The readings a phase needs beyond the fixed fields. The suite keeps the last value of a field whose sensor is silent, also that
--- of the helicopter before; so a figure counts only while its own sensor answers. The pack's voltage has no such sensor here: the
--- suite needs it itself, and each one asked for costs some 300 instructions in the pass that begins a flight.
function Values.sources(phase)
  if phase == "postflight" then return { "temp_esc", "tx_battery" } end
  return { "temp_esc", "Hspd", "Curr", "Gov", "Vbec", "Capa", "tx_battery" }
end

local function whole(value)
  return format("%d", floor(value + 0.5))
end

local function positive(value)
  return type(value) == "number" and value > 0 and value or nil
end

local function read(value, sensor)
  return type(sensor) == "number" and type(value) == "number" and value or nil
end

-- Hours and minutes from 100 minutes on.
local function clock(seconds)
  seconds = floor((tonumber(seconds) or 0) + 0.5)
  if seconds >= 6000 then return format("%d:%02d h", floor(seconds / 3600), floor(seconds / 60) % 60) end
  return format("%02d:%02d", floor(seconds / 60), seconds % 60)
end

--- One ring. `full` is where it is closed; without a reading it is empty and says so with dashes.
local function ring(at, title, value, text, unit, full, foot, level)
  at.title, at.text, at.unit, at.foot, at.level = title, value and text or "--", unit, foot or "", level or 0
  at.angle = value and full > 0 and max(0, min(360, floor(value / full * 360 + 0.5))) or 0
end

local function tile(at, title, text)
  at.title, at.text, at.active = title, text or "--", false
end

local function most(text)
  return text and format("@i18n(theme.max)@", text) or nil
end

--- The pack's voltage. What is left behind a lost main pack is the reserve's, not the pack's.
local function packVoltage(state)
  return state.mainPowerLost ~= true and positive(state.voltage) or nil
end

-- What each widget knows of the cells, by its `state`: this file is loaded once and outlives the screens of a flight. The oldest of
-- eight widgets gives way.
local NOTES = {}

local function noteOf(state)
  for i = 1, #NOTES do
    if NOTES[i].state == state then return NOTES[i] end
  end
  if #NOTES >= 8 then table.remove(NOTES, 1) end
  NOTES[#NOTES + 1] = { state = state }
  return NOTES[#NOTES]
end

--- The number of cells, where it is known: one worked out from the voltage can be a cell too few. The suite takes its doubt about a
--- count back with the arming, without knowing more; here it stays until another count is read or the link comes up anew.
local function cellCount(state, note)
  local cells, link = tonumber(state.batteryCellCount) or 0, state.linkSeconds
  if state.cellsUnclear == true then note.doubt = cells
  elseif cells ~= note.doubt or link and link < (note.link or 0) then note.doubt = nil end
  note.link = link or note.link
  return cells > 0 and not note.doubt and state.batteryCellSource ~= "voltage" and cells or nil
end

--- Notes the count a flight is flown with beside its record, which is still the same table after the landing. It has to be known on
--- the ground already and to stay, and the flight to be seen without a gap of more than three seconds: while another theme or a page
--- stands there, nobody knows what the count did.
local function noteCells(state, note, cells)
  local flight = state.armed == true and state.flight
  if not flight or flight.armed ~= true then note.ground = cells return end
  local now = tonumber(state.flightSeconds) or 0
  if note.record ~= flight.current then
    note.record = flight.current
    note.cells = now <= 3 and cells == note.ground and cells or nil
  elseif note.cells ~= cells or now - note.seen > 3 then note.cells = nil end
  note.seen = now
end

local function heat(v, celsius)
  return whole(v.unit == "°F" and celsius * 9 / 5 + 32 or celsius)
end

--- The profile, the cells and a voltage, as far as they are known.
local function pack(profile, cells, volts)
  local parts = {}
  if profile then parts[1] = "P" .. whole(profile) end
  if cells then parts[#parts + 1] = whole(cells) .. "S" end
  if volts then parts[#parts + 1] = format("%.1fV", volts) end
  return table.concat(parts, " ")
end

--- The level of the battery by the two steps the pilot has set for every theme.
local function fuelLevel(state, fuel)
  local levels = state.fuelLevels
  return fuel <= levels.critical and 2 or fuel <= levels.low and 1 or 0
end

local function battery(v, state, derived)
  local lost, volts = state.mainPowerLost == true, packVoltage(state)
  local fuel = not lost and state.fuelTelemetrySeen == true and type(state.fuel) == "number" and floor(state.fuel + 0.5) or nil
  -- A nitro (the governor's mode 4) may have no pack at the flight controller, but one for its receiver.
  if not volts and not lost and state.governorMode == 4 then volts = positive(read(state.bec_voltage, derived.Vbec)) end
  local level = lost and 2 or fuel and fuelLevel(state, fuel) or 0
  if level == 0 and state.packNotFull == true and state.armed ~= true then level = 1 end
  local foot = pack(positive(state.batteryProfile), v.cells, volts)
  if fuel or not volts then
    ring(v.ring[1], "@i18n(widgets.dashboard.battery)@", fuel, fuel and whole(fuel), "%", 100, foot, level)
  else
    -- No level of the battery: its voltage takes the place.
    ring(v.ring[1], "@i18n(widgets.dashboard.battery)@", volts, format("%.1f", volts), "V", 0, foot, level)
  end
end

--- The first reason that blocks arming, by its number, and how many there are.
local function blocked(flags)
  local names, first, count, bit = suite.load("arming.lua"), nil, 0, 0
  while flags > 0 do
    if flags % 2 == 1 then
      count = count + 1
      first = first or names[bit] or tostring(bit)
    end
    flags, bit = floor(flags / 2), bit + 1
  end
  return first, count
end

local function governor(v, state, derived)
  local at, title, flags = v.tile[1], "@i18n(theme.governor)@", tonumber(state.armDisableFlags) or 0
  if state.armed ~= true and state.armedTaken == true then
    if state.armDisableSeen == true and flags > 0 then
      -- Named anew only when the reasons change.
      if v.flags ~= flags then
        local reason, count = blocked(flags)
        v.flags, v.reason, v.blocked = flags, reason, format("@i18n(theme.blocked)@", count)
      end
      return tile(at, v.blocked, v.reason)
    end
    return tile(at, title, "@i18n(widgets.dashboard.urban_disarmed):upper()@")
  end
  local mode, now = state.governorMode, read(state.governor, derived.Gov)
  if mode == 0 then return tile(at, title, "@i18n(widgets.governor.MODE_OFF)@") end
  if mode == 1 then return tile(at, title, "@i18n(widgets.governor.MODE_LIMIT)@") end
  tile(at, title, now and GOVERNOR[now])
  at.active = now == 4 or now == 9
end

local function volts(value, digits)
  return value and format(digits == 2 and "%.2f V" or "%.1f V", value) or nil
end

--- The voltage as the pilot has chosen it: of the pack, or that divided by its cells, which is no measurement of one. Where their
--- number is not known it is the pack's.
local function voltageTile(v, options, cellTitle, packTitle, voltage, cells)
  if options.voltage == "cell" and voltage and cells then tile(v.tile[3], cellTitle, volts(voltage / cells, 2))
  else tile(v.tile[3], options.voltage == "cell" and not voltage and cellTitle or packTitle, volts(voltage)) end
end

--- Before and in the flight: what is now, and under the rings the highest of this flight.
local function live(v, state, derived, options)
  local record = state.armed == true and state.flight and state.flight.current or {}
  battery(v, state, derived)

  local rpm = read(state.rpm, derived.Hspd)
  ring(v.ring[2], "@i18n(theme.head_rpm)@", rpm, rpm and whole(rpm), "@i18n(theme.rpm)@", options.rpm, rpm and record.maxRpm and most(whole(record.maxRpm)))

  local current = read(state.current, derived.Curr)
  ring(v.ring[3], "@i18n(widgets.dashboard.fields.current_title)@", current, current and whole(current), "@i18n(theme.amps)@", options.current,
    current and record.maxCurrent and most(whole(record.maxCurrent)))

  -- The levels of the pilot's announcement, in degrees Celsius as the reading.
  local temp, limit, level = tonumber(derived.temp_esc), state.alerts and state.alerts.escTemp, 0
  if temp and limit then level = temp >= limit.critical and 2 or temp >= limit.warn and 1 or 0 end
  ring(v.ring[4], "@i18n(widgets.dashboard.fields.esc_temp_title)@", temp, temp and heat(v, temp), v.unit, options.temp,
    temp and record.maxEscTemp and most(heat(v, record.maxEscTemp)), level)

  governor(v, state, derived)
  tile(v.tile[2], "@i18n(theme.bec)@", volts(positive(read(state.bec_voltage, derived.Vbec))))
  voltageTile(v, options, "@i18n(widgets.dashboard.cell_voltage)@", "@i18n(theme.pack)@", packVoltage(state), v.cells)
  local used = read(state.consumedMah, derived.Capa)
  tile(v.tile[4], "@i18n(theme.used)@", used and whole(used))
  v.time = clock(state.flightSeconds)
end

--- After the flight: the same places with what the flight reached, out of its record, which stands still.
local function landed(v, state, _, options)
  local record = state.flight and state.flight.last or {}
  local lowest, highest = positive(record.minVoltage), positive(record.maxVoltage)
  local cells = v.note.record == record and (tonumber(state.lastFlightSeconds) or 0) - v.note.seen <= 3 and v.note.cells or nil
  if cells and highest and highest / cells > 4.5 then cells = nil end
  -- The record takes the last volts of a pack that came off or gave out for its lowest. The suite calls the main power lost at 2 V a
  -- cell. Without their number six tenths of the highest is the limit: a cell from 4.2 V is at 2.5 V there.
  if lowest and (lowest <= (highest or 0) * 0.6 or cells and lowest / cells <= 2) then lowest = nil end
  local foot = highest and most(format("%.1fV", highest)) or nil
  local fuel, alone = record.minFuel and floor(record.minFuel + 0.5), lowest or state.governorMode == 4 and positive(record.minBecVoltage) or nil
  if fuel or not alone then
    ring(v.ring[1], "@i18n(theme.min_battery)@", fuel, fuel and whole(fuel), "%", 100, foot, fuel and fuelLevel(state, fuel) or 0)
  else
    ring(v.ring[1], "@i18n(theme.min_battery)@", alone, format("%.1f", alone), "V", 0, foot)
  end
  local rpm, current, temp = positive(record.maxRpm), record.maxCurrent, record.maxEscTemp
  ring(v.ring[2], "@i18n(widgets.dashboard.fields.max_rpm_title)@", rpm, rpm and whole(rpm), "@i18n(theme.rpm)@", options.rpm,
    record.minRpm and format("@i18n(theme.min)@", whole(record.minRpm)))
  ring(v.ring[3], "@i18n(widgets.dashboard.fields.max_current_title)@", current, current and whole(current), "@i18n(theme.amps)@", options.current,
    record.maxWatts and most(whole(record.maxWatts) .. " W"))
  local limit = state.alerts and state.alerts.escTemp
  ring(v.ring[4], "@i18n(widgets.dashboard.fields.max_esc_temp_title)@", temp, temp and heat(v, temp), v.unit, options.temp,
    record.minEscTemp and format("@i18n(theme.min)@", heat(v, record.minEscTemp)),
    temp and limit and (temp >= limit.critical and 2 or temp >= limit.warn and 1) or 0)

  tile(v.tile[1], "@i18n(widgets.dashboard.fields.min_link_title)@", record.minLq and whole(record.minLq) .. " %")
  tile(v.tile[2], "@i18n(theme.min_bec)@", volts(positive(record.minBecVoltage)))
  voltageTile(v, options, "@i18n(widgets.dashboard.fields.min_cell_title)@", "@i18n(theme.min_pack)@", lowest, cells)
  tile(v.tile[4], "@i18n(theme.used)@", record.maxConsumedMah and whole(record.maxConsumedMah))
  v.time = clock(state.lastFlightSeconds)
end

--- How many of the link's four bars are lit, and the level of the pilot's announcement for it.
local function link(v, state)
  local source, value = state.lqSource, state.lq
  v.link, v.linkLevel = 0, 0
  if state.rfConnected ~= true or not source or type(value) ~= "number" then return end
  local steps = (source == "1RSS" or source == "2RSS") and STRENGTH or QUALITY
  -- A 0 while the link is up is a reading that is late.
  if value == 0 then return end
  for i = 1, 4 do
    if value >= steps[i] then v.link = i end
  end
  local limit = steps == QUALITY and state.alerts and state.alerts.lq
  if limit then v.linkLevel = value <= limit.critical and 2 or value <= limit.warn and 1 or 0 end
end

function Values.new()
  return { ring = { {}, {}, {}, {} }, tile = { {}, {}, {}, {} } }
end

--- Fills `v`.
function Values.update(phase, state, v)
  local derived, options = state.derived or {}, v.options
  if not options then
    options = { rpm = Options.ring(state.themeConfig, 1), temp = Options.ring(state.themeConfig, 3), voltage = Options.voltage(state.themeConfig) }
    v.note = noteOf(state)
    v.options = options
  end
  options.current = positive(state.escCurrentLimit) or Options.ring(state.themeConfig, 2)
  v.unit = state.units and state.units.temperature == "F" and "°F" or "°C"
  v.cells = cellCount(state, v.note)
  noteCells(state, v.note, v.cells)
  if phase == "postflight" then landed(v, state, derived, options) else live(v, state, derived, options) end
  link(v, state)

  local tx = state.txBattery
  v.tx, v.txLow = tx and tonumber(tx.percent) and min(4, math.ceil(tx.percent / 25)) or 0, tx ~= nil and tx.low == true
  if state.rfConnected ~= true then v.profiles = "@i18n(widgets.dashboard.urban_disconnected):upper()@"
  elseif state.profile and state.rateProfile then v.profiles = format("@i18n(theme.profiles)@", whole(state.profile), whole(state.rateProfile))
  else v.profiles = "" end
  local flights = positive(state.flights)
  v.flights = flights and format("@i18n(theme.flights)@", whole(flights)) or ""
  v.name = derived.model_name or "--"
  v.picture = derived.model_image_own == true and derived.model_image or nil
end

return Values
