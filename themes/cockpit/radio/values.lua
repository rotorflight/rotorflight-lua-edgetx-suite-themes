-- What the screens say, worked out twice a second in the widget's own pass (from `renderKey`), so that
-- the functions on the screen only hand on a finished text or number. `update` fills `v` and answers a
-- key: whatever changes the shape of the screen is in it, and a new key builds the screen anew.
--
--   v.n  whole numbers for the digits (without their point) and the needles; nil is drawn as dashes
--   v.t  finished texts for the small places
local suite = ...
local Status = suite.load("status.lua")
local OPTIONS = suite.load("options.lua")
local PLACES = suite.load("places.lua")
local Flight = suite.load("flight.lua")

local Values = {}

local floor, format = math.floor, string.format

local GOVERNOR = {
  [0] = "@i18n(widgets.governor.OFF)@", [1] = "@i18n(widgets.governor.IDLE)@",
  [2] = "@i18n(widgets.governor.SPOOLUP)@", [3] = "@i18n(widgets.governor.RECOVERY)@",
  [4] = "@i18n(widgets.governor.ACTIVE)@", [5] = "@i18n(widgets.governor.THROFF)@",
  [6] = "@i18n(widgets.governor.LOSTHS)@", [7] = "@i18n(widgets.governor.AUTOROT)@",
  [8] = "@i18n(widgets.governor.BAILOUT)@", [100] = "@i18n(widgets.governor.DISABLED)@",
}

-- The states of an ordinary flight, from the arming to the landing. The line at the top keeps the room of the longest of them,
-- so that the governor going from one to the next is no other screen; only a longer state (an autorotation) is.
local USUAL, governorRoom = { 0, 1, 2, 4, 5 }, nil
local function roomOfGovernor()
  if not governorRoom then
    governorRoom = 0
    for _, state in ipairs(USUAL) do governorRoom = math.max(governorRoom, (lcd.sizeText(GOVERNOR[state], SMLSIZE))) end
  end
  return governorRoom
end

-- What the message says for each matter Status.judge names. The link's figure is put behind its word,
-- and the ESC's own fault report has a text of its own.
local WORDS = {
  link_lost = "@i18n(theme.link_lost)@", no_power = "@i18n(theme.no_power)@", fuel_critical = "@i18n(theme.land_now)@",
  fuel_warn = "@i18n(theme.battery_low)@", voltage = "@i18n(theme.low_voltage)@", link = "@i18n(theme.link)@",
  esc_temp = "@i18n(theme.esc_hot)@", esc_status = "@i18n(theme.esc)@",
}

local NONE = {}
-- The sensors behind the fixed fields that every screen of the ground and the flight shows, by the names the flight
-- controller's sensors have: the suite's own word for a field, as throttle_percent, answers 0 for one never read.
local FIELDS = { "Hspd", "Gov", "Curr", "Thr", "Capa" }

-- The values that tell of the link itself: without one they say nothing any more.
local OF_LINK = { link = true, rssi = true, rsnr = true, tq = true, tx_power = true }

local SMALL = { "info1", "info2", "line1", "line2", "line3", "top" }

-- What stands in each place, by the pilot's choice; a name nobody knows is the standard. After the flight
-- one value is enough under the flight time, as it has the word MAX or MIN with it.
local function chosen(state, phase)
  local config, ids = state.themeConfig or OPTIONS, {}
  for key, standard in pairs(OPTIONS) do
    if type(standard) == "string" and key ~= "look" then
      local id = config[key]
      if id ~= "none" and (not PLACES[id] or string.sub(key, 1, 3) == "row" and not PLACES[id].digits) then id = standard end
      if phase == "postflight" and key == "info2" then id = "none" end
      ids[key] = id
    end
  end
  return ids
end

--- The readings a phase needs beyond the fixed fields: what its places show, and the sensors that tell a
--- fixed field at 0 from one never read. `heard` is given for the flight and holds the sensors that answered on
--- the ground: the suite keeps the last reading of a field, so those need not be asked for again in the pass the
--- flight begins in, which has enough to do.
function Values.sources(phase, state, heard)
  local list, named = { "temp_esc", "esc_status_live", "esc_status_live_level", "tx_battery" }, { temp_esc = true }
  local function name(source)
    if source and not named[source] and not (heard and heard[source]) then list[#list + 1], named[source] = source, true end
  end
  if phase == "postflight" then name("Curr") name("TPWR") name("*Skp") return list end
  for _, source in ipairs(FIELDS) do name(source) end
  if not heard then name("armdisableflags") end
  for _, id in pairs(chosen(state, phase)) do
    local place = PLACES[id]
    if place then
      name(place.sensor)
      name(place.source)
    end
  end
  return list
end

local function whole(value)
  return format("%d", floor(value + 0.5))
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

local function capacity(state)
  local config = state.battery_config
  if type(config) ~= "table" then return nil end
  local profile = tonumber(state.batteryProfile)
  local mah = profile and tonumber(config["batteryCapacity_" .. floor(profile - 1)]) or nil
  return positive(mah) or positive(tonumber(config.batteryCapacity))
end

-- The flight controller's battery profiles for the selector under the ring: the ones with a capacity and the one in use, as
-- a text of their numbers. The words beside it are the cells and the capacity in use, and before the flight the pack picked.
local function profiles(v, state, phase, size)
  local active, config = tonumber(state.batteryProfile), state.battery_config
  if phase == "postflight" or not active or type(config) ~= "table" then v.packs, v.packKey = nil, "" return "" end
  local list = ""
  for i = 1, 6 do
    if i == active or positive(tonumber(config["batteryCapacity_" .. (i - 1)])) then list = list .. i end
  end
  local cells, name = state.batteryCellCount or 0, ""
  if phase == "preflight" and v.seen.used ~= true and state.batteryPick then name = state.batteryPick.selectedName or "" end
  v.packs, v.pack, v.packName = list, active, name
  v.packCells, v.packSize = cells > 0 and floor(cells) .. "S" or "", size and floor(size) .. "" or ""
  v.packKey = list .. "/" .. active .. "/" .. v.packCells .. "/" .. v.packSize .. "/" .. name
  return v.packKey
end

local function perCell(volts, cells)
  cells = tonumber(cells) or 0
  if not volts or cells < 1 then return nil end
  return volts / cells
end

-- A link quality in per cent, or nil; on a receiver without one the figure is a signal strength in dBm.
local function linkQuality(state)
  local source, lq = state.lqSource, state.lq
  if not source or source == "1RSS" or source == "2RSS" or type(lq) ~= "number" or lq <= 0 or lq > 100 then return nil end
  return lq
end

-- What belongs to the pack that was flown: the live figures are the next pack's as soon as that is plugged in. The
-- capacity used is the flight's own figure. The cells are the count this widget took at the disarm, as the suite's own
-- themes take it, then the flight's; where there is neither, those of the pack that was on it when a count first came.
local landing = {}
local function landed(state)
  local flight = state.flight or {}
  local record = flight.last or {}
  if landing.record ~= record then
    landing.record, landing.cells = record, nil
  end
  landing.cells = landing.cells or positive(state.batteryCellCount)
  return positive(record.maxConsumedMah), state.lastFlightEndingCells or flight.lastCells or landing.cells
end

--- One value as it came: live, or after the flight the flight's own.
local function reading(id, place, phase, state, derived, heard)
  if phase == "postflight" then
    local flight = state.flight or {}
    local record = flight.last or {}
    if id == "cell_voltage" then return perCell(positive(record.minVoltage), select(2, landed(state))) end
    local value = place.record and record[place.record]
    return type(value) == "number" and value or nil
  end
  -- Without the main pack nothing of it is measured any more; what is left on the wire is no reading.
  if state.mainPowerLost == true and (id == "voltage" or id == "cell_voltage") then return nil end
  local value
  if id == "link" then return linkQuality(state)
  elseif id == "cell_voltage" then return perCell(positive(state.voltage), state.batteryCellCount)
  elseif place.highest then
    local record = state.flight and state.flight.current
    value = record and record[place.highest]
    -- Its place is there from the arming on, as dashes: the first current would be another screen otherwise.
    if phase == "inflight" and type(derived[place.of] or heard[place.of]) == "number" then return value, true end
  elseif place.source then value = derived[place.source]
  elseif place.sensor then value = read(state[place.field], derived[place.sensor] or heard[place.sensor])
  elseif place.field then value = positive(state[place.field]) end
  return type(value) == "number" and value or nil
end

--- The figure in the unit the pilot has chosen. The suite hands over temperatures in degrees Celsius and
--- heights in metres; the levels a temperature is held against (status.lua) are in Celsius as well.
local function inUnit(v, place, value)
  if place.heat and v.heatUnit == "°F" then return value * 9 / 5 + 32 end
  if place.metres and v.metreUnit == "ft" then return value * 3.28084 end
  return value
end

local function textOf(id, state, derived)
  if id == "model" then return derived.model_name end
  if id == "flights" then return positive(state.flights) and whole(state.flights) or nil end
  if id == "battery_profile" then return state.batteryProfile and whole(state.batteryProfile) or nil end
  local seconds = positive(state.totalFlightSeconds)
  return seconds and format("%d:%02d", floor(seconds / 3600), floor(seconds % 3600 / 60)) or nil
end

-- A place appears with the first reading and stays; a reading that is gone after that is a dash, never a
-- figure. The digits draw their own dashes.
local function seenOr(v, key, value)
  if value ~= nil then v.seen[key] = true end
  return v.seen[key] == true
end

local LEVELS = { low = 30, critical = 15 }
local function options(state)
  -- A suite built between 0.3.0 and 0.4.0 can load the theme and hand over no levels: the suite's own standard then.
  local config, levels = state.themeConfig or OPTIONS, state.fuelLevels or LEVELS
  local look = config.look
  if look ~= "light" and look ~= "dark" then look = state.scheme end
  local scale = tonumber(config.scale) == 150 and 150 or 300
  return look == "light" and "light" or "dark", levels.low, levels.critical, scale, config.marks ~= "off"
end

--- The clock as a whole number for the digits: minutes and seconds, from 100 minutes on hours and minutes.
local function clock(v, seconds)
  seconds = floor(tonumber(seconds) or 0)
  local minutes = floor(seconds / 60)
  v.hours = minutes >= 100
  if v.hours then return floor(minutes / 60) * 100 + minutes % 60 end
  return minutes * 100 + seconds % 60
end

local function message(v, phase, state, derived, live)
  local level, matter
  if phase == "postflight" and state.rfConnected ~= true then return 0, "gone" end
  -- After the flight a low battery is no news.
  level, matter = Status.judge(state, derived, phase ~= "postflight" and live or nil, v.warn, v.critical, v.known)
  if phase == "preflight" and (level or 1) == 1 and state.packNotFull == true then return 2, "not_full" end
  if level == 1 then return 1, nil end
  return level or 0, matter
end

--- The look and the end of the current's dial, for what is drawn ahead of the first build.
function Values.shape(state)
  local look, _, _, scale = options(state)
  return look, scale
end

-- The battery: the level with its ring and what the pack gave. After the flight both are the flight's, kept from the
-- landing since the pack may be changed on the ground. Answers the level as it is now, and the pack's capacity.
local function pack(phase, state, v)
  local n, after = v.n, phase == "postflight"
  local live = state.fuelTelemetrySeen == true and type(state.fuel) == "number" and state.mainPowerLost ~= true
    and floor(state.fuel + 0.5) or nil
  -- Without a link the level itself can be 0: the one from before the loss stands, in grey.
  if state.linkLostSeconds ~= nil then live = state.fuelBeforeLoss and floor(state.fuelBeforeLoss + 0.5) or nil end
  local fuel = live
  if after then
    local record = state.flight and state.flight.last or NONE
    fuel = record.minFuel and floor(record.minFuel + 0.5) or nil
    -- One figure for the screen and for the page of the flight, whichever is built first.
    n.used, v.cells = landed(state)
  else
    n.used = positive(state.consumedMah)
    -- From the arming on 0 mAh is a figure where the helicopter sends a consumption: its place stands there from the start, and
    -- the first mAh is no other screen. Once there it stays, also when the link goes. On the ground the name of the pack has it.
    v.zero = phase == "inflight" and state.consumedMah == 0 and (v.zero or type((state.derived or NONE).Capa or v.spared and v.spared.Capa) == "number")
    if v.zero then n.used = 0 end
  end
  n.used = n.used and floor(n.used + 0.5) or nil
  -- A 0 is no reading that keeps the place behind an arming without a flight.
  v.usedKnown = v.zero or seenOr(v, "used", n.used)
  local size = capacity(state)
  v.usedPlaces = ((size or 0) > 9999 or (n.used or 0) > 9999) and 5 or 4
  v.fuelKnown = seenOr(v, "fuel", fuel)
  n.fuel = fuel
  v.lit = fuel and fuel > 0 and math.max(1, floor(math.min(fuel, 100) * 18 / 100 + 0.5)) or 0
  v.ring = "ok"
  if fuel and fuel <= v.critical then v.ring = "critical" elseif fuel and fuel <= v.warn then v.ring = "warning" end
  return live, size
end

-- What the pilot has chosen changes only with a new load of the theme, which clears `ids`.
local function choose(phase, state, v)
  if v.ids then return end
  v.look, v.warn, v.critical, v.scale, v.marks = options(state)
  v.ids = chosen(state, phase)
end

--- For the page of the battery, whose key the suite asks for with every pass: the ring, what the pack gave and the profiles
--- alone.
function Values.battery(phase, state, v)
  choose(phase, state, v)
  local _, size = pack(phase, state, v)
  v.old = phase ~= "postflight" and (state.rfConnected ~= true or state.linkLostSeconds ~= nil)
  return table.concat({ phase, v.look, v.ring, v.fuelKnown and "f" or "", v.usedPlaces, v.usedKnown and "u" or "",
    profiles(v, state, phase, size), v.old and "o" or "" }, "|")
end

function Values.update(phase, state, v)
  local derived, n, t = state.derived or {}, v.n, v.t
  choose(phase, state, v)
  v.heatUnit = state.units and state.units.temperature == "F" and "°F" or "°C"
  v.metreUnit = state.units and state.units.altitude == "ft" and "ft" or "m"
  local ids = v.ids
  local after = phase == "postflight"
  if not after then
    for _, source in ipairs(FIELDS) do
      if type(derived[source]) == "number" then v.heard[source] = 0 end
    end
  end
  -- What was not asked for again counts as answered; a sensor that was asked for and is silent does not.
  local heard = v.spared or NONE
  local record = after and state.flight and state.flight.last or {}
  local mask = {}

  -- The three rows with digits. The large screen has none after the flight: the bands stand there.
  for i = 1, v.bands and 0 or 3 do
    local key = "row" .. i
    local id = ids[key]
    local place, value = PLACES[id], nil
    if place then
      value = reading(id, place, phase, state, derived, heard)
      if value then value = floor(inUnit(v, place, value) * (place.point == 2 and 100 or place.point == 1 and 10 or 1) + 0.5) end
      n[key] = value
      -- What the flight kept no record of has no place after it.
      if seenOr(v, id, value) then mask[#mask + 1] = key .. id end
    end
  end

  -- The small places.
  for _, key in ipairs(SMALL) do
    local id = ids[key]
    local place = PLACES[id]
    if place then
      local text, stands
      if place.text then text = textOf(id, state, derived)
      else
        local value
        value, stands = reading(id, place, phase, state, derived, heard)
        text = value and format("%." .. (place.decimals or 0) .. "f", inUnit(v, place, value)) or nil
      end
      -- Such a text gets its room by its length, which is why that is in the key.
      if seenOr(v, id, text or stands) then mask[#mask + 1] = key .. id .. (place.text and #(text or "--") or "") end
      t[key] = text or "--"
    end
  end

  -- The instruments: throttle and current, after the flight the lowest link and the highest current.
  local rpm, throttle, current
  if after then rpm, throttle, current = record.maxRpm, record.minLq, record.maxCurrent
  else
    rpm, current = read(state.rpm, derived.Hspd or heard.Hspd), read(state.current, derived.Curr or heard.Curr)
    throttle = read(state.throttlePercent, derived.Thr or heard.Thr)
  end
  n.rpm = rpm and floor(rpm + 0.5) or nil
  n.left = throttle and math.max(0, floor(throttle + 0.5)) or nil
  n.amp = current and floor(current + 0.5) or nil
  for key, value in pairs({ rpm = n.rpm or false, left = n.left or false, amp = n.amp or false }) do
    if seenOr(v, key, value or nil) then mask[#mask + 1] = key end
  end
  table.sort(mask)

  local live, size = pack(phase, state, v)
  local fuel = n.fuel

  -- The figures of the bands, where bands are drawn: the small screens have them on a page of their own, and the pass of a landing
  -- has little left.
  local flown = ""
  if after and v.bands then
    v.f = v.f or {}
    flown = Flight.update(v.f, state, derived, v.scale, v.cells, v.heatUnit)
  end

  n.time = clock(v, after and state.lastFlightSeconds or state.flightSeconds)

  if phase == "preflight" then
    local flags = derived.armdisableflags
    if type(flags) ~= "number" then v.arming, v.reasons = nil, ""
    elseif flags > 0 then v.arming, v.reasons = "blocked", reasons(floor(flags), 2)
    -- Nor ready while the suite refuses the arm state.
    else v.arming, v.reasons = state.armedTaken ~= false and "ready" or nil, "" end
  end

  -- The link as blocks.
  local lq = linkQuality(state)
  local limit = state.alerts and state.alerts.lq
  v.blocks = lq and math.max(1, floor(lq / 10 + 0.5)) or 0
  v.linkKnown = seenOr(v, "blocks", lq)
  v.linkColor = "ok"
  if lq and limit and lq <= limit.critical then v.linkColor = "critical" elseif lq and limit and lq <= limit.warn then v.linkColor = "warning" end

  local level, matter = message(v, phase, state, derived, live)
  v.level, v.matter, v.old = level, matter, matter == "link_lost"
  if matter == "gone" then v.blocks = 0 end
  if v.old then
    -- The last figure of the helicopter is still worth something, the last one of the link is not.
    v.blocks = 0
    for _, key in ipairs(SMALL) do
      local id = ids[key]
      if OF_LINK[id] then t[key] = "--" end
    end
    for i = 1, 3 do
      if OF_LINK[ids["row" .. i]] then n["row" .. i] = nil end
    end
  end
  if matter == "link" then v.word = format("%s %s %%", WORDS.link, whole(state.lq))
  elseif matter == "esc_status" then v.word = derived.esc_status_live or WORDS.esc_status
  elseif matter == "gone" then v.word = "@i18n(widgets.dashboard.urban_disconnected):upper()@"
  elseif matter == "not_full" then v.word = "@i18n(app.pages.settings_audio_events.pack_not_full):upper()@"
  elseif matter == "fuel_critical" and state.armed ~= true then v.word = WORDS.fuel_warn
  else v.word = matter and WORDS[matter] or nil end

  -- The line at the top. The transmitter's own battery always stands there once it has been read.
  local tx = state.txBattery
  v.txKnown = seenOr(v, "tx", tx)
  v.tx, v.txPart, v.txLow = tx and format("%.1f", tx.volts) or "--", tx and tx.percent or 0, tx ~= nil and tx.low == true
  local profile, rate = state.profile, state.rateProfile
  v.profile = profile and (rate and format("%d / %d", profile, rate) or format("%d", profile)) or nil
  local mode, governor = state.governorMode, read(state.governor, derived.Gov or heard.Gov)
  if after then v.governor = nil
  elseif mode == 0 then v.governor = "@i18n(widgets.governor.OFF)@"
  elseif mode == 1 then v.governor = "@i18n(widgets.governor.MODE_LIMIT)@"
  else v.governor = governor and (GOVERNOR[governor] or "--") or nil end
  -- Never disarmed on a guess: not before the arm state has been read, nor while the suite refuses a reading because the
  -- flight controller says otherwise.
  v.arm = nil
  if state.armedSeen == true then
    if state.armed == true then v.arm = "armed" elseif state.armedTaken ~= false then v.arm = "disarmed" end
  end

  -- On the ground the word stands as long as it is, armed it has its room.
  v.governorRoom = v.arm == "armed" and roomOfGovernor() or 0
  v.governed = v.governor and (lcd.sizeText(v.governor, SMLSIZE) > v.governorRoom and #v.governor or 0) or ""

  v.title = "@i18n(theme.flight)@" .. (positive(state.flights) and " " .. whole(state.flights) or "")

  if v.compact then
    -- The short form for a small zone writes its figures in the radio's letters.
    local volts = after and positive(record.minVoltage) or not after and state.mainPowerLost ~= true and positive(state.voltage) or nil
    v.least = after
    v.fuel, v.angle = fuel and whole(fuel) or "--", 135 + floor((fuel or 0) * 2.7 + 0.5)
    v.voltage = volts and format("%.1f", volts) or nil
    v.rpm = rpm and whole(rpm) or nil
    v.time = phase ~= "preflight" and format(v.hours and "%d:%02d h" or "%02d:%02d", floor(n.time / 100), n.time % 100) or nil
  end

  return table.concat({ phase, v.look, v.warn, v.critical, v.scale, v.level, tostring(matter), v.ring, v.linkColor, v.linkKnown and "l" or "",
    table.concat(mask, ","), flown, v.fuelKnown and "f" or "", v.txKnown and #v.tx or "", v.usedPlaces, v.usedKnown and "u" or "", profiles(v, state, phase, size), v.hours and "h" or "",
    tostring(v.arm), #v.title, v.governed, v.profile and #v.profile or 0, v.heatUnit, v.metreUnit,
    tostring(v.arming), tostring(v.reasons), derived.model_name or "", matter == "esc_status" and v.word or "", v.word and #v.word or 0, v.compact and "c" or "" }, "|")
end

return Values
