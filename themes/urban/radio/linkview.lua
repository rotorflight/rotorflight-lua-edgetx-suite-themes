-- The ELRS link in detail. Opened by a tap on the link bars, and in full screen and in the widget alike while the pilot's switch
-- is held. The theme works the rows out itself: the suite's page (`ctx.page`) costs more in the call that follows a landing.

local suite = ...
local K = suite.load("viewkit.lua")
local UD, C, T = K.UD, K.C, K.T
local Link = UD.link

local M = {}

-- The widest figure a row can show.
local VALUE_SAMPLE = "-10 / -10dB"

-- The least link quality of the flight in progress, or of the last one.
local function leastQuality(state)
  return function()
    local flight = state.flight
    if type(flight) ~= "table" then return nil end
    local v = flight.current and flight.current.minLq or flight.last and flight.last.minLq
    return type(v) == "number" and v or nil
  end
end

-- What there is to know of an ExpressLRS air rate beside its name. In the widget the rate is there only while a row of the flight
-- screen shows it. The modulation goes by the name, and a rate that is not here is shown without one. The scale of the signal-to-noise
-- ratio, in dB, is empty where ExpressLRS asks for more power and full where it asks for less. It goes by the name and by the sensitivity
-- floor (`link_floor`), which together tell the bands apart, at "100Hz Full" by the rate's number (`state.linkRfMode`), as the bands have one floor there.
local MODULATION = {}
for modulation, names in pairs({ LORA = "4Hz,25Hz,50Hz,100Hz,100Hz Full,150Hz,200Hz,200Hz Full,250Hz,333Hz Full,500Hz,D50Hz",
  FLRC = "D250,D500,F500,F1000", FSK = "DK250,DK500,K1000,K1000 Full" }) do
  for name in string.gmatch(names, "[^,]+") do MODULATION[name] = modulation end
end
local SNR_SCALE = {
  ["25Hz-123"] = { -3, 0.5 }, ["50Hz-120"] = { -1, 1.5 }, ["50Hz-115"] = { -1, 6.5 }, ["100Hz-117"] = { 1, 2.5 },
  ["150Hz-112"] = { 0, 8.5 }, ["200Hz-112"] = { 1, 3 }, ["200Hz Full-111"] = { 1, 3 }, ["250Hz-111"] = { 1, 3 },
  ["250Hz-108"] = { 3, 9.5 }, ["333Hz Full-105"] = { 5, 9.5 }, ["500Hz-105"] = { 5, 9.5 }, ["D50Hz-112"] = { 1, 3 },
  ["100Hz Full-3"] = { 1, 3 }, ["100Hz Full-23"] = { 0, 8.5 }, ["100Hz Full-100"] = { 0, 8.5 },
}

local function rateOf(state)
  local d = state.derived
  local name = d and d.link_packet_rate
  return type(name) == "string" and name ~= "" and name or nil
end

local NONE = {}

local function readings(state)
  -- `work` out of the suite's snapshot, once for each: the suite replaces it when it reads, and the page asks on every frame.
  local function kept(work)
    local last, answer = nil, nil
    return function()
      local d = state.derived
      if d ~= last or d == nil then last, answer = d, work(d or NONE) end
      return answer
    end
  end
  local function text(name, format)
    return kept(function(d)
      local v = d[name]
      if type(v) ~= "number" or v == 0 and format ~= "%d%%" then return "-" end
      return string.format(format, math.floor(v))
    end)
  end
  local rows = {}
  local function row(alert, label, value, bar, high)
    local warn, crit = Link.alertSteps(state, alert)
    rows[#rows + 1] = { label = label, value = value, bar = bar, warn = warn, crit = crit, high = high }
  end
  local function antenna(label, key)
    row("rssi", label, UD.fieldGetter(state, key, function(v) return v and v ~= 0 and string.format("%ddBm", math.floor(v)) or "-" end),
      Link.headroom(state, key))
  end
  local function quality() return Link.quality(state) end
  row("lq", T.link_rq, UD.getter(quality, function(v) return v and string.format("%d%%", math.floor(v)) or "-" end), quality)
  row("lq", T.link_tq, text("TQly", "%d%%"), kept(function(d) return type(d.TQly) == "number" and d.TQly or nil end))
  antenna(T.link_rss1, "rss1")
  if Link.diversity(state) then antenna(T.link_rss2, "rss2") end
  row("trss", T.link_trss, text("TRSS", "%ddBm"), kept(function(d) return Link.rssiPercent(d.TRSS, d.link_floor) end))
  row("rsnr", T.link_snr, kept(function(d)
    local r, t, modulation = d.RSNR, d.TSNR, MODULATION[rateOf(state) or ""]
    if type(r) ~= "number" or modulation ~= nil and modulation ~= "LORA" then return "-" end
    if type(t) == "number" then return string.format("%d / %ddB", math.floor(r), math.floor(t)) end
    return string.format("%ddB", math.floor(r))
  end), kept(function(d)
    local r, name, by = d.RSNR, rateOf(state), d.link_floor
    if name == "100Hz Full" and type(state.linkRfMode) == "number" then by = -state.linkRfMode end
    local scale = name and type(by) == "number" and SNR_SCALE[name .. string.format("%d", by)]
    if type(r) ~= "number" or not scale then return nil end
    return math.floor(math.max(0, math.min(100, 100 * (r - scale[1]) / (scale[2] - scale[1]))))
  end))
  local levels = state.alerts and state.alerts.tpwr
  local most = levels and tonumber(levels.max) or 0
  row("tpwr", T.tpwr, text("TPWR", "%dmW"), kept(function(d)
    local v = d.TPWR
    return type(v) == "number" and v > 0 and most > 0 and math.min(100, math.floor(100 * v / most + 0.5)) or nil
  end), true)
  return kept(function()
    local name = rateOf(state)
    return name and (MODULATION[name] and name .. " (" .. MODULATION[name] .. ")" or name) or "-"
  end), rows
end

function M.build(children, zone, state, ctx)
  local g = K.begin(zone, state)
  if g == nil then return children end
  local rate, rows = readings(state)
  -- In the widget the `ctx` has no `action`: nothing there takes a press.
  local top = K.header(children, g, T.view_link, ctx and ctx.action and function() ctx.action("closeView") end or nil, rate)

  local x, w = g.x + g.pad, g.w - 2 * g.pad
  local footY = g.y + g.h - g.pad - g.fontH
  UD.label(children, x, footY, w, g.fontH, UD.getter(leastQuality(state), function(v)
    if v == nil then return T.link_rq_min .. " -" end
    return string.format("%s %d%%", T.link_rq_min, math.floor(v))
  end), g.font, C.label, LEFT)
  UD.hline(children, x, footY - g.gap, w)

  -- A name, a bar and the figure in one line, the figure as large as the row takes.
  local rowH = math.floor((footY - g.gap - top - g.gap) / #rows)
  local font = UD.selectFont(math.max(8, rowH - 2), math.floor(w / 2), VALUE_SAMPLE)
  local fontH = UD.measure(font, VALUE_SAMPLE)
  local labelW = 0
  for i = 1, #rows do labelW = math.max(labelW, UD.textWidth(g.font, rows[i].label)) end
  labelW = labelW + g.pad
  local valueW = UD.textWidth(font, VALUE_SAMPLE) + g.pad
  local barX = x + labelW
  local barW = math.max(20, w - labelW - valueW - g.pad)
  local barH = math.max(4, math.min(rowH - 6, fontH))
  for i = 1, #rows do
    local row = rows[i]
    local read, warn, crit, high = row.bar, row.warn, row.crit, row.high
    local ry = top + (i - 1) * rowH
    local by = ry + math.floor((rowH - barH) / 2)
    UD.label(children, x, ry + math.floor((rowH - g.fontH) / 2), labelW, g.fontH, row.label, g.font, C.label, LEFT)
    UD.rect(children, barX, by, barW, barH, C.track, true, 2)
    -- Both kept while the reading stands.
    local lastC, color, lastS, length = UD.UNSET, nil, UD.UNSET, 0
    children[#children + 1] = {
      type = "rectangle", x = barX, y = by, w = 1, h = barH, filled = true, rounded = 2,
      color = function()
        local v = read()
        if v == lastC then return color end
        lastC = v
        if v == nil then color = C.track
        elseif crit == nil then color = C.ok
        elseif high then color = v >= crit and C.crit or v >= warn and C.warn or C.ok
        else color = v <= crit and C.crit or v <= warn and C.warn or C.ok end
        return color
      end,
      size = function()
        local v = read()
        if v ~= lastS then lastS, length = v, math.floor(barW * math.max(0, math.min(100, v or 0)) / 100) end
        return length, barH
      end,
    }
    if crit ~= nil then
      UD.rect(children, barX + math.floor(barW * crit / 100), by, 2, barH, C.tick, true, 0)
      UD.rect(children, barX + math.floor(barW * warn / 100), by, 2, barH, C.tick, true, 0)
    end
    UD.rect(children, barX, by, barW, barH, C.frame, false, 2, 1)
    UD.label(children, x + w - valueW, ry + math.floor((rowH - fontH) / 2), valueW, fontH, row.value, font, C.text, RIGHT)
  end
  return children
end

local SOURCES = { "link_packet_rate", "TRSS", "RSNR", "TSNR", "TQly", "TPWR", "link_floor", "link_diversity" }
function M.sources() return SOURCES end

-- The second antenna adds a row, once the suite has seen it, and the transmitter power is drawn against a maximum that the
-- module can tell later than the page was opened.
function M.renderKey(_, state)
  local levels = state.alerts and state.alerts.tpwr
  return (Link.diversity(state) and "div" or "") .. "|" .. tostring(levels and levels.max)
end

return M
