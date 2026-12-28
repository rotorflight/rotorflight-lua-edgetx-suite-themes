-- Draws the screens. The frame is the same in every phase: the ring in the middle, one large value
-- on each side of it, four values under it and, on the large screen, four small ones under those.
local suite = ...
local Values = suite.load("values.lua")
local Status = suite.load("status.lua")
local PLACES = suite.load("places.lua")
local OPTIONS = suite.load("options.lua")

local Screen = {}

local floor, cos, sin, rad = math.floor, math.cos, math.sin, math.rad

--- The layout for a zone: the largest that fits. A zone too small for any of them gets the short
--- form (`compact.lua`).
local function sizeFor(zone)
  local w, h = zone.w or LCD_W, zone.h or LCD_H
  -- The radio picks its letters by the screen, not by the zone, so the layouts of one screen are no
  -- choice on another.
  if LCD_W >= 800 then
    if w >= 780 and h >= 432 then return suite.load("size_800x480.lua") end
    return nil
  end
  if w >= 470 and h >= 310 then return suite.load("size_480x320.lua") end
  if w >= 470 and h >= 266 then return suite.load("size_480x272.lua") end
  return nil
end

local function lookOf(name)
  if name == "light" then return suite.load("look_light.lua") end
  return suite.load("look_dark.lua")
end

-- A function on the screen always answers with a text: the figures change a pass before the screen is
-- built anew, and a text that is nil would end the widget.
local function label(nodes, x, y, w, text, color, font, align)
  nodes[#nodes + 1] = { type = "label", x = x, y = y, w = w, text = text, color = color, font = font, align = align }
end

local function line(nodes, color, thickness, ...)
  nodes[#nodes + 1] = { type = "line", x = 0, y = 0, w = 0, h = 0, pts = { ... }, color = color, thickness = thickness }
end

local function width(text, font)
  return (lcd.sizeText(text, font))
end

--- A figure with its unit behind it. The unit moves only when the figure gets longer or shorter:
--- the radio's figures are all of one width.
local function measured(v, place, x, y, w, unit, color, font, align, unitColor, unitFont, unitY, gap, nodes)
  local length, right = -1, x + w
  label(nodes, x, y, w, function() return v[place] or "--" end, color, font, align)
  if not unit then return end
  nodes[#nodes + 1] = { type = "label", x = x, y = unitY, text = unit, color = unitColor, font = unitFont,
    pos = function()
      local text = v[place] or "--"
      if #text ~= length then
        length = #text
        right = x + width(text, font) + gap
      end
      return right, unitY
    end }
end

--- The same, both together in the middle of the ring.
local function centred(v, place, cx, y, unit, color, font, unitColor, unitFont, unitY, gap, nodes)
  local length, left, right = -1, cx, cx
  local unitWidth = width(unit, unitFont)
  local function place2()
    local text = v[place] or "--"
    if #text ~= length then
      length = #text
      local w = width(text, font)
      left = cx - floor((w + gap + unitWidth) / 2)
      right = left + w + gap
    end
  end
  place2()
  nodes[#nodes + 1] = { type = "label", x = left, y = y, text = function() return v[place] or "--" end, color = color, font = font,
    pos = function() place2() return left, y end }
  nodes[#nodes + 1] = { type = "label", x = right, y = unitY, text = unit, color = unitColor, font = unitFont,
    pos = function() place2() return right, unitY end }
end

-- The two marks on the ring, with their per cent beside them.
local function mark(nodes, ox, oy, size, look, percent, withText)
  local ring = size.ring
  local angle = rad(135 + percent * 2.7)
  local dx, dy = cos(angle), sin(angle)
  local x, y = ox + ring.x, oy + ring.y
  local inner, outer = ring.tick[1], ring.tick[2]
  line(nodes, look.muted, ring.tickWidth,
    { floor(x + dx * inner + 0.5), floor(y + dy * inner + 0.5) },
    { floor(x + dx * outer + 0.5), floor(y + dy * outer + 0.5) })
  if not withText then return end
  local text = percent .. ""
  local w, h = lcd.sizeText(text, size.small)
  label(nodes, floor(x + dx * ring.tickText - w / 2 + 0.5), floor(y + dy * ring.tickText - h / 2 + 0.5), w + 2, text,
    look.muted, size.small, LEFT)
end

--- A place of the full screen that opens a view in detail: a button in the ground's own colour under what is drawn there.
--- Pictures, arcs, lines and texts let a press through, a rectangle does not. `hidden`: a picture covers the frame EdgeTX
--- draws around a button; elsewhere a line does.
local function place(nodes, look, x, y, w, h, press, hidden)
  nodes[#nodes + 1] = { type = "button", x = x, y = y, w = w, h = h, color = look.ground, cornerRadius = 0, press = press }
  if hidden then return end
  line(nodes, look.ground, 2, { x, y + 1 }, { x + w - 1, y + 1 }, { x + w - 1, y + h - 1 }, { x + 1, y + h - 1 }, { x + 1, y })
end

--- The quiet sign of such a place: two thin angles, at its upper left and its lower right corner.
local function corners(nodes, size, look, x1, y1, x2, y2)
  local arm = size.corner
  line(nodes, look.corner, 1, { x1, y1 + arm }, { x1, y1 }, { x1 + arm, y1 })
  line(nodes, look.corner, 1, { x2, y2 - arm }, { x2, y2 }, { x2 - arm, y2 })
end

-- The word at the top right. Its form says as much as its colour: a tick for good, an outline for a
-- warning, a filled badge for what cannot wait.
local function verdict(nodes, v, x, y, size, look)
  if not v.word then return end
  local head, built = size.head, v.level
  -- The word changes a pass before its form is drawn anew: one of another weight waits for that, and the
  -- form of the one before goes at once.
  local function stands() return v.word ~= nil and v.level == built end
  local function text() return stands() and v.word or "" end
  if v.level == 0 then
    label(nodes, x - 260, y, 260, text, look.muted, head.bold, RIGHT)
    return
  end
  local w = width(v.word, head.bold)
  if v.level == 1 then
    label(nodes, x - w - 4, y, w + 4, text, look.ok, head.bold, RIGHT)
    local s = head.line / 27
    local ix, iy = x - w - 14 - floor(18 * s), y + floor(head.line / 2)
    line(nodes, function() return stands() and look.ok or look.ground end, s < 0.9 and 3 or 4, { ix, iy + 1 }, { ix + floor(6 * s), iy + floor(7 * s) },
      { ix + floor(17 * s), iy - floor(5 * s) })
    return
  end
  -- Drawn in lines, which let a press through; the corners are cut, as small as they are.
  local pad = floor(head.line * 0.45)
  local filled = v.level == 3
  local left, top, foot = x - w - 2 * pad, math.max(0, y - 3), y + head.line + 3
  if filled then
    local middle, high = floor((top + foot) / 2), foot - top
    local function color() return stands() and look.badge or look.ground end
    line(nodes, color, high, { left + 2, middle }, { x - 2, middle })
    line(nodes, color, high - 4, { left, middle }, { x, middle })
  else
    line(nodes, function() return stands() and look.warning or look.ground end, 2, { left + 4, top + 1 }, { x - 4, top + 1 }, { x - 1, top + 4 },
      { x - 1, foot - 4 }, { x - 4, foot - 1 }, { left + 4, foot - 1 }, { left + 1, foot - 4 }, { left + 1, top + 4 }, { left + 4, top + 1 })
  end
  label(nodes, x - w - pad - 4, y, w + 4, text, filled and look.onBadge or look.warning, head.bold, RIGHT)
end

local ARM = { armed = "@i18n(widgets.governor.ARMED)@", disarmed = "@i18n(widgets.dashboard.urban_disarmed):upper()@" }

--- One button of the full screen: a box drawn in lines over an area in the ground's own colour, which is
--- larger than the box and takes the press. Lines, since a line lets the press through to the button and
--- a rectangle does not. EdgeTX draws a frame around every button; four lines cover it.
local function button(nodes, x, y, size, look, ink, press)
  local box, half = size.box.size, floor(size.box.gap / 2)
  local ax, ay, aw, ah = x - half, y.top, box + 2 * half, size.box.press
  nodes[#nodes + 1] = { type = "button", x = ax, y = ay, w = aw, h = ah, color = look.ground, cornerRadius = 0, press = press }
  line(nodes, look.ground, 2, { ax, ay + 1 }, { ax + aw, ay + 1 })
  line(nodes, look.ground, 2, { ax, ay + ah - 1 }, { ax + aw, ay + ah - 1 })
  line(nodes, look.ground, 2, { ax + 1, ay }, { ax + 1, ay + ah })
  line(nodes, look.ground, 2, { ax + aw - 1, ay }, { ax + aw - 1, ay + ah })
  local x2, y1, y2 = x + box - 1, y.box, y.box + box - 1
  line(nodes, ink, 2, { x, y1 }, { x2, y1 })
  line(nodes, ink, 2, { x, y2 }, { x2, y2 })
  line(nodes, ink, 2, { x, y1 }, { x, y2 })
  line(nodes, ink, 2, { x2, y1 }, { x2, y2 })
end

--- The two buttons at the left end of the header, in full screen only: the quick menu, and the suite's
--- tool, which the suite does not open while the model is armed, so its button is grey then. Answers
--- where the header goes on.
local function buttons(nodes, v, state, ox, oy, size, look, action)
  local box, head = size.box.size, size.head
  local x = ox + size.margin
  local y = { top = oy, box = oy + math.max(1, floor(head.y + (head.line - box) / 2)) }
  button(nodes, x, y, size, look, look.muted, function() action("openView:menu") end)
  local bar, thick = floor(box * 0.52), box >= 30 and 3 or 2
  local left, step = x + floor((box - bar) / 2), floor(box * 0.21)
  for i = -1, 1 do
    local ly = y.box + floor(box / 2) + i * step
    line(nodes, look.muted, thick, { left, ly }, { left + bar, ly })
  end

  x = x + box + size.box.gap
  local function ink() return v.arm == "armed" and look.rule or look.muted end
  -- The suite asks the arm state anew, and takes one that is missing for a moment as disarmed; here the
  -- button does nothing while the model is armed, also before it is drawn grey.
  button(nodes, x, y, size, look, ink, function()
    if v.arm ~= "armed" and state.armed ~= true then action("openTool") end
  end)
  -- Four squares, each a short line as thick as it is long.
  local side, between = floor(box * 0.24), math.max(2, floor(box * 0.12))
  local first = floor((box - 2 * side - between) / 2)
  for i = 0, 1 do
    for j = 0, 1 do
      local sx = x + first + i * (side + between)
      local sy = y.box + first + j * (side + between) + floor(side / 2)
      line(nodes, ink, side, { sx, sy }, { sx + side, sy })
    end
  end
  return x + box + size.box.gap + 4 - ox
end

local function header(nodes, v, state, ox, oy, size, look, ctx)
  local head = size.head
  local x, y = ox + size.margin, oy + head.y
  local taken = v.word and width(v.word, head.bold) + 40 or 0
  local edge = ox + size.w - size.margin
  if ctx and ctx.action then
    x = ox + buttons(nodes, v, state, ox, oy, size, look, ctx.action)
    -- The word's place opens the status, also while no word stands there.
    taken = math.max(taken, head.place)
    place(nodes, look, edge - taken, oy, taken + size.margin, head.placeH, function() ctx.action("openView:detail_status") end)
    if v.marks then corners(nodes, size, look, edge - taken + 2, oy + 3, ox + size.w - 4, oy + head.placeH - 3) end
  end
  local arm = v.arm and ARM[v.arm]
  local armWidth = arm and width(arm, head.bold) or 0
  local w = width("@i18n(theme.tx)@ 88.8 V", size.small)
  -- The transmitter's own battery, beside the word; amber when it is low. A report of the ESC so long that the arm state
  -- would run into it takes its place.
  if v.tx and x + armWidth + 4 <= edge - taken - head.txGap - w then
    label(nodes, edge - taken - head.txGap - w, oy + head.txY, w, function() return v.tx or "" end,
      function() return v.txLow and look.warning or look.muted end, size.small, RIGHT)
    taken = taken + head.txGap + w
  end
  local room = ox + size.w - size.margin - taken - armWidth - head.gap - x
  local nameWidth = width(v.name, head.font)
  -- A long name gives way: the arm state and the word at the right are worth more.
  if nameWidth <= room then
    label(nodes, x, y, nameWidth + 4, v.name, look.text, head.font, LEFT)
    x = x + nameWidth + head.gap
  end
  if arm then label(nodes, x, y, armWidth + 4, arm, v.arm == "armed" and look.text or look.muted, head.bold, LEFT) end
  verdict(nodes, v, ox + size.w - size.margin, y, size, look)
end

local function dial(nodes, v, phase, ox, oy, size, look, text, action)
  local ring = size.ring
  local x, y = ox + ring.x, oy + ring.y
  local half = floor(ring.picture / 2)
  if action then
    local reach = ring.radius
    place(nodes, look, x - reach, y - reach, 2 * reach, math.min(2 * reach, oy + size.row.ruleY - y + reach),
      function() action("openView:detail_battery") end, true)
  end
  nodes[#nodes + 1] = { type = "image", x = x - half, y = y - half, w = ring.picture, h = ring.picture,
    file = suite.dir .. "ring-" .. size.name .. "-" .. look.name .. ".png" }
  -- The ring stands behind the line under it like a disc on a horizon, so no letter lies on its edge.
  local ruleY = oy + size.row.ruleY
  local below = y - half + ring.picture - ruleY
  if below > 0 then
    nodes[#nodes + 1] = { type = "rectangle", x = x - half, y = ruleY, w = ring.picture, h = below,
      color = look.ground, filled = true }
  end
  nodes[#nodes + 1] = { type = "arc", x = x, y = y, radius = ring.radius, thickness = ring.thick,
    startAngle = 135, endAngle = 405, color = look.track, bgOpacity = 0 }
  if v.fuelKnown then
    nodes[#nodes + 1] = { type = "arc", x = x, y = y, radius = ring.radius, thickness = ring.thick,
      startAngle = 135, endAngle = function() return v.angle end, bgOpacity = 0,
      visible = function() return v.angle > 135 end, color = v.old and look.old or look[v.ring] }
  end
  -- Inside the ring, where no figure reaches.
  if action and v.marks then corners(nodes, size, look, x - ring.corner, y - ring.corner, x + ring.corner, y + ring.corner) end
  if v.fuelKnown then
    -- After the flight the figures beside the ring need the room of the per cent.
    local texts = phase ~= "postflight"
    mark(nodes, ox, oy, size, look, v.warn, texts)
    mark(nodes, ox, oy, size, look, v.critical, texts and v.warn - v.critical >= 8)
  end

  label(nodes, x - ring.radius, oy + ring.labelY, ring.radius * 2,
    v.old and "@i18n(theme.last_values)@" or "@i18n(widgets.dashboard.battery)@", v.old and look.warning or look.muted, size.small, CENTER)
  if v.fuelKnown then
    centred(v, "fuel", x, oy + ring.valueY, "%", v.ring == "critical" and not v.old and look.critical or text, size.hero, look.muted, size.value, oy + ring.unitY, ring.gap, nodes)
    if phase == "postflight" then
      label(nodes, x - ring.radius, oy + ring.noteUnitY, ring.radius * 2, "@i18n(theme.lowest)@", look.muted, size.small, CENTER)
    else
      centred(v, "cell", x, oy + ring.noteY, "@i18n(theme.per_cell)@", text, size.value, look.muted, size.small,
        oy + ring.noteUnitY, ring.gap, nodes)
    end
  elseif v.voltage then
    -- No level of the battery: its voltage takes the place, on a nitro that of the receiver's pack.
    centred(v, "voltage", x, oy + ring.valueY, "V", text, size.hero, look.muted, size.value, oy + ring.unitY, ring.gap, nodes)
    if phase == "postflight" then
      label(nodes, x - ring.radius, oy + ring.noteUnitY, ring.radius * 2, "@i18n(theme.lowest)@", look.muted, size.small, CENTER)
    end
  end
  if not v.fuelKnown and not v.voltage then
    label(nodes, x - ring.radius, oy + ring.valueY, ring.radius * 2, "--", look.muted, size.hero, CENTER)
  end
  if not v.used then
    if v.fuelKnown and v.capacity then
      label(nodes, x - ring.radius, oy + ring.footUnitY, ring.radius * 2, v.capacity .. " mAh", look.muted, size.small, CENTER)
    end
  else
    centred(v, "used", x, oy + ring.footY, v.capacity and ("/ " .. v.capacity .. " mAh") or "mAh",
      text, size.head.bold, look.muted, size.small, oy + ring.footUnitY, ring.gap, nodes)
  end
end

--- The most of `text` that finds room, with an ellipsis where something had to go.
local function cut(text, room, font)
  if width(text, font) <= room then return text end
  local last = #text
  while last > 0 do
    last = last - 1
    -- Not within a letter of more than one byte.
    local after = text:byte(last + 1)
    if (after < 128 or after >= 192) and width(text:sub(1, last) .. "...", font) <= room then return text:sub(1, last) .. "..." end
  end
  return ""
end

local ARMING = { ready = "@i18n(theme.ready)@", blocked = "@i18n(theme.blocked)@" }

local function sides(nodes, v, phase, ox, oy, size, look, text)
  local side, small = size.side, size.small
  local x, w = ox + size.margin, side.w
  local right = ox + size.w - size.margin - w
  local function left(place, title, note)
    if v[place] == nil then return end
    label(nodes, x, oy + side.labelY, w + 20, title, look.muted, small, LEFT)
    label(nodes, x, oy + side.valueY, w, function() return v[place] or "--" end, text, size.big, LEFT)
    if note then label(nodes, x, oy + side.noteY, w, note, look.muted, small, LEFT) end
  end

  if phase == "preflight" then
    left("voltage", "@i18n(app.pages.settings_audio_events.voltage_announce_pack):upper()@" .. v.pack .. ", V")
    -- Under the pack's voltage the profile it is flown with, and its name. The capacity stands in the ring.
    local noteY = oy + side.noteY
    if v.packProfile then
      local name = "@i18n(theme.battery_profile)@ "
      if width(name .. v.packProfile, small) > side.packW then name = "@i18n(widgets.dashboard.profile)@ " end
      label(nodes, x, noteY, width(name, small) + 2, name, look.muted, small, LEFT)
      label(nodes, x + width(name, small), noteY, 30, v.packProfile, text, small, LEFT)
      noteY = noteY + side.noteStep
    end
    if v.packName then label(nodes, x, noteY, side.packW + 4, cut(v.packName, side.packW, small), text, small, LEFT) end
    if v.arming then
      label(nodes, right, oy + side.labelY, w, "@i18n(theme.arming)@", look.muted, small, RIGHT)
      label(nodes, right, oy + side.wordY, w, ARMING[v.arming], v.arming == "ready" and look.ok or look.warning,
        size.word, RIGHT)
      if v.reasons ~= "" then label(nodes, right, oy + side.reasonY, w, v.reasons, text, small, RIGHT) end
    end
    return
  end

  if phase == "inflight" then
    local title = "@i18n(theme.headspeed)@"
    if width(title .. ", rpm", small) <= size.side.titleW then title = title .. ", rpm" end
    left("rpm", title)
    if v.governor then
      local gov = "@i18n(theme.governor)@ "
      label(nodes, x, oy + side.noteY, nil, gov, look.muted, small, LEFT)
      label(nodes, x + width(gov, small), oy + side.noteY, w, function() return v.governor or "--" end, text, small, LEFT)
    end
  end
  label(nodes, right, oy + side.labelY, w, "@i18n(widgets.dashboard.flight_time)@", look.muted, small, RIGHT)
  label(nodes, right, oy + side.valueY, w, function() return v.time or "--" end, text, size.big, RIGHT)
  if v.profile then
    local pw = width("0 / 0", small)
    label(nodes, right, oy + side.noteY, w - pw - 6, "@i18n(widgets.dashboard.profile)@", look.muted, small, RIGHT)
    label(nodes, right, oy + side.noteY, w, function() return v.profile or "--" end, text, small, RIGHT)
  end
end

--- One line of four small readings: title, figure and unit behind each other. A long title is drawn
--- smaller, so that the longest figure still has its room.
local function smallLine(nodes, v, ox, y, size, look, entries, color)
  local row, small = size.row, size.small
  for i = 1, 4 do
    local entry = entries[i]
    if entry then
      -- The last place ends at the edge of the zone.
      local room = math.min(row.x[2] - row.x[1] - 4, v.edge - ox - row.x[i])
      local x, name, id = ox + row.x[i], entry.title .. " ", entry.id
      local function behind()
        local unit = entry.unit
        if type(unit) == "function" then unit = unit() end
        return unit == "" and "" or " " .. unit
      end
      local font, ty = small, y
      if width(name .. (entry.longest or "8888") .. behind(), small) > room then font, ty = TINSIZE, y + size.lower end
      local w = width(name, font)
      if font ~= small then w = w + 3 end
      label(nodes, x, ty, w + 2, name, look.muted, font, LEFT)
      -- Joined anew only when the figure or its unit has changed.
      local seen, seenUnit, said = nil, nil, "--"
      label(nodes, x + w, y, room - w, function()
        local text, now = v[id] or "--", id == "link" and v.linkUnit or nil
        if text ~= seen or now ~= seenUnit then seen, seenUnit, said = text, now, text .. behind() end
        return said
      end, color(id), small, LEFT)
    end
  end
end

-- What stands under the ring opens the telemetry, and the link's own place the link. `at` is the number of that place,
-- `top` and `bottom` its height; without one the whole width is the telemetry's.
local function rowPlaces(nodes, v, ox, oy, size, look, action, at, top, bottom)
  local row = size.row
  local head, foot, right = oy + row.ruleY + 2, oy + size.h - 1, ox + size.w
  local function cell(i) return ox + row.x[i] - row.lead, i < 4 and ox + row.x[i + 1] - row.lead or right end
  place(nodes, look, ox, head, size.w, foot - head, function() action("openView:detail_telemetry") end)
  local x1, x2 = ox + 3, right - 4
  if at then
    local l1, l2 = cell(at)
    place(nodes, look, l1, top, l2 - l1, bottom - top, function() action("openView:detail_link") end)
    if v.marks then corners(nodes, size, look, l1 + 2, top + 2, l2 - 4, bottom - 3) end
    -- The telemetry's sign keeps clear of the link's where that stands at an end of the row.
    if at == 4 and bottom >= foot then x2 = l1 - 6 elseif at == 1 and top <= head then x1 = l2 + 3 end
  end
  if v.marks then corners(nodes, size, look, x1, head + 2, x2, foot - 3) end
end

-- The four places under the ring and the four small ones: what stands there is the pilot's choice.
local function rows(nodes, v, ox, oy, size, look, text, action)
  local row, small = size.row, size.small
  if action then
    local at, top, bottom = nil, oy + row.ruleY + 2, oy + (size.foot and size.foot.ruleY or size.h) - 1
    for i = 1, size.foot and 8 or 4 do
      if v.places[i] == "link" and v.link ~= nil and not at then
        at = (i - 1) % 4 + 1
        if i > 4 then top, bottom = oy + size.foot.ruleY + 2, oy + size.h - 1 end
      end
    end
    rowPlaces(nodes, v, ox, oy, size, look, action, at, top, bottom)
  end
  local x1, x2 = ox + size.margin, ox + size.w - size.margin
  local function title(id)
    return id == "voltage" and PLACES[id].title .. v.pack or PLACES[id].title
  end
  local function unit(id)
    local place = PLACES[id]
    -- The link's unit may change before the screen is built anew.
    if id == "link" then return function() return v.linkUnit end end
    return place.heat and v.heatUnit or place.metres and v.metreUnit or place.unit
  end
  -- The reading the word at the top speaks of has its colour.
  local function colorOf(id)
    if v.old or v.level <= 1 or v.matter ~= id then return text end
    return v.level == 3 and look.critical or look.warning
  end

  line(nodes, look.rule, 1, { x1, oy + row.ruleY }, { x2, oy + row.ruleY })
  for i = 1, 4 do
    local id = v.places[i]
    if PLACES[id] and v[id] ~= nil then
      local x, w = ox + row.x[i], math.min(row.w, v.edge - ox - row.x[i])
      label(nodes, x, oy + row.labelY, w, title(id), look.muted, small, LEFT)
      measured(v, id, x, oy + row.valueY, w, unit(id), colorOf(id), size.value, LEFT,
        look.muted, small, oy + row.unitY, 6, nodes)
    end
  end

  local foot = size.foot
  if not foot or v.short then return end
  local entries, any = {}, false
  for i = 1, 4 do
    local id = v.places[i + 4]
    if PLACES[id] and v[id] ~= nil then
      entries[i], any = { id = id, title = title(id), unit = unit(id), longest = PLACES[id].longest }, true
    end
  end
  if not any then return end
  line(nodes, look.rule, 1, { x1, oy + foot.ruleY }, { x2, oy + foot.ruleY })
  smallLine(nodes, v, ox, oy + foot.y, size, look, entries, colorOf)
end

-- The two lines of small readings under the ring after the flight.
local function landedFoot(nodes, v, ox, oy, size, look, action)
  local lines, foot = size.landed.lines, v.foot
  local at = v.short and lines.short or lines.y
  -- The lowest link quality stands first in the upper line; its place takes both lines, for a finger.
  if action then rowPlaces(nodes, v, ox, oy, size, look, action, 1, oy + size.row.ruleY + 2, oy + size.h - 1) end
  line(nodes, look.rule, 1, { ox + size.margin, oy + size.row.ruleY }, { ox + size.w - size.margin, oy + size.row.ruleY })
  -- The second line of the frame, where the screen has the height for it.
  if size.foot and not v.short then
    line(nodes, look.rule, 1, { ox + size.margin, oy + size.foot.ruleY }, { ox + size.w - size.margin, oy + size.foot.ruleY })
  end
  local function color() return look.text end
  for i = 1, 2 do
    local first = (i - 1) * 4
    smallLine(nodes, v, ox, oy + at[i], size, look, { foot[first + 1], foot[first + 2], foot[first + 3], foot[first + 4] }, color)
  end
end

local PEN = { label = label, line = line, width = width }

-- What the keys do in full screen, as the pilot set them on the suite's page of the theme's settings. A
-- key left on Nothing is not bound.
local KEYS = { pageDown = "theme_key_page_down", pageUp = "theme_key_page_up", mdl = "theme_key_mdl",
  sys = "theme_key_sys", tele = "theme_key_tele" }
local ACTIONS = { menu = "openView:menu", suite_tool = "openTool", flight_log = "openTool:tools_flight_log_page",
  exit = "exitFullscreen" }

local function bindKeys(ctx, config)
  if not ctx or type(ctx.keys) ~= "table" then return end
  ctx.keys.exit = "exitFullscreen"
  for key, option in pairs(KEYS) do ctx.keys[key] = config and ACTIONS[config[option]] or nil end
end

-- What the ESC of a helicopter has reported, for each widget's `state`: one memory for all the screens,
-- since an ESC that falls silent between two of them is no good news either. This file is loaded once and
-- outlives them; values.lua forgets with another helicopter. The oldest of eight widgets gives way.
local MEMORY = {}

local function memoryOf(state)
  for i = 1, #MEMORY do
    if MEMORY[i].state == state then return MEMORY[i] end
  end
  if #MEMORY >= 8 then table.remove(MEMORY, 1) end
  MEMORY[#MEMORY + 1] = { state = state }
  return MEMORY[#MEMORY]
end

-- The pass that begins the flight and loads the flight's own file for it is the dearest there is. The flight screen
-- stands since the arming by then, drawn by the ground's file, so the new file hands on what stands and the readings
-- named on the ground; the next key works it out anew. Where calls come far apart it is a good two seconds old.
local function standing(known, state)
  local v = known.hand
  if not v or not v.key or getTime() - v.at >= 300 then return false end
  -- Not over a link that was away since, and not with other choices than those the readings were named for.
  if state.rfConnected ~= true or (state.linkSeconds or 0) < Status.FRESH then return false end
  local now, named = state.themeConfig or OPTIONS, known.places
  return now.row1 == named.row1 and now.row2 == named.row2 and now.row3 == named.row3 and now.row4 == named.row4
    and now.small1 == named.small1 and now.small2 == named.small2 and now.small3 == named.small3 and now.small4 == named.small4
end

--- What a phase module returns: the readings it needs, the key and the build. `ground` is true for the flight screen
--- of the ground's file.
function Screen.phase(phase, ground)
  local M = {}

  -- Asked once for each load of the theme, and a changed setting loads it anew.
  function M.sources(_, state)
    if not state then return Values.sources(phase, {}) end
    local known = memoryOf(state)
    if phase == "inflight" and known.places and standing(known, state) then
      -- The key behind this load takes it over.
      known.handing = known.hand
      return known.flightSources
    end
    if phase == "preflight" then
      -- A saved setting brings a table of its own, so this one stays what it is.
      known.places, known.flightSources = state.themeConfig or OPTIONS, Values.sources("inflight", state)
      known.hand, known.handing = nil, nil
    end
    return Values.sources(phase, state)
  end

  -- The values belong to one widget, and `state` is what is the widget's own. Every widget made
  -- anew brings a new one, so the table is emptied before it can grow.
  local kept, count = {}, 0

  local function valuesOf(state)
    local v = kept[state]
    if not v then
      if count >= 4 then kept, count = {}, 0 end
      count = count + 1
      local known = memoryOf(state)
      if phase == "inflight" and not ground and known.handing then
        v = known.handing
        v.handed = true
      else
        v = { seen = {}, known = known }
      end
      if phase == "inflight" then known.hand, known.handing = ground and v or nil, nil end
      kept[state] = v
    end
    return v
  end

  function M.renderKey(zone, state)
    local v = valuesOf(state)
    if v.handed then
      v.handed = nil
      -- The word is judged in every key, in this one too: only what still says the same is handed on.
      local derived = state.derived or {}
      local level, matter = Status.judge(state, derived, Values.level(state), v.warn, v.critical, v.known)
      if v.matter == matter and v.level == (level or 0) then
        if matter == "link" or matter == "esc_status" then v.word = Values.report(v, matter, state, derived) end
        return v.key
      end
    end
    v.at = getTime()
    v.key = (zone.w or 0) .. "x" .. (zone.h or 0) .. "|" .. Values.update(phase, state, v)
    return v.key
  end

  function M.build(zone, state, ctx)
    local v = valuesOf(state)
    if not v.key then M.renderKey(zone, state) end
    local look, size = lookOf(v.look), sizeFor(zone)
    local zx, zy, zw, zh = zone.x or 0, zone.y or 0, zone.w or LCD_W, zone.h or LCD_H
    bindKeys(ctx, state.themeConfig)
    local nodes = { { type = "rectangle", x = zx, y = zy, w = zw, h = zh, color = look.ground, filled = true } }
    if not size then
      suite.load("compact.lua")(nodes, v, zx, zy, zw, zh, look)
      return nodes
    end
    -- Where the zone is lower than the screen, the second row of small values goes.
    v.short, v.edge = zh < size.h, zx + zw
    local ox, oy = zx + floor((zw - size.w) / 2), zy + (v.short and 0 or floor((zh - size.h) / 2))
    local text = v.old and look.old or look.text
    -- Full screen is the whole screen, so the short frame has no places to press.
    local action = ctx and not v.short and ctx.action or nil
    dial(nodes, v, phase, ox, oy, size, look, text, action)
    header(nodes, v, state, ox, oy, size, look, ctx)
    if phase == "postflight" then
      suite.load("landed.lua").sides(nodes, v, ox, oy, size, look, PEN)
      landedFoot(nodes, v, ox, oy, size, look, action)
    else
      sides(nodes, v, phase, ox, oy, size, look, text)
      rows(nodes, v, ox, oy, size, look, text, action)
    end
    return nodes
  end

  return M
end

return Screen
