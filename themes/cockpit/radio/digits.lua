-- Segment digits, drawn with `line` nodes since the radio has no letters of that kind.
--
-- A number is one line for each digit, and one fixed line for the whole number in the colour of the
-- ground, which runs around the digits and cuts every figure into its segments. A digit keeps its number
-- of points (a short figure repeats its last one), its points are made once and changed in place, and all
-- of them are whole numbers: EdgeTX refuses a point with a fraction. Every number stands in a box of its
-- own, because a line repaints from the corner of what it stands in.
local Digits = {}

local floor, format, sub = math.floor, string.format, string.sub

-- Every figure is one connected path over the places  0 1 / 2 3 / 4 5  (left and right; top, middle,
-- bottom). A place plus 10 is a free end pulled in along the row, plus 20 along the column, so that no
-- splinter stays behind the cut.
local PATH = {
  ["0"] = { 0, 1, 5, 4, 0, 0, 0, 0 }, ["1"] = { 21, 25, 25, 25, 25, 25, 25, 25 }, ["2"] = { 10, 1, 3, 2, 4, 15, 15, 15 },
  ["3"] = { 10, 1, 3, 12, 3, 5, 14, 14 }, ["4"] = { 20, 2, 3, 21, 25, 25, 25, 25 }, ["5"] = { 11, 0, 2, 3, 5, 14, 14, 14 },
  ["6"] = { 11, 0, 4, 5, 3, 2, 2, 2 }, ["7"] = { 10, 1, 25, 25, 25, 25, 25, 25 }, ["8"] = { 2, 0, 1, 5, 4, 2, 3, 3 },
  ["9"] = { 3, 2, 0, 1, 5, 14, 14, 14 }, ["-"] = { 12, 13, 13, 13, 13, 13, 13, 13 },
}

-- By height: the width between the strokes, the stroke, the step to the next digit, the line of the cut.
-- 34 is the small digit of the large screen and the large one of 480x272: the heavier form is the large screen's alone.
local SIZES = {
  [60] = { 27, 9, 46, 2 }, [34] = LCD_W >= 800 and { 15, 5, 26, 1 } or { 16, 4, 26, 2 },
  [40] = { 19, 5, 31, 2 }, [24] = { 11, 3, 18, 1 }, [22] = { 10, 3, 17, 1 },
}
local MARGIN = 3
-- A line is as large as its last point and its thickness together, and it must not reach over its box: in full
-- screen EdgeTX draws bars over a box with something beyond its edge. This much a box has at the right and below.
local AFTER = 5

-- By height: where each of those places lies, from the upper left one, across and down. Worked out once.
local places = {}
local function placesOf(h, w, half, middle, low)
  local all = places[h]
  if all then return all[1], all[2] end
  local across, down = {}, {}
  for c = 0, 5 do
    local x, y = c % 2 * w, c < 2 and 0 or c < 4 and middle or low
    across[c], down[c] = x, y
    across[c + 10], down[c + 10] = x + (c % 2 == 0 and half or -half), y
    across[c + 20], down[c + 20] = x, y + (c < 2 and half or -half)
  end
  places[h] = { across, down }
  return across, down
end

--- How wide a number is. `mark` is the number of places behind the point or the colon, or nil.
function Digits.width(h, places, mark)
  local size = SIZES[h]
  return (places - 1) * size[3] + size[1] + size[2] + (mark and size[3] * 2 // 5 or 0)
end

-- Where the digits of a number begin, and its three heights.
local function formOf(size, h, places, mark)
  local w, t, step = size[1], size[2], size[3]
  local half, gap, left = t // 2, mark and size[3] * 2 // 5 or 0, {}
  for i = 1, places do left[i] = MARGIN + half + (i - 1) * step + (mark and i > places - mark and gap or 0) end
  local top, bottom = MARGIN + half, MARGIN + h - t + half
  return left, top, (top + bottom) // 2, bottom
end

--- The cut of a number: along the top with a spike into every corner, down beside the digits to their
--- middles, and back along the bottom. Numbers of one form share it, so it is worked out once for each.
--- The points of a digit are written as one table and joined in one go; a table a point through a
--- function cost twice the instructions.
local cuts = {}
function Digits.cut(h, places, mark)
  local name = h * 100 + places * 10 + (mark or 0)
  local cut = cuts[name]
  if cut then return cut end
  cut = {}
  local size = SIZES[h]
  local w, half = size[1], size[2] // 2
  local left, top, mid, bottom = formOf(size, h, places, mark)
  local far, near, n = half + 2, half + 1, 0
  local u0, u1, m0, m1, l0, l1 = top - far, top + near, mid - near, mid + near, bottom + far, bottom - near
  for i = 1, places do
    local a = left[i]
    local b = a + w
    local a0, a1, b0, b1 = a - far, a + near, b + far, b - near
    table.move({ { a0, u0 }, { a1, u1 }, { a0, u0 }, { a0, mid }, { a, mid }, { a1, m0 }, { a, mid }, { a1, m1 }, { a, mid }, { a0, mid }, { a0, u0 },
      { b0, u0 }, { b1, u1 }, { b0, u0 }, { b0, mid }, { b, mid }, { b1, m0 }, { b, mid }, { b1, m1 }, { b, mid }, { b0, mid }, { b0, u0 } }, 1, 22, n + 1, cut)
    n = n + 22
  end
  for i = places, 1, -1 do
    local a = left[i]
    local b0, b1, a0, a1 = a + w + far, a + w - near, a - far, a + near
    table.move({ { b0, l0 }, { b1, l1 }, { b0, l0 }, { a0, l0 }, { a1, l1 }, { a0, l0 } }, 1, 6, n + 1, cut)
    n = n + 6
  end
  cuts[name] = cut
  return cut
end

-- A number looks for a new value on every fourth sweep only, and the numbers take turns: no sweep
-- carries all of them, which matters since a sweep has only what the widget's own pass left over.
local EVERY = 4
local numbers = 0

--- Adds a number whose right edge is `right` and whose top is `y`. It reads `values[key]`: a whole number
--- without its point, or nil, which is drawn as dashes, as is a number too large for its places.
--- `o`: right, y, h, places, mark, colon, values, key, solid (places at the end that are never weak),
--- color, weak, ground; `read`, a function to ask for the value in place of `values`
function Digits.add(nodes, o)
  local size, h, places = SIZES[o.h], o.h, o.places
  local w, t, step, fine = size[1], size[2], size[3], size[4]
  local half, mark = t // 2, o.mark
  local left, top, mid, bottom = formOf(size, h, places, mark)
  local across, down = placesOf(h, w, half, mid - top, bottom - top)
  local limit, form = floor(10 ^ places), "%0" .. places .. "d"
  local solid = places - (o.solid or (mark or 0) + 1)
  local values, key, read = o.values, o.key, o.read
  local pts, weak = {}, {}
  local shown, before = false, {}
  local function update(v)
    shown = v
    local s = v and v < limit and v > -limit / 10 and format(form, v) or nil
    local front = s ~= nil
    for i = 1, places do
      local ch = s and sub(s, i, i) or "-"
      front = front and (ch == "0" or ch == "-") and i <= solid
      weak[i] = front and ch == "0"
      if before[i] ~= ch then
        before[i] = ch
        local path, x, mine = PATH[ch], left[i], pts[i]
        if mine then
          for k, q in ipairs(mine) do
            local c = path[k]
            q[1], q[2] = x + across[c], top + down[c]
          end
        else
          -- Made with their places at once: a build has some thirty digits.
          local a, b, c, d = path[1], path[2], path[3], path[4]
          local e, f, g, l = path[5], path[6], path[7], path[8]
          pts[i] = { { x + across[a], top + down[a] }, { x + across[b], top + down[b] }, { x + across[c], top + down[c] }, { x + across[d], top + down[d] },
            { x + across[e], top + down[e] }, { x + across[f], top + down[f] }, { x + across[g], top + down[g] }, { x + across[l], top + down[l] } }
        end
      end
    end
  end

  -- The value stands there at once: until its first turn the number would be empty.
  if read then update(read()) else update(values[key]) end
  numbers = numbers + 1
  local turn = numbers % EVERY
  local color, dim = o.color, o.weak
  local ink = type(color) == "function" and color or nil
  local children = {}
  for i = 1, places do
    local mine = pts[i]
    children[i] = { type = "line", thickness = t,
      -- The first digit looks for a new value, the others only hand out their points.
      pts = i == 1 and function()
          turn = turn + 1
          -- One that is asked for by `read` has a colour that goes with it, so it looks each time.
          if read or turn >= EVERY then
            turn = 0
            local v
            if read then v = read() else v = values[key] end
            if v ~= shown then update(v) end
          end
          return mine
        end or function() return mine end,
      color = i <= solid and function() return weak[i] and dim or ink and ink() or color end or color }
  end

  children[places + 1] = { type = "line", thickness = fine, pts = Digits.cut(h, places, mark), color = o.ground }

  if mark then
    local x = left[places - mark] + w + half + (step - w - t + step * 2 // 5) // 2 - half
    local function dot(y)
      children[#children + 1] = { type = "line", thickness = t, pts = { { x, y }, { x + t, y } }, color = color }
    end
    if o.colon then
      dot(top + (bottom - top) * 3 // 10)
      dot(top + (bottom - top) * 7 // 10)
    else
      dot(bottom)
    end
  end

  local wide = Digits.width(h, places, mark)
  nodes[#nodes + 1] = { type = "rectangle", x = o.right - wide - MARGIN, y = o.y - MARGIN, w = wide + MARGIN + AFTER, h = h + MARGIN + AFTER,
    color = o.ground, filled = true, scrollBar = false, scrollDir = 0, children = children }
end

return Digits
