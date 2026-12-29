-- The short form for a zone too small for the ring: the battery as a figure over a bar, and beside
-- it, where there is room, the headspeed and the flight time.
local suite = ...

local floor = math.floor

return function(nodes, v, x, y, w, h, look)
  local text = v.old and look.old or look.text
  local barH = h >= 60 and 10 or 4
  local fonts = { XXLSIZE, XLSIZE, DBLSIZE, MIDSIZE, STDSIZE, SMLSIZE }
  local font, fw, fh
  local place = v.fuelKnown and "fuel" or "voltage"
  local unit = v.fuelKnown and " %" or " V"
  -- After the flight it is the least the flight went down to.
  if v.least then unit = unit .. " @i18n(theme.min)@" end
  for i = 1, #fonts do
    font = fonts[i]
    fw, fh = lcd.sizeText(v.fuelKnown and "100" or "88.8", font)
    if fh + barH + 4 <= h and fw + 60 <= w then break end
  end
  local _, uh = lcd.sizeText("%", STDSIZE)
  local ty = y + floor((h - barH - 4 - fh) / 2)
  nodes[#nodes + 1] = { type = "label", x = x + 6, y = ty, w = fw + 4, color = text, font = font, align = LEFT,
    text = function() return v[place] or "--" end }
  -- The unit stands right behind the figure, and is measured again only when that gets longer.
  local length, ux, uy = -1, x + 6, ty + floor((fh - uh) * 0.75)
  nodes[#nodes + 1] = { type = "label", x = ux, y = uy, color = look.muted, font = STDSIZE, text = unit,
    pos = function()
      local figure = v[place] or "--"
      if #figure ~= length then
        length = #figure
        ux = x + 6 + (lcd.sizeText(figure, font))
      end
      return ux, uy
    end }
  local full = w - 12
  nodes[#nodes + 1] = { type = "rectangle", x = x + 6, y = y + h - barH - 2, w = full, h = barH, color = look.track, filled = true }
  if v.fuelKnown then
    nodes[#nodes + 1] = { type = "rectangle", x = x + 6, y = y + h - barH - 2, w = full, h = barH, filled = true,
      color = v.old and look.old or look[v.ring],
      size = function() return floor(full * (v.angle - 135) / 270), barH end }
  end
  local left = x + 6 + fw + 40
  local room = x + w - 6 - left
  local mw, mh = lcd.sizeText("00:00", MIDSIZE)
  if v.level > 1 and v.word then
    -- What is wrong comes before the headspeed and the time.
    local wordFont = BOLD
    local ww, wh = lcd.sizeText(v.word, wordFont)
    if ww > room then
      wordFont = SMLSIZE
      ww, wh = lcd.sizeText(v.word, wordFont)
    end
    if ww <= room and wh + barH + 4 <= h then
      nodes[#nodes + 1] = { type = "label", x = left, y = y + floor((h - barH - 4 - wh) / 2), w = room, font = wordFont,
        color = v.level == 3 and look.critical or look.warning, align = RIGHT, text = function() return v.word or "--" end }
      return
    end
  end
  if room < mw or not v.time and not v.rpm then return end
  if v.rpm and v.time and mh * 2 + barH + 4 <= h then
    nodes[#nodes + 1] = { type = "label", x = left, y = ty, w = room, color = text, font = MIDSIZE, align = RIGHT,
      text = function() return v.rpm or "--" end }
    nodes[#nodes + 1] = { type = "label", x = left, y = ty + mh, w = room, color = text, font = MIDSIZE, align = RIGHT,
      text = function() return v.time or "--" end }
  elseif mh + barH + 4 <= h then
    local one = v.time and "time" or "rpm"
    nodes[#nodes + 1] = { type = "label", x = left, y = y + floor((h - barH - 4 - mh) / 2), w = room, color = text, font = MIDSIZE,
      align = RIGHT, text = function() return v[one] or "--" end }
  end
end
