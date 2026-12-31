-- The telemetry page: up to twelve readings as tiles, three to a row, each with its name, its figure and, where the flight record
-- keeps one, the least and the most the flight reached. Opened in full screen by a tap on a reading of the flight screen, or by a
-- key. The tiles are chosen on the Telemetry settings page out of the list the flight screen's own rows are chosen from, so a tile
-- shows a reading as the flight screen does: the same name, figure and colour, and the same settings for units and temperatures.

local suite = ...
local K = suite.load("viewkit.lua")
local Layout = suite.load("layout.lua")
local UD, C, T = K.UD, K.C, K.T

-- The reading of tile `i`: what the pilot chose, or the default.
local function tile(cfg, i)
  return Layout.SOURCES_BY_ID[cfg["tile" .. i]] or Layout.SOURCES_BY_ID[Layout.DEFAULT_TILES[i]]
end

-- What the telemetry view's tiles read beyond the fixed state fields: the `source` of each tile,
-- and for a raw sensor the `-` and `+` forms of its name, the radio's own least and most of it,
-- which only a tile draws. telemview.lua hands this to the suite as the view's own `sources`, so what
-- the flight screen does not ask for itself is read while the view is open and at no other time.
-- None of the default tiles carries a `source`.
local function tileSources(state)
  local cfg = (state and state.themeConfig) or {}
  local list, seen = {}, {}
  local function add(name)
    if not seen[name] then
      seen[name] = true
      list[#list + 1] = name
    end
  end
  for i = 1, Layout.TILE_COUNT do
    local def = tile(cfg, i)
    local src = def and def.source
    if src then
      add(src)
      -- The level that colours it: the widget completes this pair for a flight screen, not for a view.
      if src == "esc_status" then add("esc_status_level") end
      if def.rawRange then
        add(src .. "-")
        add(src .. "+")
      end
    end
  end
  return list
end

-- "<least> .. <most>" of the flight record, a side the record does not keep as `-`, formatted once per change of either side: the
-- flight in progress where it has taken a value, the flight that ended otherwise. `cells` divides a pack reading down to a cell: the
-- live count for the flight in progress, and for the flight that ended the count of the pack it was flown on where the suite took
-- one (UD.flownCells), since a pack plugged in after the landing changes the live count.
local NONE = {}
local function rangeGetter(state, def, cells)
  local minKey, maxKey = def.minKey, def.maxKey
  local k, offset = Layout.conversion(def)
  local fmt = "%." .. tostring(k and 0 or def.places or 0) .. "f"
  local lastLo, lastHi, lastFlown, text = UD.UNSET, UD.UNSET, nil, nil
  local function side(value, flown)
    if type(value) ~= "number" then return "-" end
    if cells then value = value / (flown or cells) end
    if k then value = value * k + offset end
    return string.format(fmt, value)
  end
  return function()
    local flight = state.flight or NONE
    local now, ended = flight.current or NONE, flight.last or NONE
    local lo, hi, flown = minKey and now[minKey], maxKey and now[maxKey], cells and UD.flownCells(state)
    local loEnded, hiEnded = lo == nil, hi == nil
    if loEnded then lo = ended[minKey] end
    if hiEnded then hi = ended[maxKey] end
    if lo == lastLo and hi == lastHi and flown == lastFlown then return text end
    lastLo, lastHi, lastFlown = lo, hi, flown
    text = side(lo, loEnded and flown) .. " .. " .. side(hi, hiEnded and flown)
    return text
  end
end

-- "<least> .. <most>" of a raw sensor, from the radio's `-` and `+` forms of its name as the suite
-- resolved them into the snapshot (tileSources declares both for a tile).
local function rawRangeGetter(state, def)
  local lowName, highName = def.source .. "-", def.source .. "+"
  local k, offset = Layout.conversion(def)
  local fmt = "%." .. tostring(k and 0 or def.places or 0) .. "f"
  local lastMin, lastMax, text = UD.UNSET, UD.UNSET, nil
  return function()
    local d = state.derived
    local lo = d and d[lowName]
    local hi = d and d[highName]
    if type(lo) ~= "number" then lo = nil end
    if type(hi) ~= "number" then hi = nil end
    if lo == lastMin and hi == lastMax then return text end
    lastMin, lastMax = lo, hi
    if k then lo, hi = lo and lo * k + offset, hi and hi * k + offset end
    text = (lo and string.format(fmt, lo) or "-") .. " .. " .. (hi and string.format(fmt, hi) or "-")
    return text
  end
end

-- The telemetry view's tiles, in the order the settings page lists them, without the ones set to
-- `none`. Each is a reading of the catalogue -- the same label, unit, figure and colour -- plus
-- `range`, the record's extremes as one string, nil for a reading the record does not keep.
local function tileRows(state)
  local cfg = state.themeConfig or {}
  local tiles = {}
  local cells = nil
  for i = 1, Layout.TILE_COUNT do
    local def = tile(cfg, i)
    if def and def.id ~= "none" then
      local range = nil
      if def.rawRange then
        range = rawRangeGetter(state, def)
      elseif def.minKey or def.maxKey then
        if def.perCell and cells == nil then cells = UD.cells(state) end
        range = rangeGetter(state, def, def.perCell and cells or nil)
      end
      tiles[#tiles + 1] = {
        id = def.id,
        label = def.label,
        unit = Layout.unitOf(def),
        sample = def.sample,
        -- The flight screens name the unit of a signal strength in this reading's place; a tile is a quality or nothing.
        value = def.id == "link" and UD.getter(function() return UD.link.quality(state) end, UD.integer) or def.make(state),
        color = def.color and def.color(state) or nil,
        range = range,
        rangeSample = def.perCell and "4.20 .. 4.20" or (def.sample .. " .. " .. def.sample),
      }
    end
  end
  return tiles
end

local M = {}

local COLUMNS = 3

function M.build(children, zone, state, ctx)
  local g = K.begin(zone, state)
  if g == nil then return children end

  local top = K.header(children, g, T.view_telemetry, function() ctx.action("closeView") end)

  local x, w = g.x + g.pad, g.w - 2 * g.pad
  local bottom = g.y + g.h - g.pad
  local tiles = tileRows(state)
  local n = #tiles
  if n == 0 then
    local msgY = top + math.floor((bottom - top - g.fontH) / 2)
    UD.label(children, x, msgY, w, g.fontH, UD.fit(g.font, T.no_tiles, w), g.font, C.label, CENTER)
    return children
  end

  -- The grid: three columns, as many rows as the tiles need, every tile the same size. Fewer tiles
  -- give each one more height, and the figure grows with it.
  local rowsN = math.floor((n + COLUMNS - 1) / COLUMNS)
  local gap = g.gap
  local tileW = math.floor((w - (COLUMNS - 1) * gap) / COLUMNS)
  local tileH = math.floor((bottom - top - (rowsN - 1) * gap) / rowsN)
  local inner = tileW - 2 * g.textPad

  -- The name in the face the flight view's row names are drawn in, the range one face smaller;
  -- on a tile too short for both at that size, both step down one face.
  local nameFont, rangeFont = g.font, K.stepFace(g.font, -1)
  local nameH, rangeH = g.fontH, UD.measure(rangeFont, "Ag")
  if nameH + rangeH + 2 * g.textPad > math.floor(tileH / 2) then
    nameFont, rangeFont = rangeFont, K.stepFace(rangeFont, -1)
    nameH, rangeH = UD.measure(nameFont, "Ag"), UD.measure(rangeFont, "Ag")
  end
  local rangeBoxH = rangeH + 2

  -- One face for every figure, the largest that fits what a tile leaves between its name and its
  -- range line, so the tiles read as one set. A tile whose own widest figure does not fit that face
  -- takes the largest face below it that does, and no tile is ever larger than the set.
  local showUnits = Layout.setting(state, "units") == "on"
  local unitFont = rangeFont
  local unitH = rangeH
  local valueH = tileH - (g.textPad + nameH) - (rangeBoxH + g.textPad) - 2
  local setFont = UD.selectFont(math.max(8, valueH), inner, "888.8")

  for i = 1, n do
    local tile = tiles[i]
    local col = (i - 1) % COLUMNS
    local row = math.floor((i - 1) / COLUMNS)
    local tx = x + col * (tileW + gap)
    local ty = top + row * (tileH + gap)

    UD.rect(children, tx, ty, tileW, tileH, C.track, false, math.max(4, math.floor(tileH * 0.10)), 1)

    UD.label(children, tx + g.textPad, ty + g.textPad, inner, nameH,
      UD.fitLabel(nameFont, tile.label, inner), nameFont, C.label, CENTER)

    local unit = showUnits and (tile.unit or "") or ""
    local unitW = (unit ~= "") and (UD.textWidth(unitFont, unit) + 3) or 0
    local sample = tile.sample or "8888"
    local valueFont = UD.selectFont(math.max(8, valueH), inner - unitW, sample, setFont)
    local figureH = UD.measure(valueFont, sample)
    local valueTop = ty + g.textPad + nameH
    local valueY = valueTop + math.max(0, math.floor((valueH - figureH) / 2))
    if unitW == 0 then
      UD.label(children, tx + g.textPad, valueY, inner, figureH, tile.value, valueFont, tile.color or C.text, CENTER)
    else
      -- The figure right-aligned to a gutter placed from its widest sample, so a full-width figure
      -- and its unit sit centred together, and the unit always hugs the figure. A shorter figure
      -- leans a little right of centre rather than costing a width measurement per frame.
      local sampleW = UD.textWidth(valueFont, sample)
      local gutter = tx + math.floor(tileW / 2) + math.floor((sampleW - unitW) / 2)
      gutter = math.min(gutter, tx + tileW - g.textPad - unitW)
      UD.label(children, tx + g.textPad, valueY, gutter - (tx + g.textPad), figureH,
        tile.value, valueFont, tile.color or C.text, RIGHT)
      UD.label(children, gutter + 2, valueY + figureH - unitH, unitW, unitH, unit, unitFont, C.tick, LEFT)
    end

    if tile.range ~= nil then
      local rangeW = math.min(inner, UD.textWidth(rangeFont, tile.rangeSample) + 2 * g.textPad + 4)
      local rx = tx + math.floor((tileW - rangeW) / 2)
      local ry = ty + tileH - g.textPad - rangeBoxH
      UD.rect(children, rx, ry, rangeW, rangeBoxH, C.track, true, math.floor(rangeBoxH / 2))
      UD.label(children, rx, ry + 1, rangeW, rangeH, tile.range, rangeFont, C.text, CENTER)
    end
  end
  return children
end

-- The readings the tiles need beyond the fixed state fields. A suite
-- with view sources resolves them while this view is on top and at no other time.
function M.sources(_, state)
  return tileSources(state or {})
end

-- The cell count divides the cell tile's figure and its range, and it is fixed at build time, as
-- it is in the flight view; a pack with another count rebuilds the view. The range of the flight
-- that ended is the exception: it is divided by the count of the pack that flew
-- (rangeGetter), which is taken per frame and no key needs to carry.
function M.renderKey(_, state)
  return tostring(UD.cells(state or {}))
end

return M
