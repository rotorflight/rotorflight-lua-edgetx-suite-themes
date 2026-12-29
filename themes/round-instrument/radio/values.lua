-- What the screens say, worked out twice a second in the widget's own pass (from `renderKey`, and in the
-- first build of a flight), so that the functions on the screen only hand on a finished text. `update` fills `v` and answers a
-- key: whatever changes the shape of the screen is in it, and a new key builds the screen anew.
local suite = ...
local Status = suite.load("status.lua")
local OPTIONS = suite.load("options.lua")
local PLACES = suite.load("places.lua")

local Values = {}

local floor, format = math.floor, string.format

local GOVERNOR = {
  [0] = "@i18n(widgets.governor.OFF)@", [1] = "@i18n(widgets.governor.IDLE)@",
  [2] = "@i18n(widgets.governor.SPOOLUP)@", [3] = "@i18n(widgets.governor.RECOVERY)@",
  [4] = "@i18n(widgets.governor.ACTIVE)@", [5] = "@i18n(widgets.governor.THROFF)@",
  [6] = "@i18n(widgets.governor.LOSTHS)@", [7] = "@i18n(widgets.governor.AUTOROT)@",
  [8] = "@i18n(widgets.governor.BAILOUT)@", [100] = "@i18n(widgets.governor.DISABLED)@",
}

-- What the word at the top right says for each matter Status.judge names. The link's figure is put
-- behind its word, and the ESC's own fault report has a text of its own.
local WORDS = {
  ok = "@i18n(theme.all_ok)@", link_lost = "@i18n(theme.link_lost)@",
  no_power = "@i18n(theme.no_power)@", fuel_critical = "@i18n(theme.land_now)@",
  fuel_warn = "@i18n(widgets.dashboard.battery)@", voltage = "@i18n(theme.low_voltage)@",
  link = "@i18n(theme.link)@", esc_temp = "@i18n(theme.esc_hot)@", esc_status = "@i18n(theme.esc)@",
}

-- What stands under the ring: the four values of the row and the four small ones, by the pilot's choice.
-- On the ground the pack voltage stands large on the left already, so the BEC takes its place and the
-- profiles that of a second BEC; the throttle, which says nothing there, gives way to the number of
-- flights. After the flight a screen of its own stands there (landed.lua).
local function chosen(state, phase)
  local config, list, bec = state.themeConfig or OPTIONS, {}, false
  for i = 1, 8 do
    local key = i <= 4 and "row" .. i or "small" .. (i - 4)
    local id = config[key]
    if id ~= "none" and (not PLACES[id] or PLACES[id].ground) then id = OPTIONS[key] end
    if phase == "preflight" then
      if id == "voltage" then id = "bec_voltage" elseif id == "throttle" then id = "flights" end
      if id == "bec_voltage" then
        if bec then id = "profile" end
        bec = true
      end
    end
    list[i] = id
  end
  return list
end

--- Whether two of the suite's tables of choices have the same values under the ring.
function Values.same(one, other)
  one, other = one or OPTIONS, other or OPTIONS
  return one.row1 == other.row1 and one.row2 == other.row2 and one.row3 == other.row3 and one.row4 == other.row4
    and one.small1 == other.small1 and one.small2 == other.small2 and one.small3 == other.small3 and one.small4 == other.small4
end

--- The readings a phase needs beyond the fixed fields: what its places show, and the sensors that tell a
--- fixed field at 0 from one never read. The ground's file draws the flight screen as well.
function Values.sources(phase, state)
  local list, named = { "temp_esc", "esc_status_live", "esc_status_live_level", "esc_status_live_known" }, { temp_esc = true }
  local function name(source)
    if source and not named[source] then list[#list + 1], named[source] = source, true end
  end
  if phase == "postflight" then
    name("TPWR") name("*Skp") name("Curr") name("Hspd") name("tx_battery")
    return list
  end
  name("Hspd") name("Gov") name("tx_battery")
  local function places(of)
    local ids = chosen(state, of)
    for i = 1, 8 do
      local place = PLACES[ids[i]]
      if place then
        name(place.sensor)
        name(place.source)
      end
    end
  end
  places("inflight")
  if phase == "preflight" then
    places(phase)
  end
  return list
end

local function whole(value)
  return format("%d", floor(value + 0.5))
end

local function clock(seconds)
  seconds = floor(tonumber(seconds) or 0)
  local minutes = floor(seconds / 60)
  if minutes >= 60 then
    -- Hours and minutes; from ten hours on there is no room for the h.
    return format(minutes < 600 and "%d:%02d h" or "%d:%02d", floor(minutes / 60), minutes % 60)
  end
  return format("%02d:%02d", minutes, seconds % 60)
end

local function capacity(state)
  local config = state.battery_config
  if type(config) ~= "table" then return nil end
  local profile = tonumber(state.batteryProfile)
  local mah = profile and tonumber(config["batteryCapacity_" .. floor(profile - 1)]) or nil
  mah = mah or tonumber(config.batteryCapacity)
  return mah and mah > 0 and whole(mah) or nil
end

--- The reasons that block arming, one below the other, at most `limit` of them.
local function reasons(flags, limit)
  local names = suite.load("arming.lua")
  local list, bit = {}, 0
  while flags > 0 and #list < limit do
    if flags % 2 == 1 then list[#list + 1] = names[bit] or tostring(bit) end
    flags, bit = floor(flags / 2), bit + 1
  end
  return table.concat(list, "\n")
end

-- One value in its place. A place appears with the first reading and stays; a reading that is gone
-- after that is a dash, never a figure.
local function put(v, place, value, text)
  if value ~= nil then
    v[place], v.seen[place] = text, true
  elseif v.seen[place] then
    v[place] = "--"
  end
end

-- A reading whose field stands at 0 until it is read: `sensor` answers only where there is one.
local function read(value, sensor)
  if type(value) ~= "number" then return nil end
  if value == 0 and type(sensor) ~= "number" then return nil end
  return value
end

local function positive(value)
  if type(value) == "number" and value > 0 then return value end
  return nil
end

-- It stands at 0 until it is read, so a 0 is no figure.
local function consumed(state)
  local mah = positive(state.consumedMah)
  return mah and whole(mah) or nil
end

local function voltsPerCell(volts, cells)
  cells = tonumber(cells) or 0
  if not volts or cells < 1 then return nil end
  return format("%.2f", floor(volts / cells * 100 + 0.5) / 100)
end

--- The text of a figure in the unit the pilot has chosen. The suite takes temperatures as degrees
--- Celsius and heights as metres; the levels a temperature is held against (status.lua) are in Celsius
--- as well and take the reading as it came.
local function figure(v, place, value)
  if place.heat and v.heatUnit == "°F" then value = value * 9 / 5 + 32
  elseif place.metres and v.metreUnit == "ft" then value = value * 3.28084 end
  if place.digits then return format("%." .. place.digits .. "f", value) end
  return whole(value)
end

--- The link's quality in per cent, or nil: on these two sources the figure is a signal strength in dBm, and a 0 while the link
--- is up is a reading that is late.
function Values.quality(state)
  local source, lq = state.lqSource, state.lq
  if source and source ~= "1RSS" and source ~= "2RSS" and type(lq) == "number" and lq > 0 and lq <= 100 then return lq end
  return nil
end

local function linkOf(v, state)
  local source = state.lqSource
  if source ~= "1RSS" and source ~= "2RSS" then return Values.quality(state) end
  v.linkUnit = "dBm"
  return type(state.lq) == "number" and state.lq or nil
end

--- The pack's voltage. What is left behind a lost main pack is the reserve's, not the pack's.
local function packVoltage(state)
  return state.mainPowerLost ~= true and positive(state.voltage) or nil
end

--- One place under the ring, live.
local function fill(v, id, state, derived)
  local place, value = PLACES[id], nil
  if id == "profile" or id == "flights" then return end
  if id == "link" then value = linkOf(v, state)
  elseif id == "cell_voltage" then
    put(v, id, packVoltage(state) and (tonumber(state.batteryCellCount) or 0) > 0 or nil, v.cell)
    return
  elseif id == "voltage" then value = packVoltage(state)
  elseif place.source then value = derived[place.source]
  elseif place.sensor then value = read(state[place.field], derived[place.sensor])
  else value = positive(state[place.field]) end
  -- The suite works the power out of current and voltage; without a voltage its 0 is none.
  if type(value) ~= "number" or id == "watts" and value == 0 and not packVoltage(state) then value = nil end
  put(v, id, value, value and figure(v, place, value))
end

local function common(v, state, derived)
  local volts = packVoltage(state)
  put(v, "voltage", volts, volts and format("%.1f", volts))
  v.cell = voltsPerCell(volts, state.batteryCellCount) or "--"
  for i = 1, 8 do
    local id = v.places[i]
    if PLACES[id] then fill(v, id, state, derived) end
  end
  local profile, rate = state.profile, state.rateProfile
  put(v, "profile", profile, profile and whole(profile) .. " / " .. (rate and whole(rate) or "-"))
  v.used = consumed(state)
  v.capacity = capacity(state)
end

local SCREENS = {}

function SCREENS.inflight(v, state, derived)
  common(v, state, derived)
  local rpm = read(state.rpm, derived.Hspd)
  put(v, "rpm", rpm, rpm and whole(rpm))
  local mode, governor = state.governorMode, read(state.governor, derived.Gov)
  if mode == 0 then v.governor = "@i18n(widgets.governor.OFF)@"
  elseif mode == 1 then v.governor = "@i18n(widgets.governor.MODE_LIMIT)@"
  else v.governor = governor and (GOVERNOR[governor] or "--") or nil end
  v.time = clock(state.flightSeconds)
end

function SCREENS.preflight(v, state, derived)
  common(v, state, derived)
  local flags = state.armDisableFlags
  -- Ready is only what is known to be disarmed, with nothing read that is in the way.
  if state.armDisableSeen ~= true or flags == 0 and state.armedTaken ~= true then v.arming, v.reasons = nil, ""
  elseif flags > 0 then v.arming, v.reasons = "blocked", reasons(flags, 4)
  else v.arming, v.reasons = "ready", "" end
  -- The battery profile in use, and the pack picked for this model, unless the question for it is open.
  local pick = state.batteryPick
  v.packProfile = positive(state.batteryProfile) and whole(state.batteryProfile) or nil
  v.packName = pick and pick.pending ~= true and type(pick.selectedName) == "string" and pick.selectedName or nil
end

-- The screen after the flight has a file of its own, which only that phase loads.
local TOOLS = { whole = whole, positive = positive, read = read, consumed = consumed, capacity = capacity, clock = clock, packVoltage = packVoltage }

function SCREENS.postflight(v, state, derived)
  v.landed = suite.load("landed.lua").fill(v, state, derived, TOOLS)
end

--- The look the pilot has chosen here, or that of the suite.
function Values.look(state)
  local look = (state.themeConfig or OPTIONS).look
  if look ~= "light" and look ~= "dark" then look = state.scheme end
  return look == "light" and "light" or "dark"
end

--- The battery's level in whole per cent. Without the main pack nobody measures it any more.
function Values.level(state)
  if state.fuelTelemetrySeen ~= true or type(state.fuel) ~= "number" or state.mainPowerLost == true then return nil end
  return floor(state.fuel + 0.5)
end

function Values.update(phase, state, v)
  local derived = state.derived or {}
  -- The two marks on the ring are the levels the pilot has set for every theme.
  v.look, v.warn, v.critical = Values.look(state), state.fuelLevels.low, state.fuelLevels.critical
  v.marks = (state.themeConfig or OPTIONS).marks ~= "off"
  v.heatUnit = state.units and state.units.temperature == "F" and "°F" or "°C"
  v.metreUnit = state.units and state.units.altitude == "ft" and "ft" or "m"
  v.places, v.linkUnit = chosen(state, phase), "%"
  v.flights = positive(state.flights) and whole(state.flights) or nil

  -- Another helicopter: what the ESC of the last one reported is not asked of it. Until the flight controller's name is
  -- read the suite hands over the radio's, or "--", and those say nothing. So what was reported over the link before is
  -- kept apart from what has been reported since, and only the first goes with another name.
  local known, craft = v.known, derived.model_name
  local up = state.rfConnected == true and state.linkSeconds or nil
  if known.up and (not up or up < known.up) then
    known.heatBefore, known.faultBefore = known.heat or known.heatBefore, known.fault or known.faultBefore
    known.heat, known.fault = nil, nil
  end
  known.up = up
  if craft and craft ~= known.craft and craft ~= "--" and craft ~= derived.edgetx_model_name then
    if known.craft then known.heatBefore, known.faultBefore = nil, nil end
    known.craft = craft
  end

  local tx = state.txBattery
  v.tx, v.txLow = tx and tx.volts and format("@i18n(theme.tx)@ %.1f V", tx.volts) or nil, tx ~= nil and tx.low == true
  SCREENS[phase](v, state, derived)

  -- The battery in the ring: after the flight the lowest level of it.
  local live = Values.level(state)
  local fuel = live
  if phase == "postflight" then
    local record = state.flight and state.flight.last
    fuel = record and record.minFuel or nil
  end
  v.fuelKnown = type(fuel) == "number"
  if v.fuelKnown then
    fuel = floor(fuel + 0.5)
    v.fuel, v.angle = format("%d", fuel), 135 + floor(fuel * 2.7 + 0.5)
  else
    v.fuel, v.angle = "--", 135
  end

  local level, matter
  if phase == "postflight" and state.rfConnected ~= true then
    level, matter = 0, "gone"
  else
    -- After the flight a low battery is no news: the level is left out, and with it ALL OK.
    level, matter = Status.judge(state, derived, phase ~= "postflight" and live or nil, v.warn, v.critical, v.known)
    if phase == "preflight" and (level or 1) == 1 then
      -- On the ground a pack that was not full is worth a word, where nothing worse is; and nothing
      -- is all right while arming is blocked or nobody knows whether it is.
      if state.packNotFull == true then level, matter = 2, "not_full"
      elseif v.arming ~= "ready" then level, matter = nil, nil end
    end
  end
  v.level, v.matter, v.old = level or 0, matter, matter == "link_lost"
  if v.old then
    -- The last figure of the helicopter is still worth something, the last one of the link is not.
    for _, place in ipairs({ "link", "rssi", "tx_power", "tq", "rsnr" }) do
      if v.seen[place] then v[place] = "--" end
    end
  end
  if matter == "link" then v.word = format("%s %s %%", WORDS.link, whole(state.lq))
  elseif matter == "esc_status" then v.word = derived.esc_status_live or WORDS.esc_status
  elseif matter == "gone" then v.word = "@i18n(widgets.dashboard.urban_disconnected):upper()@"
  elseif matter == "not_full" then v.word = "@i18n(app.pages.settings_audio_events.pack_not_full):upper()@"
  elseif matter == "fuel_critical" and state.armed ~= true then v.word = WORDS.fuel_warn
  else v.word = matter and WORDS[matter] or nil end

  -- The colour of the ring goes by the two marks on it, whatever else is wrong.
  v.ring = "accent"
  if v.fuelKnown and fuel <= v.critical then v.ring = "critical"
  elseif v.fuelKnown and fuel <= v.warn then v.ring = "warning" end

  v.name = derived.model_name or "--"
  v.arm = state.armedTaken == true and (state.armed == true and "armed" or "disarmed") or nil
  v.cells = tonumber(state.batteryCellCount) or 0
  v.pack = v.cells > 0 and " " .. v.cells .. "S" or ""

  local mask = ""
  for i = 1, 8 do
    local id = v.places[i]
    mask = mask .. id .. (v[id] and "+" or "-")
  end
  mask = mask .. (v.rpm and "r" or "") .. (v.voltage and "v" or "") .. (v.profile and "p" or "")
  return table.concat({ phase, v.look, v.marks and "m" or "", v.warn, v.critical, v.level, tostring(matter), v.ring, v.name,
    tostring(v.arm), v.cells, tostring(v.capacity), tostring(v.flights), tostring(v.fuelKnown), mask, v.linkUnit, v.heatUnit, v.metreUnit, v.governor and "g" or "", v.tx and "t" or "", v.packProfile or "", v.packName or "",
    tostring(v.arming), tostring(v.reasons), matter == "esc_status" and v.word or "", v.word and #v.word or 0, v.used and "u" or "", v.landed or "" }, "|")
end

return Values
