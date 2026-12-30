-- Draws the screens. The frame is the same in every phase: the battery at the upper left with two
-- instruments under it, the headspeed and three voltages in the middle, the flight time and the model at
-- the right. A line a text stands on is `base`; the colours and their meanings are in the look files.
local suite = ...
local Values = suite.load("values.lua")
local Digits = suite.load("digits.lua")
local PLACES = suite.load("places.lua")
local Flight = suite.load("flight.lua")

local Screen = {}

local floor, cos, sin, rad = math.floor, math.cos, math.sin, math.rad

--- The layout for a zone: the largest that fits. A zone too small for any of them gets the short form
--- (`compact.lua`). The lowest text ends 14 px above the edge, so a zone under the radio's top bar has room.
local function sizeFor(zone)
  local w, h = zone.w or LCD_W, zone.h or LCD_H
  -- The radio picks its letters by the screen, not by the zone, so the layouts of one screen are no
  -- choice on another.
  if LCD_W >= 800 then
    if w >= 780 and h >= 454 then return suite.load("size_800x480.lua") end
    return nil
  end
  if w >= 470 and h >= 306 then return suite.load("size_480x320.lua") end
  if w >= 470 and h >= 262 then return suite.load("size_480x272.lua") end
  return nil
end

local function round(value)
  return floor(value + 0.5)
end

local function width(text, font)
  return (lcd.sizeText(text, font))
end

-- Where what stands in a button begins, across and down from the button's corner: behind EdgeTX's border and padding.
local function inset()
  if LCD_W >= 800 then return 10, 5 end
  return 8, 4
end

-- The gaps of every form of number. Those of the small ones are worked out as the file of a phase is loaded, the others
-- with the first key after the start (`prepare`): one pass alone would be near the limit.
local function cutDigits(h)
  Digits.cut(h, 3)
  Digits.cut(h, 4)
  Digits.cut(h, 4, 2)
end

-- The gaps of the numbers for one layout, in a pass ahead of the first build, so that the build has less to carry: with the
-- first key after the start, later with the list of the readings the suite asks for. Those of the dials stand in the size file.
local function prepare(size)
  if size.ready then return end
  cutDigits(size.big)
  cutDigits(size.little)
  size.ready = true
end

--- One build: where its nodes go and what they are drawn with. Everything stands in one box as large as
--- the layout, so the places are those of the size file. `into` sends what follows to another list, whose own corner is at
--- `x`, `y` of the layout: text, numbers and arcs are given in the layout's places all the same, what is drawn by
--- `line` or put into `nodes` directly takes `P.x` and `P.y` off by itself.
local function painter(all, size, look, v)
  local P = { nodes = all, look = look, v = v, size = size, x = 0, y = 0 }
  local nodes, ox, oy = all, 0, 0
  local font, ascent = size.small, size.ascent
  local values, figure = v.n, v.old and look.old or look.text
  P.figure = figure

  function P.into(list, x, y)
    nodes, ox, oy = list or all, x or 0, y or 0
    P.nodes, P.x, P.y = nodes, ox, oy
  end

  function P.line(color, thickness, pts)
    nodes[#nodes + 1] = { type = "line", pts = pts, color = color, thickness = thickness }
  end

  --- A small text on its line, from x on; with `to` it ends at that edge instead.
  function P.text(x, base, text, color, to)
    if to then
      nodes[#nodes + 1] = { type = "label", x = x - ox, y = base - ascent - oy, w = to - x, text = text, color = color, font = font, align = RIGHT }
    else
      nodes[#nodes + 1] = { type = "label", x = x - ox, y = base - ascent - oy, text = text, color = color, font = font, align = LEFT }
    end
  end

  --- A number in digits. A unit stands behind it on its line; `tag` is the word MIN or MAX above that.
  function P.number(key, right, y, h, places, o)
    o = o or {}
    Digits.add(nodes, { right = right - ox, y = y - oy, h = h, places = places, mark = o.mark, colon = o.colon, solid = o.solid,
      values = values, key = key, color = o.color or figure, weak = o.weak or look.dim, ground = look.ground })
    if o.unit then P.text(o.unit[1], y + h, o.unit[2], look.muted) end
  end

  function P.arc(x, y, r, from, to, color)
    nodes[#nodes + 1] = { type = "arc", x = x - ox, y = y - oy, radius = r + size.stroke // 2, thickness = size.stroke,
      startAngle = from, endAngle = to, color = color, bgOpacity = 0 }
  end

  function P.cuts(name)
    nodes[#nodes + 1] = { type = "line", pts = size.cuts[name], color = look.ground, thickness = size.gap }
  end

  --- What of a dial never moves, as a picture. It hides what lies under it, so it comes ahead of the digits and the texts.
  function P.dial(name)
    local at = size.dials[name]
    nodes[#nodes + 1] = { type = "image", x = at[1] - ox, y = at[2] - oy, w = at[3], h = at[4],
      file = suite.dir .. name .. "-" .. size.w .. "x" .. size.h .. "-" .. look.name .. ".png" }
  end

  --- A needle for a number: it turns when the number changes, and is dim while there is none.
  function P.needle(key, x, y, r, start, sweep, top)
    local hub, tip = { 0, 0 }, { 0, 0 }
    local pts, shown = { hub, tip }, false
    local function turn(value)
      local a = rad(start + sweep * math.max(0, math.min(value or 0, top)) / top)
      local c, s = cos(a), sin(a)
      hub[1], hub[2] = round(x - c * r / 5), round(y - s * r / 5)
      tip[1], tip[2] = round(x + c * r), round(y + s * r)
      shown = value
    end
    turn(values[key])
    local dim, accent = look.dim, v.old and look.old or look.accent
    local function color() return values[key] and accent or dim end
    nodes[#nodes + 1] = { type = "line", thickness = 3, color = color,
      pts = function() if values[key] ~= shown then turn(values[key]) end return pts end }
    nodes[#nodes + 1] = { type = "circle", x = x, y = y, radius = size.stroke // 2 + 1, filled = true, color = color }
  end

  --- The figures of a scale, each in the middle of its place.
  function P.scale(x, y, r, start, sweep, figures)
    local last = #figures - 1
    for i = 0, last do
      local a, text = rad(start + sweep * i / last), tostring(figures[i + 1])
      local w, h = lcd.sizeText(text, font)
      nodes[#nodes + 1] = { type = "label", x = round(x + cos(a) * r - w / 2), y = round(y + sin(a) * r - h / 2),
        text = text, color = look.muted, font = font, align = LEFT }
    end
  end

  return P
end

local TAGS = { min = "@i18n(theme.min)@", max = "@i18n(theme.max)@" }

local function unitOf(v, place)
  return place.heat and v.heatUnit or place.metres and v.metreUnit or place.unit
end

-- The thin angled lines that part the areas, weaker towards both ends.
local function frame(P, size, look, lines)
  local s, colors = size.fade, look.line
  for _, line in ipairs(lines) do
    local n = #line
    local x0, y0, x1, y1 = line[1][1], line[1][2], line[n][1], line[n][2]
    P.line(colors[1], 2, { { x0, y0 }, { x0 + s, y0 } })
    P.line(colors[2], 2, { { x0 + s, y0 }, { x0 + 2 * s, y0 } })
    P.line(colors[3], 2, { { x0 + 2 * s, y0 }, line[2], line[3], { x1 - 2 * s, y1 } })
    P.line(colors[2], 2, { { x1 - 2 * s, y1 }, { x1 - s, y1 } })
    P.line(colors[1], 2, { { x1 - s, y1 }, { x1, y1 } })
  end
end

-- What never moves and is no picture: the angled lines and the figures of the two dials. Their nodes are made once for each look
-- and put into every build as they are; EdgeTX only reads them.
local STILL = {
  lines = function(P, size, look) frame(P, size, look, size.lines) end,
  flight = function(P, size, look) frame(P, size, look, size.flight.lines) end,
  left = function(P, size, look)
    local a = size.left
    P.scale(a.x, a.y, a.text, 180, 90, a.figures)
  end,
  amp = function(P, size, look, scale)
    local a = size.amp
    -- On the small screens there is no room for a figure beside the needle: only the two ends are named, below it.
    if a.ends then
      P.text(a.x - a.ends[1], a.ends[2], "0", look.muted)
      P.text(a.x, a.ends[2], tostring(scale), look.muted, a.x + a.ends[1])
    else
      P.scale(a.x, a.y, a.text, 135, 270, a.figures[scale])
    end
  end,
}

-- Two angles at opposite corners of every place one can press in full screen, by the names of the places on a screen.
STILL.marks = function(P, size, look, names)
  local a, color = size.mark, look.line[2]
  for name in string.gmatch(names, "%a+") do
    local at = size.press[name]
    local x, y, x1, y1 = at[1] + 1, (at[5] or at[2]) + 1, at[1] + at[3] - 2, at[2] + at[4] - 2
    P.line(color, 2, { { x, y + a }, { x, y }, { x + a, y } })
    P.line(color, 2, { { x1, y1 - a }, { x1, y1 }, { x1 - a, y1 } })
  end
end
local PLACES_OF = { "battery link rows status", "battery link bands after" }

local function still(nodes, size, look, name, scale)
  local key = look.name .. name .. (scale or "")
  size.still = size.still or {}
  local list = size.still[key]
  if not list then
    list = {}
    STILL[name](painter(list, size, look, { n = {} }), size, look, scale)
    size.still[key] = list
  end
  table.move(list, 1, #list, #nodes + 1, nodes)
end

local function lookOf(name)
  return name == "light" and suite.load("look_light.lua") or suite.load("look_dark.lua")
end

--- Draws the still parts a screen of this phase needs ahead of its first build, see `prepare`. With the `first` key the two
--- dials are left to the build: the suite takes the readings in the same pass where the theme is chosen while a helicopter is
--- connected.
local function drawAhead(size, state, lines, first)
  local name, scale = Values.shape(state)
  local look, none = lookOf(name), {}
  still(none, size, look, lines)
  if lines ~= "flight" or size.flight.one then
    if not first then
      still(none, size, look, "left")
      still(none, size, look, "amp", scale)
    end
    still(none, size, look, "marks", PLACES_OF[lines == "flight" and 2 or 1])
  end
end

-- The length of a text without its last letter, which may be more than one byte.
local function utf8End(text)
  local last = #text
  while last > 1 and string.byte(text, last) >= 128 and string.byte(text, last) < 192 do last = last - 1 end
  return last - 1
end

-- A text wider than its box would go on in a second line, so a name is cut to its room, letter by letter.
local function fitted(name, font, room)
  if width(name, font) <= room then return name end
  while #name > 1 and width(name .. "..", font) > room do name = string.sub(name, 1, utf8End(name)) end
  return name .. ".."
end

--- A small place: its title at the left edge, the value and its unit at the right one.
local function field(P, key, x, right, base, after)
  local v, look, font = P.v, P.look, P.size.small
  local id = v.ids[key]
  local place = PLACES[id]
  if not place or not v.seen[id] then return end
  local unit = unitOf(v, place)
  local title = (after and place.tag and TAGS[place.tag] .. " " or "") .. place.title
  P.text(x, base, title, look.muted)
  if unit then
    P.text(right - width(unit, P.size.small) - 2, base, unit, look.muted)
    right = right - width(unit, P.size.small) - 2 - width(" ", P.size.small)
  end
  local t = v.t
  -- The name is in the key, so another one builds the screen anew.
  if id == "model" then t = { [key] = fitted(v.t[key] or "--", font, right - x - width(title, font) - 8) } end
  P.text(x, base, function() return t[key] or "--" end, P.figure, right)
end

--- The title right in front of the value: for two values side by side.
local LONGEST = { [2] = "88.88", [1] = "88.8" }
-- The room it takes, or nil where there is nothing to show; then its title, the room of the value and the unit.
local function roomBeside(P, key, after)
  local v, font = P.v, P.size.small
  local id = v.ids[key]
  local place = PLACES[id]
  if not place or not v.seen[id] then return nil end
  local unit = unitOf(v, place)
  local title = (after and place.tag and TAGS[place.tag] .. " " or "") .. place.title
  local slot = place.text and width(v.t[key] or "--", font) or width(place.longest or LONGEST[place.decimals] or "888", font)
  return width(title, font) + 5 + slot + (unit and width(" " .. unit, font) or 0) + 2, title, slot, unit
end

local function beside(P, key, x, right, base, after)
  local v, font = P.v, P.size.small
  local all, title, slot, unit = roomBeside(P, key, after)
  if not all or all > right - x then return x, right end
  if key == "info2" or key == "top" then x = right - all end
  P.text(x, base, title, P.look.muted)
  local t, to = v.t, x + width(title, font) + 5 + slot
  P.text(x + width(title, font), base, function() return t[key] or "--" end, P.figure, to)
  if unit then P.text(to + width(" ", font), base, unit, P.look.muted) end
  return x + all + 3, key == "info2" and x - 3 or right
end

local ARM = { armed = "@i18n(widgets.governor.ARMED)@", disarmed = "@i18n(widgets.dashboard.urban_disarmed):upper()@" }

-- The two buttons at the upper left, on the full screen only: the quick menu, and beside it the suite's
-- tool. Everything over a button is a line, since a line lets the press through and a rectangle takes it.
-- The area that takes the press is larger than the box that is drawn: it goes from the upper edge down to
-- `reach`. The tool is for a model that is not armed: that button is dim while it is, and asks for nothing
-- then by itself. Answers where the text of the line can begin.
local function box(P, size, look, x, color, press)
  local b = size.buttons
  local side, y = b.side, b.y
  P.nodes[#P.nodes + 1] = { type = "button", x = x - b.gap // 2, y = 0, w = side + b.gap, h = b.reach, color = look.ground, cornerRadius = 0, press = press }
  -- EdgeTX draws a border of its own around a button: one line in the colour of the ground lies over it.
  local l, r, low = x - b.gap // 2, x - b.gap // 2 + side + b.gap, b.reach
  P.line(look.ground, 2, { { l, 1 }, { r, 1 }, { r - 1, 1 }, { r - 1, low }, { r, low - 1 }, { l, low - 1 }, { l + 1, low - 1 }, { l + 1, 0 } })
  local x1, y1 = x + side - 1, y + side - 1
  P.line(color, 2, { { x + 1, y + 1 }, { x1, y + 1 }, { x1, y1 }, { x + 1, y1 }, { x + 1, y } })
end

local function buttons(P, size, look, ctx)
  local b, action, state = size.buttons, ctx.action, P.state
  local side, y = b.side, b.y
  box(P, size, look, b.x, look.muted, function() action("openView:menu") end)
  local pad, middle = side // 4, y + side // 2
  for i = -1, 1 do
    local at = middle + i * (side // 5)
    P.line(look.muted, 2, { { b.x + pad + 1, at }, { b.x + side - pad, at } })
  end

  local x = b.x + side + b.gap
  local function ink() return state.armed == true and look.dim or look.muted end
  box(P, size, look, x, ink, function() if state.armed ~= true then action("openTool") end end)
  local s = side // 5
  local gap = s // 2 + 1
  local x0, y0 = x + (side - 2 * s - gap) // 2, y + (side - 2 * s - gap) // 2 + s // 2
  for i = 0, 3 do
    local sx, sy = x0 + i % 2 * (s + gap), y0 + i // 2 * (s + gap)
    P.line(ink, s, { { sx, sy }, { sx + s, sy } })
  end
  return x + side + b.gap + 4
end

-- The button at the upper right that opens the page with the figures of the last flight and closes it again
-- (`after` is what a press asks for): three bars, each lit over another part.
local function flightButton(P, size, look, ctx, after)
  local b = size.buttons
  local x, y, side = size.flight.button, b.y, b.side
  box(P, size, look, x, look.accent, function() ctx.action(after) end)
  local s = side // 5
  for i, from in ipairs({ 1, 2, 1 }) do
    local at = y + s * (i + 0) + s // 2 + 1
    P.line(look.accent, 2, { { x + s * from + 1, at }, { x + s * (from + (i == 2 and 2 or 1)) + 1 + s // 2, at } })
  end
end

-- The transmitter's battery at the right end of the line at the top: a small battery and its voltage, in the colour of
-- a warning when it is low. Answers where the value beside it has to end.
local function sender(P, size, look, v, right)
  if not v.txKnown then return right end
  local s, font = size.strip, size.small
  local base, w, h = s.base, s.tx[1], s.tx[2]
  local function ink() return v.txLow and look.warning or look.text end
  local function rim() return v.txLow and look.warning or look.muted end
  P.text(right - width("V", font), base, "V", look.muted)
  local to = right - width(" V", font)
  local x, y = to - width(v.tx, font) - 6 - w, base - size.ascent + s.tx[3]
  P.text(x + w + 6, base, function() return v.tx end, ink, to)
  P.line(rim, 2, { { x, y }, { x + w, y }, { x + w, y + h }, { x, y + h }, { x, y - 1 } })
  P.line(rim, 2, { { x + w + 2, y + h // 3 }, { x + w + 2, y + h - h // 3 + 1 } })
  local level = { { x + 2, y + h // 2 }, { x + 3, y + h // 2 } }
  P.line(rim, h - 4, function()
    level[2][1] = x + 3 + floor((w - 6) * math.max(0, math.min(100, v.txPart)) / 100)
    return level
  end)
  return x - s.gap
end

local function strip(P, size, look, v, ctx, after)
  local s, font = size.strip, size.small
  local x, base = s.x, s.base
  if ctx and ctx.action then x = buttons(P, size, look, ctx) end
  -- The right end first: what is left of the line decides whether the word GOV finds room.
  local right = s.right
  if after and ctx and ctx.action and size.flight.button then
    flightButton(P, size, look, ctx, "openView:flight")
    right = size.flight.button - 6
  end
  right = sender(P, size, look, v, right)
  local arm, gap = width(ARM[v.arm] or "", font), math.min(14, s.gap)
  if v.profile then
    local title = "@i18n(widgets.dashboard.profile)@ "
    P.text(x, base, title, look.muted)
    P.text(x + width(title, font), base, function() return v.profile or "--" end, P.figure)
    x = x + width(title .. v.profile, font) + s.gap
  end
  if v.governor then
    local title = "@i18n(theme.governor)@ "
    -- The usual states have one room, so that nothing behind them moves from one to the next.
    local room = math.max(width(v.governor, font), v.governorRoom)
    -- The word GOV gives way before the arm state and the value at the right do.
    local ends = x + width(title, font) + room + s.gap
    if ends + width(ARM[v.arm] or ARM.disarmed, font) > s.room
      or math.max(s.arm, ends) + arm + gap + (roomBeside(P, "top", after) or 0) > right then title = "" end
    if title ~= "" then P.text(x, base, title, look.muted) end
    -- A longer state is drawn by the screen that has the room for it: until that stands, the word before it stays.
    local built, word = v.governed, v.governor
    P.text(x + width(title, font), base, function()
      if v.governed == built then word = v.governor or "--" end
      return word
    end, P.figure)
    x = x + width(title, font) + room + s.gap
  end
  -- A longer state of the governor pushes the next word on.
  local at = math.max(s.arm, x)
  if v.arm then P.text(at, base, ARM[v.arm], v.arm == "armed" and not v.old and look.text or look.muted) end
  beside(P, "top", at + arm + gap, right, base, after)
end

-- A box in the colour of the ground with others in it. In full screen EdgeTX lets a box scroll and draws bars over
-- it as soon as something reaches over its edge, as the lower arc of the throttle does with the empty part of its
-- circle: here nothing scrolls.
local function ground(x, y, w, h, look, children)
  return { type = "rectangle", x = x, y = y, w = w, h = h, color = look.ground, filled = true, scrollBar = false, scrollDir = 0, children = children }
end

-- A place one can press in full screen: a button in the colour of the ground, with what stands in it as its own children, since
-- the box of a number would take a press over a button but hands it on to what it is built into. EdgeTX puts the
-- children behind the button's border and padding (`inset`), and one box over all of it hides the border. `P.into`
-- ends it. In a zone there is no `ctx` and nothing can be pressed.
local function pressable(P, size, look, v, ctx, name, after)
  if not ctx or not ctx.action then return end
  local at = size.press[name]
  local x, y, w, h = at[1], at[2], at[3], at[4]
  local dx, dy = inset()
  local inner = { { type = "rectangle", x = -dx, y = -dy, w = w, h = h, color = look.ground, filled = true } }
  P.nodes[#P.nodes + 1] = { type = "button", x = x, y = y, w = w, h = h, color = look.ground, cornerRadius = 0,
    press = function() ctx.action(after) end, children = inner }
  P.into(inner, x + dx, y + dy)
end

-- On the small screens the box of a number reaches under what is beside it. So the numbers come first here, right behind the
-- picture with the unlit ring, then its lit part, then the units.
local function battery(P, size, look, v, after)
  local ring, used, fuel = size.ring, size.used, size.fuel
  P.dial("ring")
  -- Four places leave room on the left, so the unit keeps away from the ring; five need it all.
  local back = v.usedPlaces == 4 and used.back or 0
  if v.usedKnown then P.number("used", used.right - back, used.y, size.little, v.usedPlaces) end
  if v.fuelKnown then
    P.number("fuel", fuel.right, fuel.y, size.big, 3, { color = v.ring ~= "ok" and not v.old and look[v.ring] or nil })
  end
  -- The box of five places reaches over some blocks of the ring's picture: these are drawn once more.
  if v.usedKnown and v.usedPlaces == 5 and ring.over then P.arc(ring.x, ring.y, ring.r, ring.over[1], ring.over[2], look.dim) end
  if v.fuelKnown then
    local color = v.old and look.old or look[v.ring]
    P.arc(ring.x, ring.y, ring.r, 135, function() return 135 + v.lit * 15 end, color)
    P.nodes[#P.nodes].visible = function() return v.lit > 0 end
  end
  if v.usedKnown then P.text(used.unit - back, used.y + size.little, "mAh", look.muted) end
  if v.fuelKnown then
    P.text(fuel.unit, fuel.y + size.big, "%", look.muted)
    -- The level the flight went down to, which a pack that recovers may lie above.
    if after then P.text(fuel.unit, fuel.y + size.big - size.ascent - 3, TAGS.min, look.muted) end
  end
end

-- The battery profiles as a selector in the opening of the ring: six places, a number for each profile that is set up, a
-- dot for each that is not, and the one in use lit. The cells and the capacity stand below it, or above the level where the
-- screen has no room there; the pack's name in the ring, until the used capacity takes that place. In flight all of it is grey.
local function selector(P, size, look, v)
  if not v.packs then return end
  local s, font, flying = size.selector, size.small, v.phase == "inflight"
  local cx, base, side = size.ring.x, s.base, s.side
  local other, lit = flying and look.dim or look.muted, v.old and look.old or flying and look.muted or look.accent
  for i = 1, 6 do
    local x, on = cx + (2 * i - 7) * s.pitch // 2, i == v.pack
    if on then
      P.nodes[#P.nodes + 1] = { type = "rectangle", x = x - side // 2 - P.x, y = base - size.ascent - 1 - P.y, w = side, h = s.tall, color = lit, filled = true, rounded = 3 }
    end
    if on or string.find(v.packs, i, 1, true) then
      P.text(x - width(tostring(i), font) // 2, base, tostring(i), on and look.ground or other)
    else
      local at = base - size.ascent // 3 - P.y
      P.line(other, 3, { { x - 2 - P.x, at }, { x + 2 - P.x, at } })
    end
  end
  local spec = v.packCells .. (v.packCells ~= "" and v.packSize ~= "" and "  " or "") .. v.packSize
  if not s.above and v.packSize ~= "" then spec = spec .. " mAh" end
  if spec ~= "" and not (s.above and (flying or v.usedKnown)) then
    P.text(cx - width(spec, font) // 2, s.above or s.spec, spec, look.muted)
  end
  if v.packName ~= "" then
    local name = fitted(v.packName, font, s.room)
    P.text(cx - width(name, font) // 2, s.name, name, P.figure)
  end
end

local function instruments(P, size, look, v, after)
  local a, font = size.left, size.small
  local line = a.digits + size.little
  if v.seen.left then
    still(P.nodes, size, look, "left")
    P.needle("left", a.x, a.y, a.needle, 180, 90, 100)
    P.text(a.label, line, after and "@i18n(theme.link)@" or "@i18n(theme.throttle)@", look.muted)
    if after then P.text(a.label, line - size.ascent - 3, TAGS.min, look.muted) end
    P.number("left", a.right, a.digits, size.little, 3, { unit = { a.unit, "%" } })
  end
  a = size.amp
  if v.seen.amp then
    P.number("amp", a.right, a.digits, size.little, 3)
    still(P.nodes, size, look, "amp", v.scale)
    P.needle("amp", a.x, a.y, a.needle, 135, 270, v.scale)
    P.text(a.unit, a.digits + size.little, "A", look.muted)
    if after then P.text(a.tag[1], a.tag[2], TAGS.max, look.muted) end
  end
end

local function middle(P, size, look, v, after, ctx)
  pressable(P, size, look, v, ctx, "link", "openView:detail_link")
  local link, rpm, rows, font = size.link, size.rpm, size.rows, size.small
  if v.linkKnown then
    P.text(link.x, link.base, "@i18n(theme.link)@", look.muted)
    local y, all = link.base - floor(size.ascent * 0.36) - size.stroke // 2, link.pitch * 10 - (link.pitch - link.wide)
    local x = link.blocks - P.x
    y = y - P.y
    P.nodes[#P.nodes + 1] = { type = "rectangle", x = x, y = y, w = all, h = size.stroke, color = look.dim, filled = true }
    P.nodes[#P.nodes + 1] = { type = "rectangle", x = x, y = y, w = all, h = size.stroke, color = look[v.linkColor], filled = true,
      visible = function() return v.blocks > 0 end,
      size = function() return math.max(1, v.blocks * link.pitch - (link.pitch - link.wide)), size.stroke end }
    -- One line up and down through all the gaps.
    local pts, up, down = {}, y - 3, y + size.stroke + 3
    for i = 1, 9 do
      local gx = x + i * link.pitch - (link.pitch - link.wide) // 2
      pts[#pts + 1], pts[#pts + 2] = { gx, i % 2 == 1 and up or down }, { gx, i % 2 == 1 and down or up }
    end
    P.line(look.ground, link.pitch - link.wide, pts)
  end
  P.into()
  if after and size.flight.one then return end
  if v.seen.rpm then
    P.number("rpm", rpm.right, rpm.y, size.big, 4, { unit = { rpm.unit, "rpm" } })
    if after then P.text(rpm.tag[1], rpm.tag[2], TAGS.max, look.muted) end
  end
  pressable(P, size, look, v, ctx, "rows", "openView:detail_telemetry")
  local drawn, rules, units = false, {}, {}
  for i = 1, 3 do
    local key = "row" .. i
    local place = PLACES[v.ids[key]]
    local y = rows.y + (i - 1) * rows.step
    if place and v.seen[v.ids[key]] then
      local rule = rows.rule + (i - 1) * rows.step
      if not drawn then rules[#rules + 1] = rule end
      rules[#rules + 1] = rule + rows.step
      drawn = true
      P.text(rows.x, y + size.little, place.title, look.muted)
      if after and place.tag then P.text(rows.x, y + size.little - size.ascent - 1, TAGS[place.tag], look.muted) end
      P.number(key, rows.right, y, size.little, place.digits, { mark = place.point })
      units[y + size.little] = unitOf(v, place)
    else
      drawn = false
    end
  end
  P.into()
  -- Over the place and not in it: a long unit as dBm reaches over its edge, where it would be cut off.
  for base, unit in pairs(units) do P.text(rows.unit, base, unit, look.muted) end
  -- After the numbers, whose boxes reach under them on the small screens.
  for _, y in ipairs(rules) do P.line(look.rule, 2, { { rows.x, y }, { rows.to, y } }) end
end

local ARMING = { ready = "@i18n(theme.ready)@", blocked = "@i18n(theme.blocked)@" }

local function right(P, size, look, v, phase)
  local time, after = size.time, phase == "postflight"
  if phase == "preflight" then
    -- On the ground there is no flight time; whether the model can be armed stands in its place.
    if v.arming then
      local a = size.arming
      P.text(a.x, time.base, "@i18n(theme.arming)@", look.muted)
      P.nodes[#P.nodes + 1] = { type = "label", x = a.x, y = a.y, w = time.right - a.x, text = ARMING[v.arming], font = a.font,
        color = v.arming == "ready" and look.ok or look.warning, align = LEFT }
      if v.reasons ~= "" then
        P.nodes[#P.nodes + 1] = { type = "label", x = a.x, y = a.reasons, w = time.right - a.x, text = v.reasons, font = size.small,
          color = look.text, align = LEFT }
      end
    end
  else
    P.text(time.x, time.base, "@i18n(widgets.dashboard.flight_time)@" .. (v.hours and ", @i18n(theme.hours)@" or ""), look.muted)
    -- The time is the one figure that goes on without a link, so it keeps its colour.
    local live = not v.old or P.state.linkLostSeconds ~= nil
    P.number("time", time.right, time.y, size.big, 4, { mark = 2, colon = true, solid = 3,
      color = live and look.ok or nil, weak = live and look.dimOk or nil })
  end
  local one = after and size.flight.one
  if one then
    if v.f.watts then
      local base = size.info.base
      P.text(size.flight.info, base, TAGS.max .. " @i18n(theme.watts)@", look.muted)
      P.text(size.flight.info, base, v.f.watts, look.text, time.right)
    end
  elseif phase ~= "preflight" or v.reasons == "" then
    local x, to = beside(P, "info1", size.info.x, time.right, size.info.base, after)
    if not size.info.one then beside(P, "info2", x, to, size.info.base, after) end
  end

  local image = size.image
  local placeholder = suite.dir .. "heli-" .. size.picture .. "-" .. look.name .. ".png"
  local state = P.state
  if not one then
    P.nodes[#P.nodes + 1] = { type = "image", x = image.x, y = image.y, w = image.w, h = image.h,
      file = function()
        -- Without a picture of the model the suite hands over its own logo.
        local derived = state.derived
        return derived and derived.model_image_own and derived.model_image or placeholder
      end }
  end

  local foot = size.foot
  for i = 1, 3 do field(P, "line" .. i, foot.x, foot.right, foot.base + (i - 1) * foot.step, after) end
end

-- The red field of a link lost in flight, for a place of any size: the words and the time since then, in the largest of the
-- letters given that fits. The time goes on until the dashboard is ready again.
local function lostField(nodes, state, look, x, y, w, h, ...)
  local function lost() return state.linkLostSeconds ~= nil end
  nodes[#nodes + 1] = { type = "rectangle", x = x, y = y, w = w, h = h, color = look.badge, filled = true, rounded = 6, visible = lost }
  local words = "@i18n(theme.link_lost)@"
  for _, font in ipairs({ ... }) do
    -- `sizeText` answers the height of one line, whatever the text.
    local wide, high = lcd.sizeText(words, font)
    local two = high * 2 <= h
    if (two and wide or width(words .. " 000:00", font)) <= w - 8 and high <= h then
      local form, before, text = words .. (two and "\n" or " ") .. "%d:%02d", nil, ""
      nodes[#nodes + 1] = { type = "label", x = x + 4, y = y + (h - (two and 2 or 1) * high) // 2, w = w - 8, font = font, align = CENTER, color = look.onBadge,
        visible = lost, text = function()
          local seconds = state.linkLostSeconds
          if seconds ~= before then
            before, text = seconds, seconds and string.format(form, seconds // 60, seconds % 60) or ""
          end
          return text
        end }
      return
    end
  end
end

-- What is wrong stands in the free place under the voltages: an outline for a warning, a filled badge for
-- what cannot wait.
local function message(P, size, look, v, one, ctx)
  local m = one and size.flight.message or size.message
  pressable(P, size, look, v, ctx, one and "after" or "status", "openView:detail_status")
  -- A link lost in flight is said at once, by functions: the screen is built anew in grey only a moment later. A warning that
  -- stands gives way to it.
  local state, standing = P.state, nil
  if v.phase == "inflight" then
    lostField(P.nodes, state, look, m.x - P.x, m.y - P.y, m.w, m.h, size.small)
    standing = function() return state.linkLostSeconds == nil end
    if state.linkLostSeconds ~= nil then return end
  end
  if not v.word then return end
  if v.level < 2 then
    P.text(m.x, m.y + m.h // 2 + size.ascent // 3, function() return v.word or "--" end, look.muted, m.x + m.w)
    P.nodes[#P.nodes].visible = standing
    return
  end
  local filled = v.level == 3
  P.nodes[#P.nodes + 1] = { type = "rectangle", x = m.x - P.x, y = m.y - P.y, w = m.w, h = m.h, color = filled and look.badge or look.warning,
    filled = filled, rounded = 6, thickness = 2, visible = standing }
  local font = BOLD
  if width(v.word, font) > m.w - 8 then font = size.small end
  -- A text of the ESC's own can be longer than a line.
  local w, h = lcd.sizeText(v.word, font)
  if w > m.w - 8 then h = h * 2 end
  P.nodes[#P.nodes + 1] = { type = "label", x = m.x + 4 - P.x, y = m.y + (m.h - h) // 2 - P.y, w = m.w - 8, font = font, align = CENTER,
    color = filled and look.onBadge or look.warning, visible = standing, text = function() return v.word or "--" end }
end

-- After the flight on the large screen: what it reached, beside the instruments.
local function reached(P, size, look, v, ctx)
  local G, f = size.flight, v.f
  pressable(P, size, look, v, ctx, "bands", "openView:detail_telemetry")
  Flight.bands(P, G, f, Flight.LEFT, G.left.x, G.left.base)
  P.into()
  Flight.bands(P, G, f, Flight.RIGHT, G.right.x, G.right.base, f.cells)
  local p = G.pairs
  P.line(look.rule, 2, { { p.x, p.rule }, { p.right, p.rule } })
  Flight.pairs(P, G, f, p.x, p.right, p.base)
end

-- What the keys do in full screen, as the pilot set them on the suite's page of the theme's settings. A
-- key left on Nothing is not bound.
local KEYS = { pageDown = "theme_key_page_down", pageUp = "theme_key_page_up", mdl = "theme_key_mdl",
  sys = "theme_key_sys", tele = "theme_key_tele" }
local ACTIONS = { menu = "openView:menu", suite_tool = "openTool", flight_log = "openTool:tools_flight_log_page",
  exit = "exitFullscreen" }

local function bindKeys(ctx, config, page)
  if not ctx or type(ctx.keys) ~= "table" then return end
  ctx.keys.exit = "exitFullscreen"
  for key, option in pairs(KEYS) do ctx.keys[key] = config and ACTIONS[config[option]] or nil end
  -- Where the figures of the flight are a page of their own, PAGE > turns to it as long as the pilot has set
  -- nothing for the key, not even Nothing.
  if page and (not config or config[KEYS.pageDown] == nil) then ctx.keys.pageDown = "openView:flight" end
end

-- The values belong to one widget, and `state` is what is the widget's own. They stay with this file and not with
-- the module of a phase, which the suite makes anew when the flight begins: a place that was there on the ground is
-- still there then, with a dash if its reading is late. Every widget made anew brings a new `state`, so the oldest of
-- more than four goes from here. The module of a widget that stands holds on to its own, which its screen reads.
-- `keptPage` has those of the flight's page over the small screens.
local keptBefore, keptAfter, keptPage = { order = {} }, { order = {} }, { order = {} }

--- Answers the values of a widget out of `kept`, and holds on to the ones asked for last: should they have gone from there
--- for a fifth widget, they go in again.
local function keeper(kept)
  local mine, whose
  return function(state)
    local v = whose == state and mine or kept[state] or { seen = {}, known = {}, heard = {}, n = {}, t = {} }
    if not kept[state] then
      if #kept.order >= 4 then kept[table.remove(kept.order, 1)] = nil end
      kept.order[#kept.order + 1] = state
    end
    kept[state], mine, whose = v, v, state
    return v
  end
end

-- Another helicopter on the same radio model has other sensors. A new connection is told by the arm state that has
-- not been read yet, or by another name.
local function another(v, state)
  local model = state.derived and state.derived.model_name
  return v.arrived and state.armedSeen ~= true or v.model ~= nil and model ~= v.model
end

--- Lets go of what another helicopter has shown, and notes which one is there.
local function arrive(v, state)
  if another(v, state) then
    v.heard, v.spared = {}, nil
    -- The places are its own on the ground; in flight none of them goes.
    if v.phase == "preflight" then v.seen, v.known = {}, {} end
  end
  v.arrived, v.model = state.armedSeen == true, state.derived and state.derived.model_name
end

--- What a phase module returns: the readings it needs, the key and the build. `name` is "postflight", or nil for
--- the ground and the flight, where the state says which of the two screens stands (see init.lua).
function Screen.phase(name)
  local M = {}
  -- The zone is not known here, the screen is: a zone too small for a layout needs none of it.
  local whole = sizeFor({})
  if whole and not whole.ready then cutDigits(whole.little) end
  local after = name == "postflight"
  local kept = after and keptAfter or keptBefore

  -- Armed on the ground is the flight screen already, since the headspeed is what a pilot watches while the
  -- rotor spools up.
  local function phaseOf(state)
    if name then return name end
    local mode = state.flightMode
    return (mode == "armed" or mode == "inflight") and "inflight" or "preflight"
  end

  local done
  local function ahead(size, state, first)
    prepare(size)
    if after then Flight.cut(size.flight) end
    drawAhead(size, state, after and size.flight.one and "flight" or "lines", first)
    done = size
  end

  -- Asked once for each load of the theme, and a changed setting loads it anew.
  function M.sources(_, state)
    state = state or {}
    local size = sizeFor({ w = state.zoneW, h = state.zoneH })
    -- After the start the suite has much to do in this pass, and the first build is far off: `renderKey` sees to it then.
    if size and keptBefore[state] then ahead(size, state) end
    local v = kept[state]
    if v then
      v.spared = nil
      if not name and state.flightMode == "inflight" and not another(v, state) then
        v.spared = {}
        for source, heard in pairs(v.heard) do v.spared[source] = heard end
      end
    end
    return Values.sources(name or "preflight", state, v and v.spared)
  end

  local valuesOf = keeper(kept)

  -- Works out every value and the key that goes with them.
  local function update(zone, state)
    local v = valuesOf(state)
    local size = sizeFor(zone)
    v.compact, v.bands = size == nil, after and size and size.flight.one
    v.phase = phaseOf(state)
    arrive(v, state)
    v.key = (zone.w or 0) .. "x" .. (zone.h or 0) .. "|" .. Values.update(v.phase, state, v)
    return v.key
  end

  -- The suite loads this file and asks for the key in one pass, at the start of a flight and at its end, often with
  -- a telemetry read in it as well. So the first key is only a name for the build to come, which has a pass of its
  -- own and works the values out there; the name then goes on standing for the key of that build.
  local FIRST, waiting, built = "first", true, nil
  local armed, standing, zoned

  function M.renderKey(zone, state)
    local name = (zone.w or 0) .. "x" .. (zone.h or 0) .. FIRST
    if waiting then
      local size = sizeFor(zone)
      if size and done ~= size then ahead(size, state, true) end
      return name
    end
    -- The pass the model is disarmed in has the most to do of a whole flight, since the suite ends the flight's records then.
    -- So nothing is worked out in it: the screen stands as it is for this one pass, and the next one sees to it.
    local landing = armed == true and state.armed ~= true and zoned == name
    armed, zoned = state.armed, name
    if landing then return standing end
    local key = update(zone, state)
    standing = key == built and name or key
    return standing
  end

  function M.build(zone, state, ctx)
    local v = valuesOf(state)
    if waiting then
      v.ids = nil
      waiting, built = false, update(zone, state)
      standing = (zone.w or 0) .. "x" .. (zone.h or 0) .. FIRST
      armed, zoned = state.armed, standing
    end
    local size = sizeFor(zone)
    local look = lookOf(v.look)
    local zx, zy, zw, zh = zone.x or 0, zone.y or 0, zone.w or LCD_W, zone.h or LCD_H
    bindKeys(ctx, state.themeConfig, after and size and size.flight.button)
    local all = {}
    local nodes = { ground(zx, zy, zw, zh, look, all) }
    if not size then
      nodes[1].children = nil
      suite.load("compact.lua")(nodes, v, zx, zy, zw, zh, look)
      -- So small a place shows the loss and nothing else: no figure of before stays in sight.
      if v.phase == "inflight" then lostField(nodes, state, look, zx, zy, zw, zh, MIDSIZE, STDSIZE, SMLSIZE, TINSIZE) end
      return nodes
    end
    prepare(size)
    local inner = {}
    -- A zone a little lower than the layout cuts off only what is empty at both edges.
    all[1] = ground((zw - size.w) // 2, (zh - size.h) // 2, size.w, size.h, look, inner)
    local P = painter(inner, size, look, v)
    P.state = state
    local one = after and size.flight.one
    pressable(P, size, look, v, ctx, "battery", "openView:detail_battery")
    battery(P, size, look, v, after)
    selector(P, size, look, v)
    P.into()
    P.cuts("ring")
    -- Ahead of the places at their right, which reach over the corners of the pictures.
    if v.seen.left then P.dial("left") end
    if v.seen.amp then P.dial("amp") end
    -- Behind the battery, whose place begins right under the buttons.
    strip(P, size, look, v, ctx, after)
    -- Ahead of the rows, so that a long unit there stands over the picture and not under it.
    right(P, size, look, v, v.phase)
    middle(P, size, look, v, after, ctx)
    if one then reached(P, size, look, v, ctx) end
    -- Behind the places above, since the dial of the current and the angled lines reach over their edges. Arcs and lines let
    -- a press through.
    instruments(P, size, look, v, after)
    message(P, size, look, v, one, ctx)
    P.into()
    still(inner, size, look, one and "flight" or "lines")
    if v.marks and ctx and ctx.action then still(inner, size, look, "marks", PLACES_OF[one and 2 or 1]) end
    return nodes
  end

  return M
end

--- The page with the figures of the last flight, a view of the theme's own over the small screens. The large
--- screen has them on the screen after the flight itself, which this then draws.
function Screen.flightView()
  local after = Screen.phase("postflight")
  local valuesOf = keeper(keptPage)

  local V = {}

  function V.sources(zone, state)
    local size = sizeFor(zone or {})
    if size then
      prepare(size)
      Flight.cut(size.flight)
      drawAhead(size, state or {}, "flight")
    end
    return Values.sources("postflight", state or {})
  end

  -- The page stays open until it is closed. When the model is armed again, or a new flight controller connects,
  -- it shows the screen of that phase, so that it never covers the instruments of a flight.
  local other
  local function standing(state)
    local mode = state.flightMode
    if mode == "postflight" or mode == "offline" then return nil end
    other = other or Screen.phase()
    return other
  end

  function V.renderKey(zone, state)
    local screen = standing(state)
    if screen then return screen.renderKey(zone, state) end
    local v = valuesOf(state)
    v.bands = true
    v.key = Values.update("postflight", state, v)
    return v.key
  end

  function V.build(children, zone, state, ctx)
    local size, screen = sizeFor(zone), standing(state)
    if screen or not size or size.flight.one then
      screen = screen or after
      screen.renderKey(zone, state)
      for _, node in ipairs(screen.build(zone, state, ctx)) do children[#children + 1] = node end
      return
    end
    -- The suite builds a page that is opened before it asks for its key, and this file outlives a flight: the
    -- figures are taken anew for every build.
    local v = valuesOf(state)
    v.ids = nil
    V.renderKey(zone, state)
    prepare(size)
    local look = lookOf(v.look)
    local zx, zy, zw, zh = zone.x or 0, zone.y or 0, zone.w or LCD_W, zone.h or LCD_H
    local all = {}
    children[#children + 1] = ground(zx, zy, zw, zh, look, { ground((zw - size.w) // 2, (zh - size.h) // 2, size.w, size.h, look, all) })
    local P, G, f = painter(all, size, look, v), size.flight, v.f
    P.state = state
    still(all, size, look, "flight")
    local x, base = size.strip.x, size.strip.base
    local to = size.strip.right
    if ctx and ctx.action then
      x = buttons(P, size, look, ctx)
      flightButton(P, size, look, ctx, "closeView")
      to = G.button - 6
    end
    sender(P, size, look, v, to)
    P.text(x, base, function() return v.title or "--" end, look.text)
    -- The word that the link is gone stands beside it, since every figure here is final then.
    P.text(x + width(v.title, size.small) + 12, base, function() return v.matter == "gone" and v.word or "" end, look.muted)

    Flight.bands(P, G, f, Flight.LEFT, G.left.x, G.left.base)
    Flight.bands(P, G, f, Flight.RIGHT, G.right.x, G.right.base, f.cells)
    local p, t, u = G.pairs, G.time, G.used
    local below = Flight.pairs(P, G, f, p.x, p.right, p.base)
    if f.watts then
      P.text(p.x, below, TAGS.max .. " @i18n(theme.watts)@", look.muted)
      P.text(p.x, below, f.watts, look.text, p.right)
    end
    P.text(t.x, t.base, "@i18n(widgets.dashboard.flight_time)@" .. (v.hours and ", @i18n(theme.hours)@" or ""), look.muted)
    P.number("time", t.right, t.y, size.big, 4, { mark = 2, colon = true, solid = 3, color = look.ok, weak = look.dimOk })
    if v.seen.used then P.number("used", u.right, u.y, size.little, v.usedPlaces, { unit = { u.unit, "mAh" } }) end
  end

  return V
end

-- What the pages in detail (page.lua) are drawn with as well.
Screen.kit = { sizeFor = sizeFor, prepare = prepare, painter = painter, lookOf = lookOf, ground = ground, width = width, box = box,
  battery = battery, selector = selector, fitted = fitted,
  -- For a page: answers the places the main screen has seen a reading for, on the ground and in flight. It is that screen's
  -- own table, which the page goes on filling. The screen rests under an open page, so another helicopter is noticed here as
  -- well. The places after a flight do not count: its figures can be those of the helicopter before.
  seenBefore = function()
    local valuesOf = keeper(keptBefore)
    return function(state, phase)
      local v = valuesOf(state)
      v.phase = phase
      arrive(v, state)
      return v.seen
    end
  end,
  -- After the flight those of every screen count.
  seenAfter = function(state)
    local seen = {}
    for _, kept in ipairs({ keptBefore, keptAfter, keptPage }) do
      for name in pairs(kept[state] and kept[state].seen or {}) do seen[name] = true end
    end
    return seen
  end }

return Screen
