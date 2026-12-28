-- What the last flight reached: for each reading the figure now, the least and the most, and a scale of
-- blocks that is lit from the least to the most with a mark at the figure now. The large screen shows it
-- beside the instruments, the small ones on a page of their own (`flightview.lua`).
local suite = ...

local Flight = {}

local floor, format = math.floor, string.format

Flight.BLOCKS = 20

-- The bands in the order they are drawn: the key, the title, the record's name of the reading, the field of
-- `state` with the figure now, decimals, and the ends of the scale. `rpm` and `current` find theirs below.
local LEFT_BANDS = {
  { key = "rpm1", title = "@i18n(theme.profile_1)@", record = "RpmP1", profile = 1 },
  { key = "rpm2", title = "@i18n(theme.profile_2)@", record = "RpmP2", profile = 2 },
  { key = "rpm3", title = "@i18n(theme.profile_3)@", record = "RpmP3", profile = 3 },
  { key = "current", title = "@i18n(theme.current)@", record = "Current", field = "current", sensor = "Curr", low = 0 },
}
local RIGHT_BANDS = {
  { key = "cell", title = "@i18n(app.pages.settings_audio_events.voltage_announce_cell):upper()@ V", decimals = 2, low = 3, high = 4.3 },
  { key = "bec", title = "@i18n(app.pages.setup_blackbox.log_bec)@ V", record = "BecVoltage", field = "bec_voltage", decimals = 2, low = 4, high = 13 },
  { key = "esc", title = "@i18n(theme.esc)@", record = "EscTemp", source = "temp_esc", heat = true, low = 0, high = 120 },
}
Flight.LEFT, Flight.RIGHT = LEFT_BANDS, RIGHT_BANDS

local function number(value)
  if type(value) == "number" then return value end
  return nil
end

--- The figures as texts and as blocks. `cells` is the count of the pack that was flown, `f` the table filled,
--- with nil for a band the flight has no figure for. Answers what the screen is built from: the least and the
--- most stand still once the flight is over, so they are written into the screen, and only the figure now is asked
--- for while it stands.
function Flight.update(f, state, derived, scale, cells, heatUnit)
  local record = state.flight and state.flight.last or {}
  local top = 0
  for i = 1, 3 do top = math.max(top, number(record["maxRpmP" .. i]) or 0) end
  top = math.max(1000, math.ceil(top / 500) * 500)
  local mask = ""

  local function band(def, low, high, now, least, most)
    if not least and not most then
      f[def.key] = nil
      mask = mask .. "-"
      return
    end
    mask = mask .. "+"
    local b = f[def.key] or {}
    f[def.key] = b
    local form = "%." .. (def.decimals or 0) .. "f"
    local fine = 10 ^ (def.decimals or 0)
    local function text(value)
      if not value then return "--" end
      if def.heat and heatUnit == "°F" then value = value * 9 / 5 + 32 end
      -- A half goes up, as in the digits; `format` alone would take 4.175 for 4.17.
      return format(form, floor(value * fine + 0.5) / fine)
    end
    local function place(value)
      return math.max(0, math.min(1, (value - low) / (high - low)))
    end
    b.now, b.least, b.most = text(now), text(least), text(most)
    local from, to = least or most, most or least
    b.from = math.min(Flight.BLOCKS - 1, floor(place(from) * Flight.BLOCKS))
    b.to = math.max(b.from + 1, math.ceil(place(to) * Flight.BLOCKS))
    b.at = now and floor(place(now) * 1000) or nil
    mask = mask .. b.least .. "/" .. b.most .. (now and "n" or "")
  end

  for _, def in ipairs(LEFT_BANDS) do
    local now
    if def.profile then
      -- The headspeed now belongs to the profile that is set now.
      now = state.profile == def.profile and number(state.rpm) or nil
      band(def, 0, top, now, number(record["min" .. def.record]), number(record["max" .. def.record]))
    else
      now = number(state.current)
      if now == 0 and not number(derived.Curr) then now = nil end
      band(def, 0, scale, now, number(record.minCurrent), number(record.maxCurrent))
    end
  end

  cells = number(tonumber(cells)) or 0
  local live = tonumber(state.batteryCellCount) or 0
  local function perCell(volts, count)
    volts = number(volts)
    return volts and volts > 0 and count > 0 and volts / count or nil
  end
  local lowest = perCell(record.minVoltage, cells)
  band(RIGHT_BANDS[1], 3, 4.3, state.mainPowerLost ~= true and perCell(state.voltage, live) or nil, lowest, perCell(record.maxVoltage, cells))
  f.cells = cells > 0 and cells .. "S" or ""
  local bec = number(state.bec_voltage)
  band(RIGHT_BANDS[2], 4, 13, bec and bec > 0 and bec or nil, number(record.minBecVoltage), number(record.maxBecVoltage))
  band(RIGHT_BANDS[3], 0, 120, number(derived.temp_esc), number(record.minEscTemp), number(record.maxEscTemp))

  -- The rest as small texts. Watched and none is a 0, not watched is no line at all. The record counts a sag against
  -- the limit of the flight itself, so the least voltage per cell takes its red from it as well, and not from the limit
  -- of the pack or the helicopter that is there now.
  local sags = number(record.sagCount)
  f.sagged = sags ~= nil and sags > 0
  f.sags = sags and (sags > 0 and number(record.minSagCellVoltage) and format("%d x  %.2f V", sags, record.minSagCellVoltage) or format("%d", sags)) or nil
  local mcu = number(record.maxMcuTemp)
  f.mcu = mcu and format("%d %s", floor((heatUnit == "°F" and mcu * 9 / 5 + 32 or mcu) + 0.5), heatUnit) or nil
  f.watts = number(record.maxWatts) and format("%d W", floor(record.maxWatts + 0.5)) or nil
  f.power = number(derived.TPWR) and format("%d mW", derived.TPWR) or nil
  f.skipped = number(derived["*Skp"]) and format("%d", derived["*Skp"]) or nil
  mask = mask .. (f.sags or "") .. "|" .. (f.mcu or "") .. "|" .. (f.watts or "") .. "|" .. (f.power and "p" or "")
    .. (f.skipped and "k" or "") .. f.cells
  return mask
end

--- One line up and down through all the gaps of a scale, the same for every band of a screen.
function Flight.cut(G)
  if G.cut then return G.cut end
  local pts, pitch, low = {}, G.w // Flight.BLOCKS, G.bar + 4
  for i = 1, Flight.BLOCKS - 1 do
    local gx = i * pitch - G.gap // 2 - 1
    pts[2 * i - 1], pts[2 * i] = { gx, i % 2 == 1 and 0 or low }, { gx, i % 2 == 1 and low or 0 }
  end
  G.cut = pts
  return pts
end

-- One band: the title and the three figures on a line, the blocks under it.
local function draw(P, G, f, def, x, base)
  local look, w, cw, h = P.look, G.w, G.column, G.bar
  local key = def.key
  P.text(x, base, def.heat and def.title .. " " .. P.v.heatUnit or def.title, look.muted)
  local b, right = f[key], x + w
  P.text(right - 3 * cw, base, b.at and function() local band = f[key] return band and band.now or "--" end or "--", look.muted, right - 2 * cw)
  P.text(right - 2 * cw, base, b.least, key == "cell" and f.sagged and look.critical or look.text, right - cw)
  P.text(right - cw, base, b.most, look.text, right)

  -- The blocks stand in a box of their own, so all bands share one line of cuts (`Flight.cut`).
  local pitch = w // Flight.BLOCKS
  local all, nodes = pitch * Flight.BLOCKS - G.gap, {}
  P.nodes[#P.nodes + 1] = { type = "rectangle", x = x - P.x, y = base + G.drop - 2 - P.y, w = w, h = h + 7, color = look.ground, filled = true, scrollBar = false, scrollDir = 0,
    children = nodes }
  nodes[1] = { type = "rectangle", x = 0, y = 2, w = all, h = h, color = look.dim, filled = true }
  nodes[2] = { type = "rectangle", x = b.from * pitch, y = 2, w = (b.to - b.from) * pitch - G.gap, h = h, color = look.line[3], filled = true }
  nodes[3] = { type = "line", pts = Flight.cut(G), color = look.ground, thickness = G.gap }
  -- The mark of the figure now, in the colour of the needles.
  if b.at then
    nodes[4] = { type = "rectangle", x = 0, y = 0, w = 3, h = h + 4, color = look.accent, filled = true,
      pos = function() local band = f[key] return (band and band.at or 0) * (all - 3) // 1000, 0 end }
  end
end

--- The bands of one side from `base` on, under the words NOW, MIN and MAX. Answers the next free line.
function Flight.bands(P, G, f, list, x, base, first)
  local any = false
  for _, def in ipairs(list) do any = any or f[def.key] ~= nil end
  if not any then return base end
  local look, w, cw = P.look, G.w, G.column
  if first and first ~= "" then P.text(x, base, first, look.muted) end
  P.text(x + w - 3 * cw, base, "@i18n(theme.now)@", look.muted, x + w - 2 * cw)
  P.text(x + w - 2 * cw, base, "@i18n(theme.min)@", look.muted, x + w - cw)
  P.text(x + w - cw, base, "@i18n(theme.max)@", look.muted, x + w)
  base = base + G.first
  for _, def in ipairs(list) do
    if f[def.key] then
      draw(P, G, f, def, x, base)
      base = base + G.step
    end
  end
  return base
end

local PAIRS = {
  { "sags", "@i18n(theme.sags)@" }, { "mcu", "@i18n(theme.max)@ @i18n(theme.fc)@" }, { "power", "@i18n(theme.tx_power)@" }, { "skipped", "@i18n(theme.skipped)@" },
}
--- The rest of the readings, a title and a figure to a line; answers the next free line.
function Flight.pairs(P, G, f, x, right, base)
  local look = P.look
  for _, pair in ipairs(PAIRS) do
    local key = pair[1]
    if f[key] then
      P.text(x, base, pair[2], look.muted)
      local live = key == "power" or key == "skipped"
      P.text(x, base, live and function() return f[key] or "--" end or f[key], key == "sags" and f.sagged and look.critical or look.text, right)
      base = base + G.line
    end
  end
  return base
end

return Flight
