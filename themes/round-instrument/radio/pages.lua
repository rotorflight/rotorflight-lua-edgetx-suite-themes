-- The four pages in detail in the theme's own look: battery, link, status and telemetry. The readings, their words and their
-- verdicts come from the suite (`ctx.page`); here they are drawn, and held back where nobody has read them. Loaded when the
-- first of them is opened.
local suite = ...
local Screen = suite.load("screen.lua")
local Values = suite.load("values.lua")
local pen = Screen.pen
local label, line, width, cut = pen.label, pen.line, pen.width, pen.cut

local floor = math.floor

-- A reading's colour: good is no colour of its own, so what is not stands out.
local function colorOf(row, look, plain)
  local level = row.level
  if not level then return plain end
  return function()
    local now = level()
    return now == "error" and look.critical or now == "warning" and look.warning or plain
  end
end

-- The reading with its unit, joined anew only when it has changed.
local function withUnit(row, read)
  read = read or row.value
  if row.unit == "" then return read end
  local seen, said = nil, "-"
  return function()
    local now = read()
    if now ~= seen then seen, said = now, now == "-" and "-" or now .. " " .. row.unit end
    return said
  end
end

-- The unit on its own, for a figure in other letters; nothing where there is no reading.
local function unitOf(row)
  return function() return row.value() == "-" and "" or row.unit end
end

-- A reading that stands only while `holds` says so; a dash and no verdict else.
local function only(row, holds)
  local copy = {}
  for key, value in pairs(row) do copy[key] = value end
  copy.value = function() return holds() and row.value() or "-" end
  if row.percent then copy.percent = function() return holds() and row.percent() or nil end end
  if row.level then copy.level = function() return holds() and row.level() or nil end end
  return copy
end

-- The suite's fields stand at 0 until they are read, and stay there where no sensor sends them. For these a 0 is a reading
-- only while the sensor beside the field answers, whose name the page asks for (`sources`). The throttle's is Thr:
-- the suite's word throttle_percent answers that same field.
local SENSORS = {
  rpm = { "rpm", "Hspd" }, current = { "current", "Curr" }, throttle = { "throttlePercent", "Thr" },
  esc_temp = { "escTemp", "temp_esc" }, mcu_temp = { "mcuTemp", "temp_mcu" }, governor = { "governor", "Gov" },
}
-- And for these a 0 never is one: a voltage, and what was used, as under the ring.
local POSITIVE = { voltage = "voltage", cell_voltage = "voltage", bec_voltage = "bec_voltage", consumed = "consumedMah" }

-- Whether the reading `id` of the suite's state has been read. The field is asked, not the row: a row may be in Fahrenheit.
local function known(state, id)
  local pair = SENSORS[id]
  if pair then return state[pair[1]] ~= 0 or type(state.derived and state.derived[pair[2]]) == "number" end
  return POSITIVE[id] == nil or state[POSITIVE[id]] ~= 0
end

-- What a tile of the telemetry needs besides. Without the main pack nobody measures its level or a cell of it, and the
-- suite works the power out of current and voltage.
local BESIDES = {
  link = function(state) return state.rfConnected == true and Values.quality(state) ~= nil end,
  fuel = function(state) return state.mainPowerLost ~= true end,
  cell_voltage = function(state) return state.mainPowerLost ~= true end,
  watts = function(state) return state.watts ~= 0 or known(state, "current") and known(state, "voltage") end,
}

local function heard(row, state)
  local id, besides = row.id, BESIDES[row.id]
  return only(row, function() return known(state, id) and (besides == nil or besides(state)) end)
end

local function connected(state)
  return function() return state.rfConnected == true end
end

-- A link quality in per cent, and of now.
local function inPercent(state)
  return function() return state.rfConnected == true and Values.quality(state) ~= nil end
end

-- A text that may be longer than its room, cut anew only when it has changed.
local function fitted(read, room, font)
  local seen, said = nil, ""
  return function()
    local now = read()
    if now ~= seen then seen, said = now, cut(now, room, font) end
    return said
  end
end

-- The largest of `fonts` in which `text` finds room.
local function fontFor(text, room, fonts)
  for i = 1, #fonts - 1 do
    if width(text, fonts[i]) <= room then return fonts[i] end
  end
  return fonts[#fonts]
end

--- Ground, title and the box that closes the page. Answers the frame the page is drawn in, or nil on a screen without one.
local function frame(nodes, zone, state, ctx, title)
  local size, look = Screen.sizeFor(zone), Screen.lookFor(state)
  nodes[#nodes + 1] = { type = "rectangle", x = 0, y = 0, w = zone.w, h = zone.h, color = look.ground, filled = true }
  if not size then return nil end
  local ox, oy = floor((zone.w - size.w) / 2), floor((zone.h - size.h) / 2)
  local head, box = size.head, size.box.size
  label(nodes, ox + size.margin, oy + head.y, size.w - 2 * size.margin - box, title, look.text, head.bold, LEFT)
  -- What stands on a page without a link is from before it was lost.
  label(nodes, ox + size.margin + width(title, head.bold) + head.gap, oy + head.y, size.w / 2, function()
    return state.rfConnected == true and "" or "@i18n(widgets.dashboard.urban_disconnected):upper()@"
  end, look.muted, head.bold, LEFT)
  local x = ox + size.w - size.margin - box
  local y = { top = oy, box = oy + math.max(1, floor(head.y + (head.line - box) / 2)) }
  pen.button(nodes, x, y, size, look, look.muted, function() ctx.action("closeView") end)
  local inset = floor(box * 0.28)
  line(nodes, look.muted, 2, { x + inset, y.box + inset }, { x + box - 1 - inset, y.box + box - 1 - inset })
  line(nodes, look.muted, 2, { x + inset, y.box + box - 1 - inset }, { x + box - 1 - inset, y.box + inset })
  line(nodes, look.rule, 1, { ox + size.margin, oy + size.page.top }, { ox + size.w - size.margin, oy + size.page.top })
  return { nodes = nodes, state = state, look = look, size = size, page = size.page, ox = ox, oy = oy, small = size.small }
end

--- A ring for a reading with a bar: the arc in the colour of its verdict, the marks of its two limits.
local function ring(f, row, x, y, radius, thick)
  local nodes, look = f.nodes, f.look
  nodes[#nodes + 1] = { type = "arc", x = x, y = y, radius = radius, thickness = thick, startAngle = 135, endAngle = 405,
    color = look.track, bgOpacity = 0 }
  local percent = row.percent
  if not percent then return end
  local function angle() return 135 + floor((percent() or 0) * 2.7 + 0.5) end
  nodes[#nodes + 1] = { type = "arc", x = x, y = y, radius = radius, thickness = thick, startAngle = 135, endAngle = angle,
    bgOpacity = 0, visible = function() return angle() > 135 end, color = colorOf(row, look, look.accent) }
  for _, at in ipairs({ row.warning or false, row.error or false }) do
    if at then
      local a = math.rad(135 + at * 2.7)
      local dx, dy = math.cos(a), math.sin(a)
      line(nodes, look.muted, 2, { floor(x + dx * (radius + 3) + 0.5), floor(y + dy * (radius + 3) + 0.5) },
        { floor(x + dx * (radius + 9) + 0.5), floor(y + dy * (radius + 9) + 0.5) })
    end
  end
end

-- A figure in the middle of a ring with its unit behind it.
local function middle(f, row, x, y, font, unitFont, unitY, plain)
  local nodes, look = f.nodes, f.look
  local gap, unitWidth = 4, width(row.unit, unitFont)
  local seen, left, right = nil, x, x
  local function place()
    local text = row.value()
    if text ~= seen then
      seen = text
      local w = width(text, font)
      left = x - floor((w + (unitWidth > 0 and gap + unitWidth or 0)) / 2)
      right = left + w + gap
    end
  end
  place()
  nodes[#nodes + 1] = { type = "label", x = left, y = y, text = row.value, color = colorOf(row, look, plain or look.text), font = font,
    pos = function() place() return left, y end }
  if unitWidth > 0 then
    nodes[#nodes + 1] = { type = "label", x = right, y = unitY, text = unitOf(row), color = look.muted, font = unitFont,
      pos = function() place() return right, unitY end }
  end
end

--- One line of a column: the word at the left, the reading at the right. `sample` is the longest it gets.
local function entry(f, x, y, w, title, text, color, sample)
  local nodes, look, page = f.nodes, f.look, f.page
  local room = w - width(title, f.small) - 10
  local font = fontFor(sample, room, { page.rowFont, f.small, TINSIZE })
  local _, high = lcd.sizeText("0", font)
  local _, low = lcd.sizeText("0", f.small)
  label(nodes, x, y + floor((page.step - low) / 2), w, title, look.muted, f.small, LEFT)
  label(nodes, x, y + floor((page.step - high) / 2), w, fitted(text, room, font), color, font, RIGHT)
end

local function column(f, rows, x, y, w)
  local nodes, look, page = f.nodes, f.look, f.page
  for i, row in ipairs(rows) do
    local top = y + (i - 1) * page.step
    if i > 1 then line(nodes, look.rule, 1, { x, top }, { x + w, top }) end
    entry(f, x, top, w, row.title or row.label, row.text or withUnit(row), row.color or colorOf(row, look, look.text),
      row.long or row.sample .. (row.unit ~= "" and " " .. row.unit or ""))
  end
end

local PAGES = {}

function PAGES.battery(f, page)
  local by, look, p, nodes, size = page.by, f.look, f.page, f.nodes, f.size
  local r = size.ring
  local x, y = f.ox + p.ringX, f.oy + p.ringY
  local half = floor(r.picture / 2)
  nodes[#nodes + 1] = { type = "image", x = x - half, y = y - half, w = r.picture, h = r.picture,
    file = suite.dir .. "ring-" .. size.name .. "-" .. look.name .. ".png" }
  ring(f, by.level, x, y, r.radius, r.thick)
  local top = y - r.y
  label(nodes, x - r.radius, top + r.labelY, r.radius * 2, by.level.label, look.muted, f.small, CENTER)
  middle(f, by.level, x, top + r.valueY, size.hero, size.value, top + r.unitY)
  middle(f, by.cell_voltage, x, top + r.noteY, size.value, f.small, top + r.noteUnitY)
  -- What was used stands in the ring's foot, as on the screen of the flight.
  local used, capacity = only(by.used, function() return known(f.state, "consumed") end), by.capacity
  local whole = capacity.number() and capacity.value() .. " " .. capacity.unit or nil
  local seen, said = nil, "-"
  label(nodes, x - r.radius, top + r.footUnitY, r.radius * 2, function()
    local now = used.value()
    if now ~= seen then
      seen = now
      if now == "-" then said = whole or capacity.value() ~= "-" and capacity.value() or "" else said = now .. (whole and " / " .. whole or " " .. used.unit) end
    end
    return said
  end, look.text, f.small, CENTER)

  local cell = by.cell_voltage
  local rows = { by.profile, by.pack, by.cells, by.voltage,
    { title = "@i18n(theme.lowest_cell)@", text = withUnit(cell, cell.lowest), color = look.text, long = "4.20 V" },
    { title = by.cell_low.label, text = withUnit(by.cell_low), color = look.text, long = "3.50 V" },
    { title = by.cell_critical.label, text = withUnit(by.cell_critical), color = look.text, long = "3.30 V" },
    by.reserve }
  -- A pack nobody picked and a profile nobody has told need no line.
  local list = {}
  for _, row in ipairs(rows) do
    if not ((row == by.pack or row == by.profile) and row.value() == "-") then
      list[#list + 1] = row == by.pack and { title = "@i18n(theme.pack)@", text = row.value, color = look.text, long = row.value() } or row
    end
  end
  column(f, list, f.ox + p.colX, f.oy + p.colY, size.w - size.margin - p.colX)
end

function PAGES.link(f, page)
  local by, look, p, size = page.by, f.look, f.page, f.size
  local x = f.ox + p.ringX
  for i, row in ipairs({ only(by.rq, inPercent(f.state)), only(by.tq, connected(f.state)) }) do
    local y = f.oy + p.pairY[i]
    ring(f, row, x, y, p.pairR, p.pairThick)
    local _, high = lcd.sizeText("0", size.big)
    local _, low = lcd.sizeText("0", f.small)
    label(f.nodes, x - p.pairR, y - floor(high / 2) - floor(low * 0.3), 2 * p.pairR, row.value, colorOf(row, look, look.text), size.big, CENTER)
    label(f.nodes, x - p.pairR, y + floor(high / 2) - floor(low * 0.2), 2 * p.pairR, row.label .. ", " .. row.unit, look.muted, f.small, CENTER)
  end
  local list = {}
  for _, row in ipairs(page.rows) do
    -- The lowest of the flight stays, the rest is of now.
    if row == by.rq_min then list[#list + 1] = row
    elseif row ~= by.rq and row ~= by.tq then list[#list + 1] = only(row, connected(f.state)) end
  end
  column(f, list, f.ox + p.colX, f.oy + p.colY, size.w - size.margin - p.colX)
end

function PAGES.status(f, page)
  local by, look, p, size, nodes = page.by, f.look, f.page, f.size, f.nodes
  local x, w = f.ox + size.margin, p.halfW
  -- The arm state large, the three readings, and under them what stands in the way of arming, one reason to a line.
  local y = f.oy + p.colY
  label(nodes, x, y, w, by.arm.value, look.text, size.value, LEFT)
  local _, high = lcd.sizeText("0", size.value)
  local _, low = lcd.sizeText("0", f.small)
  local reasons, seen, head, said = by.arming, nil, "", ""
  -- Nothing stands there, and no heading, while nobody knows whether arming is blocked.
  local function why()
    local now = reasons.value()
    return now == "-" and "" or now
  end
  -- A governor's 0 is a state only where it was read; without a governor (mode 0) and as a mere limit (1) the mode says it.
  local function governed()
    local state = f.state
    return state.governorMode == 0 or state.governorMode == 1 or known(state, "governor")
  end
  -- A figure only while the model is armed; a word is none.
  local function throttled() return by.throttle.number() == nil or known(f.state, "throttle") end
  column(f, { only(by.governor, governed), only(by.throttle, throttled), by.esc }, x, y + high + 6, w)
  local under = y + high + 3 * p.step + 14
  -- The heading looks for both.
  label(nodes, x, under, w, function()
    local now = why()
    if now ~= seen then
      seen = now
      local list = reasons.list()
      local lines = {}
      for i = 1, math.min(list and #list or 0, p.reasons) do lines[i] = list[i] end
      if list and #list > p.reasons then lines[p.reasons] = "+ " .. (#list - p.reasons + 1) end
      head = now == "" and "" or list and "@i18n(widgets.dashboard.urban_arming_disabled)@" or reasons.label
      said = #lines > 0 and now ~= "" and table.concat(lines, "\n") or now
    end
    return head
  end, look.muted, f.small, LEFT)
  label(nodes, x, under + low, w, function() return said end, colorOf(reasons, look, look.text), f.small, LEFT)

  -- What happened last, the newest first, as many as find room.
  local ex = f.ox + size.w - size.margin - p.eventW
  local clock = width("88:88:88", f.small) + 10
  label(nodes, ex, y, p.eventW, "@i18n(theme.events)@", look.muted, f.small, LEFT)
  local first, step = y + low + 4, low + p.eventGap
  local rows = floor((f.oy + size.h - 2 - first) / step)
  local times, texts, inks = {}, {}, {}
  local function take(i)
    local time, words, level = page.events(i)
    times[i], texts[i] = time or "", words and cut(words, p.eventW - clock, f.small) or ""
    inks[i] = level == "error" and look.critical or level == "warning" and look.warning or look.text
  end
  for i = 1, rows do take(i) end
  -- The first line looks for all of them: as a rule one event has come in front, and the rest moves down as it stands.
  local newest, what = page.events(1)
  local function follow()
    local time, words = page.events(1)
    if time ~= newest or words ~= what then
      local second, before = page.events(2)
      if second == newest and before == what then
        for i = rows, 2, -1 do times[i], texts[i], inks[i] = times[i - 1], texts[i - 1], inks[i - 1] end
        take(1)
      else
        for i = 1, rows do take(i) end
      end
      newest, what = time, words
    end
    return times[1]
  end
  for i = 1, rows do
    local top = first + (i - 1) * step
    label(nodes, ex, top, clock, i == 1 and follow or function() return times[i] end, look.muted, f.small, LEFT)
    label(nodes, ex + clock, top, p.eventW - clock, function() return texts[i] end, function() return inks[i] end, f.small, LEFT)
  end
end

function PAGES.telemetry(f, page)
  local look, p, size, nodes = f.look, f.page, f.size, f.nodes
  local columns, rows = 4, 3
  local w, h = floor((size.w - 2 * size.margin) / columns), floor((size.h - p.top - 4) / rows)
  local _, low = lcd.sizeText("0", f.small)
  local _, high = lcd.sizeText("0", size.value)
  for i, row in ipairs(page.rows) do
    if i > columns * rows then break end
    row = heard(row, f.state)
    local at, down = (i - 1) % columns, floor((i - 1) / columns)
    local x, y = f.ox + size.margin + at * w, f.oy + p.top + down * h
    if at == 0 and down > 0 then line(nodes, look.rule, 1, { x, y }, { x + columns * w, y }) end
    local room = w - 10
    -- The unit stands with the title, as beside the ring.
    local title = row.unit == "" and row.label or row.label .. ", " .. row.unit
    local font = width(row.sample, size.value) <= room and size.value or STDSIZE
    local top = y + floor((h - 2 * low - high) / 2)
    label(nodes, x, top, room, title, look.muted, width(title, f.small) <= room and f.small or TINSIZE, LEFT)
    label(nodes, x, top + low, room, row.value, colorOf(row, look, look.text), font, LEFT)
    if row.lowest or row.highest then
      local lowest, highest, a, b, said = row.lowest, row.highest, nil, nil, ""
      label(nodes, x, top + low + high, room, function()
        local least, most = lowest and lowest() or "", highest and highest() or ""
        if least ~= a or most ~= b then
          a, b = least, most
          -- Nothing kept yet is nothing to show.
          if (least == "-" or least == "") and (most == "-" or most == "") then said = ""
          elseif lowest and highest then said = least .. " / " .. most
          else said = lowest and "@i18n(theme.min)@ " .. least or "@i18n(theme.max)@ " .. most end
        end
        return said
      end, look.muted, f.small, LEFT)
    end
  end
end

--- The module of the page `name`, for a view in init.lua.
return function(name)
  local M = {}
  -- The page itself asks for what it reads; these tell a 0 from what nobody has read.
  local asks = name == "status" and { "Gov", "Thr" } or name == "telemetry" and { "Hspd", "Curr", "Thr", "temp_esc", "temp_mcu" }
  if asks then
    function M.sources() return asks end
  end

  function M.build(children, zone, state, ctx)
    local page = ctx.page(name)
    local f = frame(children, zone, state, ctx, page and page.title or "")
    if page and f then PAGES[name](f, page) end
    return children
  end
  return M
end
