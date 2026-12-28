-- The screen after the flight: what the last flight reached. Only the phase after the flight loads this
-- file. The ring stays in the middle with the battery; beside it stands each reading as a pair, the
-- lowest and the highest of the flight with a short line between them, and behind them, small, what it is
-- now. The figures of the flight are its record's and stand still, so they are fixed texts of the screen
-- and part of its key; only what is now moves.
local Landed = {}

local format, floor = string.format, math.floor

local function number(value)
  return type(value) == "number" and value or nil
end

--- Fills `v` from the record. `tools` are the helpers of values.lua. Answers the part of the key.
function Landed.fill(v, state, derived, tools)
  local flight = state.flight or {}
  local record = flight.last or {}
  local whole, positive = tools.whole, tools.positive
  local one = function(value) return format("%.1f", value) end
  local two = function(value) return format("%.2f", floor(value * 100 + 0.5) / 100) end
  local heat = function(value) return whole(v.heatUnit == "°F" and value * 9 / 5 + 32 or value) end

  -- The pack may be changed on the ground: what it gave is the record's, how large it was is kept from the
  -- landing, and the cells are the ones counted then, as the suite's own figures after a flight take them.
  -- It is kept in the widget's memory (screen.lua), since a saved setting makes `v` anew.
  local known = v.known
  if known.record ~= flight.last then known.record, known.capacity = flight.last, tools.capacity(state) end
  v.capacity = known.capacity
  -- A 0 in the record was read; without a reading there is no figure in it.
  local used = number(record.maxConsumedMah)
  v.used = used and whole(used) or nil
  local cells = floor((tonumber(state.lastFlightEndingCells) or tonumber(flight.lastCells) or 0) + 0.5)
  local live = tonumber(state.batteryCellCount) or 0

  -- What was last read from a helicopter that no longer answers is not what is now.
  v.nowWord = state.rfConnected == true and "@i18n(theme.now)@" or "@i18n(theme.last)@"

  local left, right, key = {}, {}, {}
  -- A reading the flight has no figure for is left out.
  local function pair(list, id, title, unit, low, high, text, now)
    low, high = number(low), number(high)
    v[id] = number(now) and text(now) or ""
    if not low and not high then return end
    local block = { id = id, title = title, unit = unit, low = low and text(low) or "--", high = high and text(high) or "--" }
    list[#list + 1] = block
    key[#key + 1] = title .. block.low .. "/" .. block.high
  end

  local lowest, highest = positive(record.minVoltage), positive(record.maxVoltage)
  -- A nitro (the governor's mode 4) has no flight battery: the voltage is the receiver pack's, and stands in
  -- the ring.
  local nitro = state.governorMode == 4
  if nitro then
    v.now_cell = ""
    -- With a level in the ring it stands beside it.
    if record.minFuel then pair(left, "now_cell", "@i18n(widgets.dashboard.fields.voltage_title)@", "V", lowest, highest, one, positive(state.voltage)) end
  elseif cells > 0 then
    pair(left, "now_cell", "@i18n(theme.cell)@ " .. cells .. "S", "V", lowest and lowest / cells,
      highest and highest / cells, two, live > 0 and positive(state.voltage) and state.voltage / live or nil)
  else
    pair(left, "now_cell", "@i18n(widgets.dashboard.fields.voltage_title)@", "V", lowest, highest, one, positive(state.voltage))
  end

  -- The headspeed by PID profile, only of those flown; where no profile was booked, of the whole flight.
  local rpm, flown = tools.read(state.rpm, derived.Hspd), false
  for p = 1, 3 do
    local low, high = positive(record["minRpmP" .. p]), positive(record["maxRpmP" .. p])
    if low or high then
      flown = true
      pair(left, "now_rpm" .. p, "@i18n(theme.headspeed)@ P" .. p, "rpm", low, high, whole, state.profile == p and rpm or nil)
    end
  end
  if not flown then
    pair(left, "now_rpm", "@i18n(theme.headspeed)@", "rpm", positive(record.minRpm), positive(record.maxRpm), whole, rpm)
  end
  pair(left, "now_current", "@i18n(widgets.dashboard.fields.current_title)@", "A", record.minCurrent, record.maxCurrent, whole,
    tools.read(state.current, derived.Curr))

  pair(right, "now_heat", "@i18n(widgets.dashboard.fields.esc_temp_title)@", v.heatUnit, record.minEscTemp, record.maxEscTemp, heat,
    tools.read(state.escTemp, derived.temp_esc))
  pair(right, "now_bec", "@i18n(app.pages.setup_blackbox.log_bec)@", "V", positive(record.minBecVoltage), positive(record.maxBecVoltage), one,
    positive(state.bec_voltage))
  -- The voltage sags: how many, and the lowest voltage of a cell in them. Nothing where the pack could not
  -- be watched.
  local sags = number(record.sagCount)
  if sags and not nitro then
    local deepest = sags > 0 and positive(record.minSagCellVoltage)
    right[#right + 1] = { title = "@i18n(widgets.dashboard.urban_sags):upper()@", unit = deepest and "V" or nil, count = whole(sags),
      low = deepest and two(deepest) or nil, alarm = sags > 0 }
    key[#key + 1] = "s" .. sags .. "/" .. tostring(deepest)
  end
  v.left, v.right = left, right

  -- The eight small ones, in two lines of four.
  local foot, read, now = {}, pcall(getDateTime)
  local function cell(id, title, unit, text, longest)
    v[id] = text or "--"
    foot[#foot + 1] = { id = id, title = title, unit = unit, longest = longest }
  end
  local lq, mcu, power = number(record.minLq), number(record.maxMcuTemp), number(record.maxWatts)
  cell("foot_link", "@i18n(widgets.dashboard.fields.min_link_title)@", "%", lq and whole(lq), "888")
  cell("foot_mcu", "@i18n(widgets.dashboard.fields.max_mcu_temp_title)@", v.heatUnit, mcu and heat(mcu), "888")
  -- The altitude where the pilot has put it under the ring, else the power.
  local high = nil
  for i = 1, 8 do
    if v.places[i] == "altitude" then high = number(record.maxAltitude) end
  end
  if not high then
    cell("foot_most", "@i18n(widgets.dashboard.fields.max_watts_title)@", "W", power and whole(power), "88888")
  else
    cell("foot_most", "@i18n(widgets.dashboard.fields.max_altitude_title)@", v.metreUnit, whole(v.metreUnit == "ft" and high * 3.28084 or high))
  end
  cell("foot_tx", "@i18n(theme.power)@", "mW", number(derived.TPWR) and whole(derived.TPWR))
  cell("foot_skipped", "@i18n(theme.skipped)@", "", number(derived["*Skp"]) and whole(derived["*Skp"]))
  cell("foot_flights", "@i18n(theme.flights)@", "", v.flights)
  local total = positive(state.totalFlightSeconds)
  cell("foot_total", "@i18n(theme.total)@", "h", total and format("%d:%02d", floor(total / 3600), floor(total / 60) % 60), "888:88")
  cell("foot_clock", "@i18n(theme.clock)@", "", read and now and format("%02d:%02d", now.hour or 0, now.min or 0))
  v.foot = foot
  key[#key + 1] = foot[3].title

  v.time = tools.clock((tonumber(state.lastFlightSeconds) or 0) + 0.5)
  v.voltage = lowest and one(lowest) or nil
  return table.concat(key, ";")
end

--- Draws what stands beside the ring. `pen` are the helpers of screen.lua.
function Landed.sides(nodes, v, ox, oy, size, look, pen)
  local side, small = size.landed, size.small
  local label, line, width = pen.label, pen.line, pen.width
  local bold = size.head.bold

  local ring, _, high = size.ring, lcd.sizeText("0", small)

  -- How far from the middle of the ring a small text at the height `y` has to stay: outside a circle `air`
  -- wider than the ring's picture. The letters fill the line from a fifth of its height to its foot.
  local function reach(y)
    local top, bottom = y + high * 0.2 - oy - ring.y, y + high * 0.85 - oy - ring.y
    local away, from = math.max(top, -bottom, 0), ring.rim + side.air
    return away < from and math.ceil(math.sqrt(from * from - away * away)) or 0
  end

  local function block(entry, x, y, right)
    local title = entry.title
    if entry.unit then
      local full = title .. ", " .. entry.unit
      if width(full, small) <= math.min(side.w, size.w / 2 - size.margin - reach(y)) then title = full end
    end
    label(nodes, x, y, side.w, title, look.muted, small, right and RIGHT or LEFT)
    y = y + side.figureY
    local color = entry.alarm and look.critical or look.text
    -- What stands in the line, from the left: the pair with its line, or the count and the lowest voltage.
    local first, second = entry.count and entry.count .. (entry.low and "x" or "") or entry.low, entry.count and entry.low or entry.high
    local w1, w2 = width(first, bold), second and width(second, bold) or 0
    local between = second and (entry.count and side.space or side.dash + 2 * side.space) or 0
    local total = w1 + between + w2
    local left = right and x + side.w - total or x
    if entry.id then
      -- What is now stands behind the pair, on the right side of the ring in front of it, as far as the ring
      -- leaves room.
      local middle, free = ox + ring.x, reach(y + side.nowY)
      local nowX = right and middle + free or left + total + side.space
      local room = right and left - side.space - nowX or middle - free - nowX
      -- Measured and joined only when the figure has changed. `lower` is for the smaller letters: they say
      -- what finds no room in the others.
      local function now(font, lower)
        local seen, word, said = nil, nil, ""
        label(nodes, nowX, y + side.nowY + lower, room, function()
          local text = v[entry.id] or ""
          if text ~= seen or v.nowWord ~= word then
            seen, word, said = text, v.nowWord, text
            if text ~= "" then
              local fits = width(text, small) <= room
              if lower > 0 then
                if fits or width(text, font) > room then said = "" end
              elseif not fits then said = ""
              elseif width(word .. " " .. text, small) <= room then said = word .. " " .. text end
            end
          end
          return said
        end, look.muted, font, right and RIGHT or LEFT)
      end
      if room > 0 then
        now(small, 0)
        if room < width("88888", small) then now(TINSIZE, size.lower) end
      end
    end
    label(nodes, left, y, w1 + 2, first, color, bold, LEFT)
    if second then
      if not entry.count then
        local ly = y + side.dashY
        line(nodes, look.muted, 2, { left + w1 + side.space, ly }, { left + w1 + side.space + side.dash, ly })
      end
      label(nodes, left + w1 + between, y, w2 + 2, second, color, bold, LEFT)
    end
  end

  local x, right = ox + size.margin, ox + size.w - size.margin - side.w
  local y = oy + side.y + (5 - #v.left) * floor(side.step / 2)
  for i = 1, #v.left do block(v.left[i], x, y + (i - 1) * side.step, false) end

  label(nodes, right, oy + side.y, side.w, "@i18n(widgets.dashboard.flight_time)@", look.muted, small, RIGHT)
  label(nodes, right, oy + side.timeY, side.w, function() return v.time or "--" end, look.text, size.big, RIGHT)
  for i = 1, #v.right do block(v.right[i], right, oy + side.rightY + (i - 1) * side.step, true) end
end

return Landed
