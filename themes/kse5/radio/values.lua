-- What the screens say, worked out twice a second in the widget's own pass, so that the functions on the screen only hand on
-- a finished text and the screen is not built anew for a figure.
--
--   v.ring[i]  the four rings: title, text, unit, foot, angle (0 to 360) and level (0 good, 1 warning, 2 critical)
--   v.tile[i]  the four tiles: title, text and, for the governor's, active
local suite = ...
local OPTIONS = suite.load("options.lua")

local Values = {}

local floor, format, max, min = math.floor, string.format, math.max, math.min

local GOVERNOR = {
  [0] = "@i18n(widgets.governor.OFF)@", [1] = "@i18n(widgets.governor.IDLE)@",
  [2] = "@i18n(widgets.governor.SPOOLUP)@", [3] = "@i18n(widgets.governor.RECOVERY)@",
  [4] = "@i18n(widgets.governor.ACTIVE)@", [5] = "@i18n(widgets.governor.THROFF)@",
  [6] = "@i18n(widgets.governor.LOSTHS)@", [7] = "@i18n(widgets.governor.AUTOROT)@",
  [8] = "@i18n(widgets.governor.BAILOUT)@", [100] = "@i18n(widgets.governor.DISABLED)@",
}

-- Four bars, each from its figure on: a link quality in per cent, or a signal strength in dBm where the receiver has no quality.
local QUALITY, STRENGTH = { 1, 50, 70, 90 }, { -120, -100, -85, -70 }

--- The readings a phase needs beyond the fixed fields: the sensors that tell a field at 0 from one never read.
function Values.sources(phase)
  if phase == "postflight" then return { "temp_esc", "tx_battery" } end
  return { "temp_esc", "Hspd", "Curr", "Gov", "tx_battery" }
end

local function whole(value)
  return format("%d", floor(value + 0.5))
end

local function positive(value)
  return type(value) == "number" and value > 0 and value or nil
end

-- A reading whose field stands at 0 until it is read: `sensor` answers only where there is one.
local function read(value, sensor)
  if type(value) ~= "number" or value == 0 and type(sensor) ~= "number" then return nil end
  return value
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

local function heat(v, celsius)
  return whole(v.unit == "°F" and celsius * 9 / 5 + 32 or celsius)
end

--- The profile, the cells and a voltage, as far as they are known.
local function pack(profile, cells, volts)
  local parts = {}
  if profile then parts[1] = "P" .. whole(profile) end
  if cells and cells > 0 then parts[#parts + 1] = whole(cells) .. "S" end
  if volts then parts[#parts + 1] = format("%.1fV", volts) end
  return table.concat(parts, " ")
end

local function battery(v, state)
  local fuel, volts = state.fuelTelemetrySeen == true and state.mainPowerLost ~= true and state.fuel or nil, packVoltage(state)
  -- A nitro (the governor's mode 4) may have no pack at the flight controller, and its receiver's pack at the BEC's input.
  if not volts and state.governorMode == 4 then volts = positive(state.bec_voltage) end
  local levels, level = state.fuelLevels, 0
  local foot = pack(positive(state.batteryProfile), tonumber(state.batteryCellCount), volts)
  if state.mainPowerLost == true then level = 2
  elseif type(fuel) == "number" then
    fuel = floor(fuel + 0.5)
    if fuel <= levels.critical then level = 2
    elseif fuel <= levels.low or state.packNotFull == true and state.armed ~= true then level = 1 end
  end
  if type(fuel) == "number" or not volts then
    ring(v.ring[1], "@i18n(widgets.dashboard.battery)@", type(fuel) == "number" and fuel or nil, fuel and whole(fuel), "%", 100, foot, level)
  else
    -- No level of the battery: its voltage takes the place.
    ring(v.ring[1], "@i18n(widgets.dashboard.battery)@", volts, format("%.1f", volts), "V", 0, foot, level)
  end
end

--- The reason that blocks arming; the first of them by its number, and how many more there are.
local function blocked(flags)
  local names, first, count, bit = suite.load("arming.lua"), nil, 0, 0
  while flags > 0 do
    if flags % 2 == 1 then
      count = count + 1
      first = first or names[bit] or tostring(bit)
    end
    flags, bit = floor(flags / 2), bit + 1
  end
  return count > 1 and first .. " +" .. count - 1 or first
end

local function governor(v, state, derived)
  local at, title, flags = v.tile[1], "@i18n(theme.governor)@", tonumber(state.armDisableFlags) or 0
  if state.armed ~= true and state.armedTaken == true then
    if state.armDisableSeen == true and flags > 0 then
      -- Named anew only when the reasons change.
      if v.flags ~= flags then v.flags, v.reason = flags, blocked(flags) end
      return tile(at, "@i18n(theme.blocked)@", v.reason)
    end
    return tile(at, title, "@i18n(widgets.dashboard.urban_disarmed):upper()@")
  end
  local mode, now = state.governorMode, read(state.governor, derived.Gov)
  if mode == 0 then return tile(at, title, "@i18n(widgets.governor.OFF)@") end
  if mode == 1 then return tile(at, title, "@i18n(widgets.governor.MODE_LIMIT)@") end
  tile(at, title, now and GOVERNOR[now])
  at.active = now == 4
end

local function volts(value, digits)
  return value and format(digits == 2 and "%.2f V" or "%.1f V", value) or nil
end

--- Before and in the flight: what is now, and under the rings the highest of this flight.
local function live(v, state, derived, options)
  local record = state.armed == true and state.flight and state.flight.current or {}
  battery(v, state)

  local rpm = read(state.rpm, derived.Hspd)
  ring(v.ring[2], "@i18n(theme.head_rpm)@", rpm, rpm and whole(rpm), "@i18n(theme.rpm)@", options.rpm, record.maxRpm and most(whole(record.maxRpm)))

  local current = read(state.current, derived.Curr)
  ring(v.ring[3], "@i18n(widgets.dashboard.fields.current_title)@", current, current and whole(current), "@i18n(theme.amps)@", options.current,
    record.maxCurrent and most(whole(record.maxCurrent)))

  -- The levels of the pilot's announcement, in degrees Celsius as the reading.
  local temp, limit, level = tonumber(derived.temp_esc), state.alerts and state.alerts.escTemp, 0
  if temp and limit then level = temp >= limit.critical and 2 or temp >= limit.warn and 1 or 0 end
  ring(v.ring[4], "@i18n(widgets.dashboard.fields.esc_temp_title)@", temp, temp and heat(v, temp), v.unit, options.temp,
    record.maxEscTemp and most(heat(v, record.maxEscTemp)), level)

  governor(v, state, derived)
  tile(v.tile[2], "@i18n(theme.bec)@", volts(positive(state.bec_voltage)))
  local cells, pack = tonumber(state.batteryCellCount) or 0, packVoltage(state)
  tile(v.tile[3], "@i18n(theme.cell)@", cells > 0 and pack and volts(pack / cells, 2) or nil)
  -- It stands at 0 until it is read, so a 0 is no figure.
  local used = positive(state.consumedMah)
  tile(v.tile[4], "@i18n(theme.used)@", used and whole(used))
  v.time = clock(state.flightSeconds)
end

--- After the flight: the same places with what the flight reached, out of its record, which stands still.
local function landed(v, state, _, options)
  local record = state.flight and state.flight.last or {}
  local cells = tonumber(state.lastFlightEndingCells) or tonumber(state.flight and state.flight.lastCells) or 0
  local lowest, fuel = positive(record.minVoltage), record.minFuel
  local levels = state.fuelLevels
  ring(v.ring[1], "@i18n(theme.min_battery)@", fuel, fuel and whole(fuel), "%", 100, pack(nil, cells, lowest),
    fuel and (fuel <= levels.critical and 2 or fuel <= levels.low and 1) or 0)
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
  tile(v.tile[3], "@i18n(theme.min_cell)@", cells > 0 and lowest and volts(lowest / cells, 2) or nil)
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
  local derived, config = state.derived or {}, state.themeConfig or OPTIONS
  local options = v.options
  if not options then
    options = { rpm = tonumber(config.rpm_max) or OPTIONS.rpm_max, temp = tonumber(config.temp_max) or OPTIONS.temp_max }
    v.options = options
  end
  options.current = positive(state.escCurrentLimit) or tonumber(config.current_max) or OPTIONS.current_max
  v.unit = state.units and state.units.temperature == "F" and "°F" or "°C"
  if phase == "postflight" then landed(v, state, derived, options) else live(v, state, derived, options) end
  link(v, state)

  local tx = state.txBattery
  v.tx, v.txLow = tx and tonumber(tx.percent) and max(1, min(4, floor(tx.percent / 25) + 1)) or 0, tx ~= nil and tx.low == true
  if state.rfConnected ~= true then v.profiles = "@i18n(widgets.dashboard.urban_disconnected):upper()@"
  elseif state.profile and state.rateProfile then v.profiles = format("@i18n(theme.profiles)@", whole(state.profile), whole(state.rateProfile))
  else v.profiles = "" end
  local flights = positive(state.flights)
  v.flights = flights and format("@i18n(theme.flights)@", whole(flights)) or ""
  v.name = derived.model_name or "--"
  v.picture = derived.model_image_own == true and derived.model_image or nil
end

return Values
