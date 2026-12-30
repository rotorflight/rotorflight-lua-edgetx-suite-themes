-- Draws the screen, the same in every phase: a line at the top, four rings, and below them the picture of the model beside
-- four tiles. Everything is laid out from the size of the zone. A smaller zone has the rings alone, as many as find room.
--
-- The tiles are drawn in lines: a line lets a press through to the button under it, a rectangle would swallow it.
local suite = ...
local Values = suite.load("values.lua")

local Screen = {}

local floor, max, min = math.floor, math.max, math.min
local BIG = LCD_W >= 800

-- What depends on the radio's letters, which go by the screen and not by the zone. `small` and `bold` are the heights of a line, `cap`
-- that of a large digit. `rings` is the height of the tiles with the rings in which four large digits stand inside; `ringW` and `ringH`
-- the least of one such tile, in which a title and five small digits do; `low` the least height of the two rows of tiles.
local M = BIG and { margin = 13, gap = 10, head = 52, small = 23, value = 42, bold = 27, cap = 31, thick = 13, air = 8, corner = 6, bar = 4, edge = 3,
  frame = 2, rings = 202, low = 106, ringW = 138, ringH = 148, fullW = 620, fullH = 350 }
  or { margin = 7, gap = 5, head = 30, small = 17, value = 29, bold = 20, cap = 23, thick = 6, air = 1, corner = 4, bar = 3, edge = 2,
  frame = 1, rings = 133, low = 73, ringW = 100, ringH = 95, fullW = 440, fullH = 216 }

local function label(nodes, x, y, w, text, color, font, align)
  nodes[#nodes + 1] = { type = "label", x = x, y = y, w = w, text = text, color = color, font = font, align = align }
end

--- `text` as far as it finds room, with an ellipsis where something had to go.
local function cut(text, room, font)
  if lcd.sizeText(text, font) <= room then return text end
  for last = #text - 1, 1, -1 do
    -- Not within a letter of more than one byte.
    local after = string.byte(text, last + 1)
    if after < 128 or after >= 192 then
      local short = string.sub(text, 1, last) .. "..."
      if lcd.sizeText(short, font) <= room then return short end
    end
  end
  return ""
end

local function line(nodes, color, thickness, ...)
  nodes[#nodes + 1] = { type = "line", x = 0, y = 0, w = 0, h = 0, pts = { ... }, color = color, thickness = thickness }
end

--- A filled area, as one line as thick as it is high.
local function area(nodes, x, y, w, h, color)
  local middle = y + floor(h / 2)
  line(nodes, color, h, { x, middle }, { x + w, middle })
end

--- A tile: its ground with cut corners, and the frame around it.
local function panel(nodes, x, y, w, h, color, frame)
  local c = M.corner
  local half = floor(c / 2)
  area(nodes, x + c, y, w - 2 * c, h, color)
  area(nodes, x + half, y + half, w - 2 * half, h - 2 * half, color)
  area(nodes, x, y + c, w, h - 2 * c, color)
  local r, b = x + w - 1, y + h - 1
  line(nodes, frame, M.frame, { x + c, y }, { r - c, y }, { r, y + c }, { r, b - c }, { r - c, b }, { x + c, b }, { x, b - c }, { x, y + c }, { x + c, y })
end

--- A place of the full screen that opens a page: a button in the colour of the ground, which the tiles are drawn over. EdgeTX
--- draws a frame around every button; four lines cover it.
local function place(nodes, ground, x, y, w, h, press)
  nodes[#nodes + 1] = { type = "button", x = x, y = y, w = w, h = h, color = ground, cornerRadius = 0, press = press }
  area(nodes, x, y, w, 3, ground)
  area(nodes, x, y + h - 3, w, 3, ground)
  area(nodes, x, y, 3, h, ground)
  area(nodes, x + w - 3, y, 3, h, ground)
end

--- Four bars side by side, `lit()` of them in the colour `color()`.
local function bars(nodes, look, x, y, w, h, rising, lit, color)
  local step = floor(w / 4)
  for i = 1, 4 do
    local high = rising and floor(h * i / 4) or h
    area(nodes, x + (i - 1) * step, y + h - high, step - 2, high, function() return i <= lit() and color() or look.track end)
  end
end

--- `text()` in the largest of `fonts` it finds room in, and cut in the smallest. A label has one font, so there is one for each,
--- and one of them speaks.
local function fitted(nodes, x, foot, w, text, color, fonts, align)
  local seen, said, use = nil, "", 1
  local function choose()
    local now = text()
    if now ~= seen then
      seen, use = now, 1
      while use < #fonts and lcd.sizeText(now, fonts[use]) > w do use = use + 1 end
      said = cut(now, w, fonts[use])
    end
    return said
  end
  for i = 1, #fonts do
    local _, h = lcd.sizeText("8", fonts[i])
    label(nodes, x, foot - h, w, function()
      local now = choose()
      return use == i and now or ""
    end, color, fonts[i], align)
  end
end

local function header(nodes, v, look, x, y, w, action)
  local h, small, margin = M.head, SMLSIZE, M.margin
  area(nodes, x, y, w, h, look.head)
  area(nodes, x, y + h - 1, w, 1, look.rule)
  local textY, smallY = y + floor((h - M.bold) / 2), y + floor((h - M.small) / 2)
  local left, right = x + margin, x + w - margin

  -- From the right: the transmitter's battery, the link, the profiles.
  local iconH, batteryW, linkW = floor(h * 0.46), floor(h * 0.75), floor(h * 0.8)
  local iconY, inset = y + floor((h - iconH) / 2), M.frame + 1
  local bx = right - batteryW - 3
  if action then
    local from = bx - margin - linkW - margin
    place(nodes, look.head, from, y, x + w - from, h - 2, function() action("openView:detail_link") end)
  end
  line(nodes, look.title, M.frame, { bx, iconY }, { bx + batteryW, iconY }, { bx + batteryW, iconY + iconH }, { bx, iconY + iconH }, { bx, iconY })
  area(nodes, bx + batteryW + M.frame, iconY + floor(iconH / 3), 2, floor(iconH / 3) + 1, look.title)
  bars(nodes, look, bx + inset + 1, iconY + inset + 1, batteryW - 2 * inset + 1, iconH - 2 * inset, false, function() return v.tx end,
    function() return v.txLow and look.warning or look.ok end)
  local lx = bx - margin - linkW
  bars(nodes, look, lx, iconY, linkW, iconH, true, function() return v.link end,
    function() return v.linkLevel == 2 and look.error or v.linkLevel == 1 and look.warning or look.ok end)

  if action then
    place(nodes, look.head, x, y, h + margin, h - 2, function() action("openView:menu") end)
    local bar, step = floor(h * 0.42), floor(h * 0.17)
    for i = -1, 1 do line(nodes, look.title, M.frame, { left, y + floor(h / 2) + i * step }, { left + bar, y + floor(h / 2) + i * step }) end
    left = left + bar + margin
  end
  -- The time in the middle; the name and the profiles have what is left on its two sides.
  local timeW = lcd.sizeText("00:00 h", MIDSIZE)
  local timeX = x + floor((w - timeW) / 2)
  label(nodes, timeX, y + floor((h - M.value) / 2), timeW, function() return v.time end, look.text, MIDSIZE, CENTER)
  fitted(nodes, left, textY + M.bold, timeX - left - 4, function() return v.name end, look.text, { BOLD, SMLSIZE }, LEFT)
  label(nodes, timeX + timeW, smallY, lx - margin - timeX - timeW, function() return v.profiles end, look.title, small, RIGHT)
end

--- One ring in its tile. A warning shows by a form as well as by a colour: the title stands on a filled strip then.
local function gauge(nodes, v, look, i, x, y, w, h, own)
  local at, thick, middle = v.ring[i], M.thick, x + floor(w / 2)
  panel(nodes, x, y, w, h, look.panel, look.line)
  local function strip()
    return at.level == 2 and look.error or at.level == 1 and look.warning or look.panel
  end
  if i == 1 or i == 4 then area(nodes, x + M.corner, y + M.frame, w - 2 * M.corner, M.small + M.bar, strip) end
  area(nodes, x + M.corner, y, w - 2 * M.corner, M.edge, i == 2 and look.accent or look.title)
  label(nodes, x, y + M.bar, w, function() return at.title end, function()
    return at.level == 2 and look.onError or at.level == 1 and look.onWarning or look.title
  end, SMLSIZE, CENTER)

  local top, bottom = y + M.bar + M.small + M.air, y + h - M.small - M.air
  local radius = min(floor((bottom - top) / 2), floor(w / 2) - M.corner)
  local cy = top + floor((bottom - top) / 2)
  -- The ring is empty from 0 to 0 and closed from 0 to 360, which the radio draws whole; between them it begins at the top.
  nodes[#nodes + 1] = { type = "arc", x = middle, y = cy, radius = radius, thickness = thick, bgColor = look.track, bgOpacity = 255, bgStartAngle = 0,
    bgEndAngle = 360,
    startAngle = function() return at.angle >= 360 and 0 or 270 end, endAngle = function() return at.angle >= 360 and 360 or 270 + at.angle end,
    color = function() return at.level == 2 and look.error or at.level == 1 and look.warning or own end }

  -- Large letters where four digits stand inside the ring with their corners, for each ring alike; else the bold ones.
  local inner, font, high = radius - thick, BOLD, M.bold
  local half, up = lcd.sizeText("9999", DBLSIZE) / 2, M.cap / 2 + 3
  if half * half + up * up <= inner * inner then font, high = DBLSIZE, select(2, lcd.sizeText("8", DBLSIZE)) end
  -- The unit below them, smaller where it would reach the ring.
  local unitFont, unitH = SMLSIZE, M.small
  half, up = lcd.sizeText("AMPS", SMLSIZE) / 2, high / 2 - 3 + unitH * 0.65
  if half * half + up * up > inner * inner then unitFont, unitH = TINSIZE, select(2, lcd.sizeText("8", TINSIZE)) end
  local ty = cy - floor(high / 2) - 3
  if i == 2 then
    -- A small helicopter can turn at five digits.
    fitted(nodes, middle - inner, ty + high, 2 * inner - 4, function() return at.text end, look.text, { font, BOLD, SMLSIZE }, CENTER)
  else
    label(nodes, middle - radius, ty, 2 * radius, function() return at.text end, look.text, font, CENTER)
  end
  label(nodes, middle - radius, ty + high - floor(unitH * 0.2), 2 * radius, function() return at.unit end, look.title, unitFont, CENTER)
  label(nodes, x + 2, y + h - M.small - 2, w - 4, function() return at.foot end, look.title, SMLSIZE, CENTER)
end

local function tile(nodes, v, look, i, x, y, w, h)
  local at, pad = v.tile[i], M.bar + M.corner + 2
  panel(nodes, x, y, w, h, look.low, look.line)
  area(nodes, x + M.frame, y + M.corner, M.bar, h - 2 * M.corner, look.accent)
  -- A low tile has smaller letters for both, one under the other as in a high one.
  local tall = h >= M.small + M.value - 4
  label(nodes, x + pad, y + 2, w - pad - 2, function() return at.title end, look.title, tall and SMLSIZE or TINSIZE, LEFT)
  local function color() return at.active and look.okText or look.text end
  fitted(nodes, x + pad, y + h - 1, w - pad - M.corner, function() return at.text end, color,
    tall and { MIDSIZE, BOLD, SMLSIZE, TINSIZE } or { BOLD, SMLSIZE, TINSIZE }, RIGHT)
end

local function model(nodes, v, look, x, y, w, h)
  panel(nodes, x, y, w, h, look.panel, look.line)
  local pad, foot = M.corner, M.bold + 4
  local fw, fh = w - 2 * pad, h - foot - pad
  area(nodes, x + pad, y + pad, fw, fh - 2, look.low)
  -- Where the blue of the suite's logo is hard to read on the ground, one that is all white (see README.md).
  local logo = look.whiteLogo and suite.dir .. "logo-white.png" or suite.logo(look.scheme)
  nodes[#nodes + 1] = { type = "image", x = x + 2 * pad, y = y + pad + 2, w = fw - 2 * pad, h = fh - 6, file = function() return v.picture or logo end }
  area(nodes, x + pad, y + h - foot, fw, 1, look.line)
  label(nodes, x, y + h - foot + 2, w, function() return v.flights end, look.text, BOLD, CENTER)
end

local function rings(nodes, v, look, x, y, w, h, columns, count)
  local gap, rows = M.gap, math.ceil(count / columns)
  local tw, th = floor((w - (columns - 1) * gap) / columns), floor((h - (rows - 1) * gap) / rows)
  local colors = { look.ok, look.accent, look.current, look.heat }
  for i = 1, count do
    local column, row = (i - 1) % columns, floor((i - 1) / columns)
    gauge(nodes, v, look, i, x + column * (tw + gap), y + row * (th + gap), tw, th, colors[i])
  end
  return tw
end

--- The whole screen.
local function whole(nodes, v, look, x, y, w, h, action)
  header(nodes, v, look, x, y, w, action)
  local gap, margin = M.gap, M.margin
  local left, top, inner = x + margin, y + M.head + gap, w - 2 * margin
  local rest = h - M.head - 2 * gap
  local upper = max(floor((rest - gap) * 0.56), min(M.rings, rest - gap - M.low))
  local lowerY, lower = top + upper + gap, rest - gap - upper
  local tw = floor((inner - 3 * gap) / 4)
  local rightX, th = left + 2 * (tw + gap), floor((lower - gap) / 2)
  if action then
    place(nodes, look.page, left, top, tw + 2, upper, function() action("openView:detail_battery") end)
    place(nodes, look.page, left + tw + gap, top, inner - tw - gap, upper, function() action("openView:detail_telemetry") end)
    place(nodes, look.page, rightX, lowerY, 2 * tw + gap, lower, function() action("openView:detail_status") end)
  end
  rings(nodes, v, look, left, top, inner, upper, 4, 4)
  model(nodes, v, look, left, lowerY, 2 * tw + gap, lower)
  for i = 1, 4 do
    tile(nodes, v, look, i, rightX + (i - 1) % 2 * (tw + gap), lowerY + floor((i - 1) / 2) * (th + gap), tw, th)
  end
end

--- A zone too small for a ring: the battery as a figure over a bar.
local function short(nodes, v, look, x, y, w, h)
  local at, fonts, font, high = v.ring[1], { DBLSIZE, MIDSIZE, BOLD, SMLSIZE, TINSIZE }, TINSIZE, 0
  for i = #fonts, 1, -1 do
    local tw, th = lcd.sizeText("100 %", fonts[i])
    if tw + 4 <= w and th + 6 <= h or i == #fonts then font, high = fonts[i], th end
  end
  -- As at a ring's title, a warning fills the ground: the bar has no length left where it matters most.
  area(nodes, x, y, w, h - 8, function() return at.level == 2 and look.error or at.level == 1 and look.warning or look.page end)
  label(nodes, x, y + floor((h - 6 - high) / 2), w, function() return at.text .. " " .. at.unit end, function()
    return at.level == 2 and look.onError or at.level == 1 and look.onWarning or look.text
  end, font, CENTER)
  area(nodes, x + 2, y + h - 6, w - 4, 4, look.track)
  nodes[#nodes + 1] = { type = "rectangle", x = x + 2, y = y + h - 6, w = w - 4, h = 4, filled = true, color = look.ok,
    size = function() return floor((w - 4) * at.angle / 360), 4 end }
end

-- What the keys do in full screen, as the pilot set them on the suite's page of the theme's settings.
local KEYS = { pageDown = "theme_key_page_down", pageUp = "theme_key_page_up", mdl = "theme_key_mdl", sys = "theme_key_sys", tele = "theme_key_tele" }
local ACTIONS = { menu = "openView:menu", suite_tool = "openTool", flight_log = "openTool:tools_flight_log_page", exit = "exitFullscreen" }

--- What a phase module returns: the readings it needs, the key and the build.
function Screen.phase(phase)
  -- This runs once for each widget and each load of the phase, so the values belong to that widget.
  local v = Values.new()
  local P = { sources = Values.sources(phase) }

  -- The first key is asked for in the pass that loads the phase, the dearest of a flight: the figures wait for the build,
  -- which has a pass of its own behind it.
  local loaded = false
  function P.renderKey(zone, state)
    if loaded then Values.update(phase, state, v) end
    loaded = true
    return (zone.w or 0) .. "x" .. (zone.h or 0)
  end

  function P.build(zone, state, ctx)
    if not v.time then Values.update(phase, state, v) end
    local look = suite.load("looks.lua")(state)
    local x, y, w, h = zone.x or 0, zone.y or 0, zone.w or LCD_W, zone.h or LCD_H
    local nodes = { { type = "rectangle", x = x, y = y, w = w, h = h, color = look.page, filled = true } }
    if ctx and type(ctx.keys) == "table" then
      ctx.keys.exit = "exitFullscreen"
      for key, option in pairs(KEYS) do ctx.keys[key] = ACTIONS[(state.themeConfig or {})[option]] end
    end
    if w >= M.fullW and h >= M.fullH then
      whole(nodes, v, look, x, y, w, h, ctx and ctx.action)
      return nodes
    end
    local gap = M.gap
    local columns, rows = min(4, floor((w - gap) / (M.ringW + gap))), min(4, floor((h - gap) / (M.ringH + gap)))
    if columns < 1 or rows < 1 then
      short(nodes, v, look, x, y, w, h)
      return nodes
    end
    -- Three beside each other would leave the fourth alone.
    if columns == 3 and rows > 1 then columns = 2 end
    rings(nodes, v, look, x + gap, y + gap, w - 2 * gap, h - 2 * gap, columns, min(4, columns * rows))
    return nodes
  end

  return P
end

return Screen
