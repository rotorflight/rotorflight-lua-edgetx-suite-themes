-- The four pages a press in full screen opens: battery, link, status and telemetry. The suite hands over the readings, the
-- words and the verdicts (`ctx.page`), here they are drawn in the cockpit's way.
local suite = ...
local Screen = suite.load("screen.lua")
local Values = suite.load("values.lua")
local Digits = suite.load("digits.lua")
local K = Screen.kit

local floor = math.floor

-- By the height of the screen: the edges, the first line under the head, the height of a line, the blocks of a scale (how
-- high, how far from one to the next, the gap), and per page the lines things stand on.
local FORMS = {
  [480] = { l = 24, r = 776, mid = 388, two = 412, close = 754, step = 30, bar = 8, pitch = 11, gap = 3,
    cell = { x = 318, base = 78, y = 88, unit = 520, side = 600, low = 112, high = 140, band = 166, marks = 202, first = 244 },
    link = { base = 78, y = 88, band = 164, first = 226, step = 56, rate = 420 },
    status = { word = 58, first = 124, most = 7, rows = 350, events = 78, all = 14, line = 27 },
    tile = { top = 60, h = 136, base = 26, y = 34, low = 108 } },
  [320] = { l = 12, r = 468, mid = 228, two = 252, close = 443, step = 25, bar = 6, pitch = 8, gap = 2,
    cell = { x = 186, base = 46, y = 52, unit = 319, side = 354, low = 70, high = 90, band = 102, marks = 126, first = 156 },
    link = { base = 46, y = 52, band = 100, first = 140, step = 40, rate = 276 },
    status = { word = 34, first = 82, most = 6, rows = 214, events = 46, all = 14, line = 19 },
    tile = { top = 47, h = 90, base = 18, y = 22, low = 70 } },
  [272] = { l = 12, r = 468, mid = 228, two = 252, close = 444, step = 22, bar = 5, pitch = 8, gap = 2,
    cell = { x = 186, base = 41, y = 46, unit = 306, side = 354, low = 60, high = 78, band = 86, marks = 108, first = 134 },
    link = { base = 41, y = 46, band = 84, first = 118, step = 36, rate = 236 },
    status = { word = 29, first = 74, most = 5, rows = 186, events = 41, all = 12, line = 18 },
    tile = { top = 41, h = 76, base = 16, y = 19, low = 61 } },
}

local LEVELS = { ok = "ok", warning = "warning", error = "critical" }

-- The colour of a reading by the suite's verdict; `plain` where it has none to say, and that of old figures once the link to
-- the helicopter is gone: after a flight the page stands on with the last ones.
local function inkOf(P, row, plain)
  local look, state = P.look, P.state
  return function()
    if state.rfConnected ~= true then return look.old end
    return row.level and look[LEVELS[row.level()] or ""] or plain
  end
end

-- One line up and down through the gaps of a scale of `n` blocks.
local cuts = {}
local function cutOf(n, F)
  local key = (n * 100 + F.pitch) * 100 + F.bar
  if not cuts[key] then
    local pts, low = {}, F.bar + 4
    for i = 1, n - 1 do
      local x = i * F.pitch - F.gap // 2 - 1
      pts[2 * i - 1], pts[2 * i] = { x, i % 2 == 1 and 0 or low }, { x, i % 2 == 1 and low or 0 }
    end
    cuts[key] = pts
  end
  return cuts[key]
end

--- A scale of blocks from `x` on, as wide as fits into `w`, with a mark at each of the reading's two limits. Answers its width.
local function scale(P, F, x, y, w, row)
  local look, n = P.look, w // F.pitch
  local all, nodes = n * F.pitch - F.gap, {}
  local box = K.ground(x, y - 2, all + 6, F.bar + 9, look, nodes)
  -- A reading the suite has no scale for, as the signal-to-noise ratio at some rates, stands without one: an empty scale
  -- would look like a poor reading.
  box.visible = function() return row.percent() ~= nil end
  P.nodes[#P.nodes + 1] = box
  nodes[1] = { type = "rectangle", x = 0, y = 2, w = all, h = F.bar, color = look.dim, filled = true }
  nodes[2] = { type = "rectangle", x = 0, y = 2, w = 1, h = F.bar, color = inkOf(P, row, look.line[3]), filled = true,
    visible = function() return (row.percent() or 0) > 0 end,
    size = function()
      local part = (row.percent() or 0) / 100
      return math.max(1, floor(n * part + 0.5)) * F.pitch - F.gap, F.bar
    end }
  nodes[3] = { type = "line", pts = cutOf(n, F), color = look.ground, thickness = F.gap }
  for i = 1, 2 do
    local at = i == 1 and row.warning or i == 2 and row.error
    if at and at > 0 and at < 100 then
      nodes[#nodes + 1] = { type = "rectangle", x = floor(all * at / 100), y = 0, w = 2, h = F.bar + 5, color = i == 1 and look.warning or look.critical, filled = true }
    end
  end
  return all
end

-- A text cut to its room, worked out anew only when it has changed: a name can be longer than its line. Lines that hand
-- their texts on to one another share `cut`, where each stands as it was cut once.
local function short(read, font, room, cut)
  local before, text = nil, ""
  return function()
    local now = read()
    if now ~= before then
      before, text = now, now and (cut and cut[now] or K.fitted(now, font, room)) or ""
      if cut and now then cut[now] = text end
    end
    return text
  end
end

--- The word at the left, the reading with its unit at the right.
local function line(P, x, to, base, row, ink)
  local look, font = P.look, P.size.small
  if row.unit ~= "" then
    P.text(x, base, row.unit, look.muted, to)
    to = to - K.width(" " .. row.unit, font) - 1
  end
  P.text(x, base, row.label, look.muted)
  x = x + K.width(row.label, font) + 6
  P.text(x, base, row.unit == "" and short(row.value, font, to - x) or row.value, ink or inkOf(P, row, look.text), to)
end

-- The least and the most of the flight carry a sign and not a word, which has room at every size: an angle down, an angle up.
-- `shown` answers whether there is a figure to it.
local function sign(P, x, base, most, shown)
  local s = P.size.ascent // 4
  local low, high = base - 2, base - 2 - s
  if most then low, high = high, low end
  P.line(P.look.muted, 2, { { x, high }, { x + s, low }, { x + 2 * s, high } })
  P.nodes[#P.nodes].visible = shown
  return x + 2 * s + 5
end

local function rule(P, x, to, y)
  P.line(P.look.rule, 2, { { x, y }, { to, y } })
end

-- A whole number for the digits out of a reading with `points` places behind its point.
local function whole(row, points)
  local by = 10 ^ (points or 0)
  return function()
    local value = row.number()
    return value and floor(value * by + 0.5) or nil
  end
end

local function digits(P, right, y, h, places, row, points)
  local look = P.look
  Digits.add(P.nodes, { right = right, y = y, h = h, places = places, mark = points, read = whole(row, points), color = inkOf(P, row, look.text),
    weak = look.dim, ground = look.ground })
end

-- Without the main pack nothing of it is measured any more: what is left on the wire is no reading, as on the main screen.
local function ofPack(P, row)
  local state, own = P.state, {}
  for name, value in pairs(row) do own[name] = value end
  own.value = function() return state.mainPowerLost == true and "-" or row.value() end
  own.level = row.level and function()
    if state.mainPowerLost ~= true then return row.level() end
    return nil
  end
  return own
end

-- The voltage of a cell on a scale of its own, from a little under the flight controller's minimum to the full cell, so that
-- a full pack fills it. Without these limits the suite's own scale stands.
local UNDER = 0.15
local function cellScale(by)
  local cell, crit, low, full = by.cell_voltage, by.cell_critical.number(), by.cell_low.number(), by.cell_full.number()
  if not (crit and low and full and full > crit) then return cell end
  local function place(volts) return math.max(0, math.min(100, 100 * (volts - crit + UNDER) / (full - crit + UNDER))) end
  return { level = cell.level, warning = place(low), error = place(crit), percent = function()
    local volts = cell.number()
    return volts and place(volts)
  end }
end

local DRAW = {}

-- The ring stands where it stood when it was pressed. Beside it the voltage of a cell between the flight controller's limits.
function DRAW.battery(P, F, size, look, page, v)
  local by, C = page.by, F.cell
  -- One page, one word on the pack: the ring says no more of it than the rows.
  if not by.capacity.number() then v.packSize = "" end
  if by.pack.value() == "-" then v.packName = "" end
  if by.cells.value() == "-" then v.packCells = "" end
  K.battery(P, size, look, v, v.phase == "postflight")
  P.cuts("ring")
  K.selector(P, size, look, v)
  local cell = by.cell_voltage
  P.text(C.x, C.base, cell.label, look.muted)
  digits(P, C.unit - 6, C.y, size.big, 4, cell, 2)
  P.text(C.unit, C.y + size.big, "V", look.muted)
  P.text(C.side, C.low, "@i18n(theme.min)@", look.muted)
  P.text(C.side, C.low, cell.lowest, look.text, F.r)
  P.text(C.side, C.high, "@i18n(theme.max)@", look.muted)
  P.text(C.side, C.high, cell.highest, look.text, F.r)
  local shown = cellScale(by)
  local all, font = scale(P, F, C.x, C.band, F.r - C.x, shown), size.small
  -- What the marks stand for: the full cell at the end, the others under their own as far as that leaves room.
  local free = C.x + all - K.width(by.cell_full.value(), font)
  P.text(free, C.marks, by.cell_full.value(), look.muted)
  for i, mark in ipairs({ by.cell_low, by.cell_critical }) do
    local at, text = i == 1 and shown.warning or i == 2 and shown.error, mark.value()
    if at and text ~= "-" then
      local wide = K.width(text, font)
      free = math.min(free - 6 - wide, C.x + floor(all * at / 100) - wide // 2)
      if free >= C.x then P.text(free, C.marks, text, i == 1 and look.warning or look.critical) end
    end
  end
  for i, id in ipairs({ "voltage", "pack", "profile", "cells", "capacity", "reserve" }) do
    local base = C.first + (i - 1) * F.step
    line(P, C.x, F.r, base, id == "voltage" and ofPack(P, by[id]) or by[id])
    rule(P, C.x, F.r, base + F.step - size.ascent - 3)
  end
end

-- What the helicopter hears at the left, what the radio hears at the right.
function DRAW.link(P, F, size, look, page)
  local by, L = page.by, F.link
  local function column(x, to, main, others)
    if main then
      P.text(x, L.base, main.label, look.muted)
      digits(P, to - K.width("%", size.small) - 8, L.y, size.big, 3, main)
      P.text(x, L.y + size.big, main.unit, look.muted, to)
      scale(P, F, x, L.band, to - x, main)
    end
    local base = L.first
    for _, row in ipairs(others) do
      line(P, x, to, base, row)
      -- The transmitter's power has none: a short bar would look poor where little power is good.
      if row.percent and row.id ~= "power" then scale(P, F, x, base + 7, to - x, row) end
      base = base + L.step
    end
  end
  local left, right = {}, {}
  for _, id in ipairs({ "rss1", "rss2", "rq_min" }) do left[#left + 1] = by[id] end
  for _, id in ipairs({ "trss", "snr", "power" }) do right[#right + 1] = by[id] end
  column(F.l, F.mid, by.rq, left)
  column(F.two, F.r, by.tq, right)
  rule(P, F.l, F.r, L.rate - size.ascent - 8)
  line(P, F.l, F.r, L.rate, by.rate)
end

-- What stands in the way of arming and what runs, beside what happened last.
function DRAW.status(P, F, size, look, page)
  local by, S, font = page.by, F.status, size.small
  local arming, arm = by.arming, by.arm
  P.nodes[#P.nodes + 1] = { type = "label", x = F.l, y = S.word, w = F.mid - F.l, font = MIDSIZE, align = LEFT,
    text = arm.value, color = inkOf(P, arming, look.text) }
  for i = 1, S.most do
    P.text(F.l, S.first + (i - 1) * S.line, short(function()
      -- The suite keeps the last reasons of a sensor that is silent: they count only while it says that they do.
      local list = arming.level() == "error" and arming.list()
      if not list then return i == 1 and arming.value() or nil end
      -- More of them than lines: the last line counts the rest.
      if i == S.most and list[i + 1] then return "+ " .. (#list - i + 1) end
      return list[i]
    end, font, F.mid - F.l), inkOf(P, arming, look.text))
  end
  for i, id in ipairs({ "model", "governor", "throttle", "esc" }) do
    local base = S.rows + (i - 1) * F.step
    rule(P, F.l, F.mid, base - size.ascent - 3)
    line(P, F.l, F.mid, base, by[id])
  end
  local x, cut = F.two + K.width("00:00:00", font) + 10, {}
  for i = 1, S.all do
    local base = S.events + (i - 1) * S.line
    -- Asked for once for the line, by its time.
    local time, words, level = page.events(i)
    P.text(F.two, base, function()
      time, words, level = page.events(i)
      return time or ""
    end, look.muted)
    P.text(x, base, short(function() return words end, font, F.r - x, cut),
      function() return level and level ~= "ok" and look[LEVELS[level]] or look.text end)
  end
end

-- A figure the flight has none of leaves its place empty. Answers the text, and whether there is one, for its sign.
local function blank(read)
  local text = ""
  local function ask()
    local value = read()
    text = value == "-" and "" or value
    return text
  end
  ask()
  return ask, function() return text ~= "" end
end

function DRAW.telemetry(P, F, size, look, page)
  local T, font = F.tile, size.small
  local w = (F.r - F.l + 12) // 4
  for i, row in ipairs(page.rows) do
    if row.id == "voltage" or row.id == "cell_voltage" then row = ofPack(P, row) end
    local x, top = F.l + (i - 1) % 4 * w, T.top + (i - 1) // 4 * T.h
    local to = x + w - 12
    rule(P, x, to, top)
    if row.unit ~= "" then P.text(x, top + T.base, row.unit, look.muted, to) end
    P.text(x, top + T.base, K.fitted(row.label, font, to - x - K.width(" " .. row.unit, font)), look.muted)
    P.nodes[#P.nodes + 1] = { type = "label", x = x, y = top + T.y, w = to - x, font = K.width(row.sample, MIDSIZE) <= to - x and MIDSIZE or STDSIZE,
      align = LEFT, text = row.value, color = inkOf(P, row, look.text) }
    if row.lowest then
      local text, shown = blank(row.lowest)
      P.text(sign(P, x, top + T.low, false, shown), top + T.low, text, look.muted)
    end
    if row.highest then
      local text, shown = blank(row.highest)
      sign(P, to - math.max(K.width(row.sample, font), K.width("88888", font)) - 2 * (size.ascent // 4) - 5, top + T.low, true, shown)
      P.text(x + w // 2 - 6, top + T.low, text, look.muted, to)
    end
  end
end

local function phaseOf(state)
  local mode = state.flightMode
  return (mode == "armed" or mode == "inflight") and "inflight" or (mode == "postflight" or mode == "offline") and "postflight" or "preflight"
end

return function(name)
  local M = {}
  local values, whose

  -- Only the ring needs the theme's own values, the rest asks the page.
  if name == "battery" then
    local seenBefore = K.seenBefore()

    function M.sources(_, state) return Values.sources("preflight", state or {}) end

    function M.renderKey(zone, state)
      if whose ~= state then values, whose = { known = {}, heard = {}, n = {}, t = {}, f = {} }, state end
      local phase = phaseOf(state)
      if phase ~= "postflight" then values.seen = seenBefore(state, phase)
      elseif values.phase ~= phase then values.seen = K.seenAfter(state) end
      if values.phase ~= phase then values.ids = nil end
      values.phase = phase
      return Values.battery(phase, state, values)
    end
  end

  function M.build(children, zone, state, ctx)
    local size, page = K.sizeFor(zone), ctx.page and ctx.page(name)
    local zw, zh = zone.w or LCD_W, zone.h or LCD_H
    local v = { n = {}, t = {}, seen = {} }
    if name == "battery" then
      if values and whose == state then
        values.ids = nil
        -- The page is kept when it is closed, and the screens after the flight may have seen more since.
        if values.phase == "postflight" and phaseOf(state) == "postflight" then
          for place in pairs(K.seenAfter(state)) do values.seen[place] = true end
        end
      end
      M.renderKey(zone, state)
      v = values
    end
    local look = K.lookOf(v.look or (Values.shape(state)))
    local all = {}
    if not size then
      children[#children + 1] = K.ground(0, 0, zw, zh, look, all)
      return children
    end
    K.prepare(size)
    children[#children + 1] = K.ground(0, 0, zw, zh, look, { K.ground((zw - size.w) // 2, (zh - size.h) // 2, size.w, size.h, look, all) })
    local P, F = K.painter(all, size, look, v), FORMS[size.h]
    P.state = state
    if page then DRAW[name](P, F, size, look, page, v) end
    -- The head: the page's name, and at the right the box that closes it.
    local b, y = size.buttons, size.strip.base
    local title = page and page.title or ""
    P.text(F.l, y, title, look.text)
    P.text(F.l + K.width(title, size.small) + 12, y, function() return state.rfConnected ~= true and "@i18n(widgets.dashboard.urban_disconnected):upper()@" or "" end, look.warning)
    K.box(P, size, look, F.close, look.accent, function() ctx.action("closeView") end)
    local p = b.side // 4
    local x0, y0, x1, y1 = F.close + p, b.y + p, F.close + b.side - p - 1, b.y + b.side - p - 1
    P.line(look.accent, 2, { { x0, y0 }, { x1, y1 } })
    P.line(look.accent, 2, { { x0, y1 }, { x1, y0 } })
    local under, s, c = size.lines[1][3][2], size.fade, look.line
    P.line(c[1], 2, { { F.l, under }, { F.l + s, under } })
    P.line(c[2], 2, { { F.l + s, under }, { F.l + 2 * s, under } })
    P.line(c[3], 2, { { F.l + 2 * s, under }, { F.close - 10, under } })
    return children
  end

  return M
end
