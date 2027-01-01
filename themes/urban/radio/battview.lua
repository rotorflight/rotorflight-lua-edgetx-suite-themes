-- The battery page: the voltage of a cell on a scale of the flight controller's limits, the battery on its side with its level, the
-- cells and the capacity used, and the pack voltage, the least cell voltage of the flight and the reserve. Opened in full screen by a
-- tap on the battery, or by a key. What the flight controller is set to comes from the suite's page (`ctx.page`), which also has
-- the view built again when one of these changes.

local suite = ...
local K = suite.load("viewkit.lua")
local UD, C, T = K.UD, K.C, K.T

local M = {}

-- What a memo holds before its first reading: no reading equals it.
local UNSET = {}

-- How far the scale reaches past the limits it marks, in volts per cell: a little below the
-- minimum, so a pack at its minimum still shows a fill, and a little above full.
local SCALE_BELOW = 0.15
local SCALE_ABOVE = 0.10
-- The scale where no limits are on file.
local SCALE_MIN = 3.0
local SCALE_MAX = 4.3

-- The pills behind the two small figures in the battery: black, partly see-through, so the
-- figure on them reads on every segment colour, the empty one included.
local PILL_OPACITY = 140

-- The profile, the cells, the capacity and the picked pack as one line for the room beside the title: whole in the title's own small
-- face, or in the next smaller one; there the pack's name is what gives way, shortened and at last left out. Nil where nothing is
-- known.
local function packLine(g, f, profile, capacity, name, cells)
  if profile == nil and capacity == nil then return nil end
  local parts = {}
  if profile ~= nil then parts[1] = string.format(T.batt_profile, profile) end
  if cells ~= nil then parts[#parts + 1] = string.format("%dS", cells) end
  if capacity ~= nil then
    parts[#parts + 1] = capacity > 0 and string.format("%d %s", capacity, T.mah) or T.batt_no_capacity
  end
  local facts = table.concat(parts, " / ")
  local whole = name and (name .. " / " .. facts) or facts
  return { fit = function(width)
    if UD.fit(g.font, whole, width) == whole then return whole, g.font end
    if name ~= nil then
      if UD.fit(f.sub, whole, width) == whole then return whole, f.sub end
      local room = width - UD.textWidth(f.sub, " / " .. facts)
      if room >= UD.textWidth(f.sub, "MMMMM") then return UD.fit(f.sub, name, room) .. " / " .. facts, f.sub end
      if UD.fit(g.font, facts, width) == facts then return facts, g.font end
    end
    return UD.fit(f.sub, facts, width), f.sub
  end }
end

function M.build(children, zone, state, ctx)
  local page = ctx.page("battery")
  if page == nil then return children end
  local g = K.begin(zone, state)
  if g == nil then return children end

  -- A figure of the page, nil where it has none. A capacity without a unit is the words for "none set".
  local by = page.by
  local function figure(id) return tonumber(by[id].value()) end
  local crit, low, full, reserve = figure("cell_critical"), figure("cell_low"), figure("cell_full"), figure("reserve")
  local profile, capacity, known = figure("profile"), by.capacity.unit == "" and 0 or figure("capacity"), figure("cells")
  local packName = by.pack.value()
  if packName == "-" then packName = nil end
  local f = K.rowFonts(g)
  local top = K.header(children, g, T.view_battery, function() ctx.action("closeView") end, packLine(g, f, profile, capacity, packName, known))
  local x, w = g.x + g.pad, g.w - 2 * g.pad

  -- The cell voltage, read the way the flight view's cell row reads it, and nil while the main
  -- pack is gone: the figure is then no measurement of the pack at all.
  local function cellVoltage()
    if state.mainPowerLost == true then return nil end
    local v, known = state.voltage, UD.knownCells(state)
    if type(v) ~= "number" or v <= 0 or known == nil then return nil end
    return v / known
  end

  -- -------------------------------------------------------------------------
  -- the cell voltage scale
  -- -------------------------------------------------------------------------
  local y = top
  UD.label(children, x, y, w, f.subH, T.cell_voltage, f.sub, C.label, LEFT)
  y = y + f.subH + g.textPad

  -- The figure as large as the title may be, the bar as tall as the row's own name.
  local valueFont = UD.selectFont(math.floor(g.fontH * 1.6), math.floor(w / 3), "4.20")
  local valueH = UD.measure(valueFont, "4.20")
  local valueW = UD.textWidth(valueFont, "88.88") + g.pad
  local barW = math.max(20, w - valueW - g.pad)
  local barH = math.max(12, g.fontH)
  local rowH = math.max(barH, valueH)
  local barX, barY = x, y + math.floor((rowH - barH) / 2)

  local sMin, sMax = crit and crit - SCALE_BELOW or SCALE_MIN, full and full + SCALE_ABOVE or SCALE_MAX
  local function scaleX(v)
    local p = (v - sMin) / (sMax - sMin)
    if p < 0 then p = 0 elseif p > 1 then p = 1 end
    return math.floor(barW * p)
  end

  UD.rect(children, barX, barY, barW, barH, C.track, true, 3)
  local lastSV, lastW = UNSET, 0
  local lastCV, lastColor = UNSET, nil
  children[#children + 1] = {
    type = "rectangle", x = barX, y = barY, w = 1, h = barH, filled = true, rounded = 3,
    color = function()
      local v = cellVoltage()
      if v == lastCV then return lastColor end
      lastCV = v
      if v == nil then lastColor = C.track
      elseif crit == nil then lastColor = C.neut
      elseif v <= crit then lastColor = C.crit
      elseif v <= low then lastColor = C.warn
      else lastColor = C.ok end
      return lastColor
    end,
    size = function()
      local v = cellVoltage()
      if v ~= lastSV then
        lastSV = v
        lastW = (v == nil) and 0 or math.max(1, scaleX(v))
      end
      return lastW, barH
    end
  }
  if crit ~= nil then
    UD.rect(children, barX + scaleX(crit), barY, 2, barH, C.tick, true, 0)
    UD.rect(children, barX + scaleX(low), barY, 2, barH, C.tick, true, 0)
    UD.rect(children, barX + scaleX(full), barY, 2, barH, C.tick, true, 0)
  end
  UD.rect(children, barX, barY, barW, barH, C.frame, false, 3, 1)
  UD.label(children, x + w - valueW, y + math.floor((rowH - valueH) / 2), valueW, valueH,
    UD.scaledGetter(cellVoltage, 2), valueFont, UD.packColor(state, C.text), RIGHT)
  y = y + rowH + g.textPad

  -- The limits written out, a build-time string: they change only through a rebuild.
  local function limit(v) return v and string.format("%.2f", v) or "-" end
  local legend = string.format("%s %s   %s %s   %s %s V", T.batt_crit, limit(crit),
    T.batt_low, limit(low), T.batt_full, limit(full))
  UD.label(children, x, y, w, f.subH, UD.fit(f.sub, legend, w), f.sub, C.label, LEFT)
  y = y + f.subH + g.gap

  -- -------------------------------------------------------------------------
  -- the foot line
  -- -------------------------------------------------------------------------
  local footY = g.y + g.h - g.pad - g.fontH
  local thirdW = math.floor(w / 3)
  UD.label(children, x, footY, thirdW, g.fontH,
    UD.fieldGetter(state, "voltage", function(v)
      if v == nil or v <= 0 then return T.batt_pack .. " -" end
      return string.format("%s %.2f V", T.batt_pack, v)
    end), g.font, UD.packColor(state, C.text), LEFT)
  UD.label(children, x + thirdW, footY, w - 2 * thirdW, g.fontH,
    UD.getter(function()
      -- The flight in progress first, the flight that ended after it: the record's own rule. The
      -- ended flight's minimum is divided by the count of the pack it was flown on,
      -- not by the live count, which follows a pack plugged in after the landing.
      local flight = state.flight
      if type(flight) ~= "table" then return nil end
      local v = type(flight.current) == "table" and flight.current.minVoltage or nil
      local div
      if v == nil and type(flight.last) == "table" then
        v, div = flight.last.minVoltage, UD.flownCells(state)
      else
        div = UD.knownCells(state)
      end
      if type(v) ~= "number" or v <= 0 or div == nil then return nil end
      return v / div
    end, function(v)
      if v == nil then return T.batt_cell_min .. " -" end
      return string.format("%s %.2f V", T.batt_cell_min, v)
    end), g.font, C.text, CENTER)
  local reserveText = T.batt_reserve .. " " .. (reserve and string.format("%d %%", reserve) or "-")
  UD.label(children, x + w - thirdW, footY, thirdW, g.fontH, reserveText, g.font, C.text, RIGHT)

  -- -------------------------------------------------------------------------
  -- the battery, laid on its side
  -- -------------------------------------------------------------------------
  local bodyY = y
  local bodyH = footY - g.gap - bodyY
  if bodyH < 20 then return children end
  local capW = math.max(7, math.floor(g.w * 0.018))
  local capH = math.floor(bodyH * 0.36)
  local bodyX = x
  local bodyW = w - capW
  local bodyRounding = math.max(3, math.floor(bodyH * 0.10))
  local innerPad = math.max(3, math.floor(bodyH * 0.10))
  local innerX, innerY = bodyX + innerPad, bodyY + innerPad
  local innerW, innerH = bodyW - 2 * innerPad, bodyH - 2 * innerPad
  local segRounding = math.max(1, math.floor(innerH * 0.10))
  local segGap = math.max(1, math.floor(innerW * 0.01))
  -- At most ten steps, so one segment reads as ten percent.
  local segCount = math.max(6, math.min(10, math.floor(innerW / 16)))
  local segW = math.floor((innerW - (segCount - 1) * segGap) / segCount)
  local segLastW = innerW - segW * (segCount - 1) - segGap * (segCount - 1)

  UD.rect(children, bodyX + bodyW, bodyY + math.floor((bodyH - capH) / 2), capW, capH, C.frame, true, 2)
  UD.rect(children, bodyX, bodyY, bodyW, bodyH, C.frame, false, bodyRounding, 1)

  local colors = UD.segmentColors(state, segCount, 1)
  for i = 1, segCount do
    local segX = innerX + (i - 1) * (segW + segGap)
    local thisW = (i == segCount) and segLastW or segW
    local color = colors[i]
    local corner = (i == 1 or i == segCount) and segRounding or 0
    UD.rect(children, segX, innerY, thisW, innerH, color, true, corner)
    if corner > 0 then
      -- The end segments keep their outer corners and lose the inner pair, so the segments
      -- still tile into one bar.
      local flatW = math.max(1, math.min(segRounding, thisW))
      local flatX = (i == 1) and (segX + thisW - flatW) or segX
      UD.rect(children, flatX, innerY, flatW, innerH, color, true, 0)
    end
  end

  -- The two pills: the cell count at the left end, the used capacity at the right with the
  -- profile's behind it where one is set, each as wide as its text. The capacity's pill follows
  -- the figure's number of digits, every width measured here, so a frame picks one out of a table
  -- instead of measuring text. The percentage takes at most the middle 40 % of the battery, so
  -- the face is the one in which the longer pill stays beside it.
  local unit = " " .. T.mah
  if capacity ~= nil and capacity > 0 then unit = string.format(" / %d %s", capacity, T.mah) end
  local usedSample = string.rep("8", math.max(4, #unit - #T.mah - 4)) .. unit
  local pillFont = UD.selectFont(f.nameH, math.floor(innerW * 0.27) - 2 * math.max(4, math.floor(f.nameH * 0.35)), usedSample, f.name)
  local pillTextH = UD.measure(pillFont, "Ag")
  local pillPadX = math.max(4, math.floor(pillTextH * 0.35))
  local pillPadY = math.max(2, math.floor(pillTextH * 0.16))
  local pillH = pillTextH + 2 * pillPadY
  local pillY = bodyY + math.floor((bodyH - pillH) / 2)
  local pillRound = math.floor(pillH / 2)
  local pillInk = WHITE
  local edge = innerX + math.max(4, math.floor(innerW * 0.02))
  local rightEdge = innerX + innerW - math.max(4, math.floor(innerW * 0.02))

  local cellsText = string.format("%dS", UD.cells(state))
  local cellsW = UD.textWidth(pillFont, cellsText)
  children[#children + 1] = { type = "rectangle", x = edge, y = pillY, w = cellsW + 2 * pillPadX, h = pillH,
    filled = true, color = BLACK, opacity = PILL_OPACITY, rounded = pillRound }
  UD.label(children, edge + pillPadX, pillY + pillPadY, cellsW, pillTextH, cellsText, pillFont, pillInk, LEFT)

  local mahWidths = {}
  for digits = 1, 6 do
    mahWidths[digits] = UD.textWidth(pillFont, string.rep("8", digits) .. unit) + 2 * pillPadX
  end
  local mahLabelW = mahWidths[6]
  local function mahValue()
    local v = state.consumedMah
    if type(v) ~= "number" then return nil end
    return math.floor(v + 0.5)
  end
  local lastDigits, lastPillW = UNSET, 0
  local function pillWidth()
    local v = mahValue()
    local digits = (v == nil) and 1 or #tostring(math.abs(v))
    if digits ~= lastDigits then
      lastDigits = digits
      lastPillW = mahWidths[math.min(6, digits)]
    end
    return lastPillW
  end
  children[#children + 1] = { type = "rectangle", x = rightEdge - mahWidths[1], y = pillY, w = mahWidths[1], h = pillH,
    filled = true, color = BLACK, opacity = PILL_OPACITY, rounded = pillRound,
    pos = function() return rightEdge - pillWidth(), pillY end,
    size = function() return pillWidth(), pillH end }
  UD.label(children, rightEdge - pillPadX - mahLabelW, pillY + pillPadY, mahLabelW, pillTextH,
    UD.getter(mahValue, function(v)
      if v == nil then return "-" .. unit end
      return v .. unit
    end), pillFont, pillInk, RIGHT)

  -- The fuel figure across the middle, the flight view's rule: with the main pack gone
  -- there is no reading, and the figure turns rather than holding the last one.
  local pctFont = UD.selectFont(math.floor(bodyH * 0.50), math.floor(innerW * 0.40), "100%")
  local pctH = UD.measure(pctFont, "100%")
  UD.label(children, bodyX, bodyY + math.floor((bodyH - pctH) / 2), bodyW, pctH,
    UD.getter(function()
      if state.mainPowerLost == true then return false end
      return UD.fuel(state)
    end, function(p)
      if p == nil or p == false then return "--%" end
      return string.format("%d%%", math.floor(p + 0.5))
    end), pctFont, UD.packColor(state, C.ink), CENTER)
  return children
end

return M
