-- The settings, on five pages. Which options there are, their values and their defaults come from layout.lua, which draws them.
local suite = ...
local Common = suite.load("common.lua")
local Layout = suite.load("layout.lua")

local SLOTS, TILES = 5, Layout.TILE_COUNT

local ARM_COLORS = {
  { label = "@i18n(theme.arm_signal)@", value = "signal" },
  { label = "@i18n(theme.arm_amber)@", value = "amber" },
}
local KEY_NAMES = { pageDown = "PAGE >", pageUp = "PAGE <", mdl = "MDL", sys = "SYS", tele = "TELE" }
local KEY_LABELS = {
  none = "@i18n(theme.key_none)@",
  menu = "@i18n(theme.key_menu)@",
  tools = "@i18n(theme.key_tools)@",
  link = "@i18n(theme.key_link)@",
  telemetry = "@i18n(theme.key_telemetry)@",
  battery = "@i18n(theme.key_battery)@",
  status = "@i18n(theme.key_status)@",
  suite_tool = "@i18n(theme.key_suite_tool)@",
  flight_log = "@i18n(theme.key_flight_log)@",
  exit = "@i18n(theme.key_exit)@",
}

local SCHEMES, SOURCES, KEY_ACTIONS = {}, {}, {}
for i, scheme in ipairs(Layout.SCHEMES) do SCHEMES[i] = { label = scheme.label, value = scheme.id } end
for i, source in ipairs(Layout.SOURCES) do SOURCES[i] = { label = source.label, value = source.id } end
for i, action in ipairs(Layout.KEY_ACTIONS) do KEY_ACTIONS[i] = { label = KEY_LABELS[action.id], value = action.id } end

local DEFAULTS = { scheme = Layout.DEFAULT_SCHEME, arm_colors = "signal", link_switch = 0, fuel_low = "suite", fuel_crit = "suite" }
-- What can be chosen, for each key that has a list.
local LISTS = { scheme = SCHEMES, arm_colors = ARM_COLORS }
for i = 1, SLOTS do DEFAULTS["slot" .. i], LISTS["slot" .. i] = Layout.DEFAULT_SLOTS[i], SOURCES end
for i = 1, TILES do DEFAULTS["tile" .. i], LISTS["tile" .. i] = Layout.DEFAULT_TILES[i], SOURCES end
for _, entry in ipairs(Layout.KEYS) do DEFAULTS[entry.pref], LISTS[entry.pref] = entry.default, KEY_ACTIONS end

-- The rows with a list of values, by the page they stand on. The battery's two levels have rows of their own.
local CHOICES, LABELS = {}, Layout.settingsLabels()
for _, entry in ipairs(Layout.SETTINGS) do
  if entry.values then
    DEFAULTS[entry.key] = entry.default
    local options = {}
    for i, value in ipairs(entry.values) do options[i] = { label = LABELS[entry.key].values[value], value = value } end
    LISTS[entry.key] = options
    CHOICES[#CHOICES + 1] = { page = entry.page, key = entry.key, label = LABELS[entry.key].label }
  end
end

-- The radio's switch picker shows the switches, the logical ones and an empty entry.
local SWITCHES = 1 | 1 << 2 | 1 << 20

-- What is chosen under a key: the default where the settings hold a value that is not in the list, or none any more.
local function chosen(options, key)
  local list, value = LISTS[key], options[key]
  if list == nil then return value end
  for i = 1, #list do
    if list[i].value == tostring(value) then return list[i].value end
  end
  return DEFAULTS[key]
end

local M = { offlineEdit = true }

function M.build(ctx)
  local options, controls = ctx.options.load(DEFAULTS), ctx.controls
  local children, x, y, w = ctx.children, ctx.x, ctx.y, ctx.w
  local only = ctx.page and ctx.page.id

  local function header(title)
    controls.appendSectionHeader(children, x, y, w, title, true, function() end)
    y = y + controls.SECTION_H
  end
  local function choice(key, label, state)
    y = y + controls.appendComboSelect(children, x, y, w, label, LISTS[key], chosen(options, key),
      function(value) options[key] = value end, state)
  end
  local function choices(page)
    for _, entry in ipairs(CHOICES) do
      if entry.page == page then choice(entry.key, entry.label) end
    end
  end
  -- One step below 0 % follows the suite's level, `shared`. `most` answers the level this one does not go above.
  local function level(key, label, help, shared, most)
    local function limited(value) return math.min(value, most()) end
    local first = #children + 1
    y = y + controls.appendNumberField(children, x, y, w, label, {
      min = -1, max = 100, helpText = help,
      get = function()
        local own = Common.level(options[key])
        return own and limited(own) or -1
      end,
      set = function(value) options[key] = value < 0 and "suite" or limited(value) .. "%" end,
      display = function(value) return value < 0 and "@i18n(app.pages.settings_dashboard_theme.battery_suite)@ (" .. shared .. " %)" or limited(value) .. " %" end,
    })
    -- As wide as the suite's own rows of this kind. Where the row is made otherwise one day it stays as it comes.
    local text, field
    for i = first, #children do
      local node = children[i]
      if node.type == "numberEdit" then field = node elseif node.type == "label" and node.text == label then text = node end
    end
    local grow = math.floor(w * 0.42) - 172
    if grow > 0 and text and field then field.x, field.w, text.w = field.x - grow, field.w + grow, text.w - grow end
  end

  if only == nil or only == "look" then
    header("@i18n(theme.page_look)@")
    choice("scheme", "@i18n(theme.scheme)@")
    choice("arm_colors", "@i18n(theme.arm_colors)@")
    choices("look")
    local suiteLevels = ctx.fuelLevels
    level("fuel_low", "@i18n(theme.fuel_low)@", "@i18n(app.pages.settings_dashboard_theme.help_battery_low_own)@", suiteLevels.low,
      function() return 100 end)
    level("fuel_crit", "@i18n(theme.fuel_crit)@", "@i18n(app.pages.settings_dashboard_theme.help_battery_critical_own)@", suiteLevels.critical,
      function() return Common.level(options.fuel_low) or suiteLevels.low end)
  end
  if only == nil or only == "rows" then
    header("@i18n(theme.page_rows)@")
    for i = 1, SLOTS do choice("slot" .. i, "@i18n(theme.row)@ " .. i) end
    choices("rows")
  end
  if only == nil or only == "topbar" then
    header("@i18n(theme.page_topbar)@")
    choices("topbar")
    local fieldW = math.min(172, w)
    children[#children + 1] = { type = "label", x = x, y = controls.labelY(y, controls.ROW_H), w = w - fieldW - 18,
      text = "@i18n(theme.link_switch)@", color = COLOR_THEME_PRIMARY1, font = SMLSIZE }
    children[#children + 1] = { type = "switch", x = x + w - fieldW - 10, y = controls.controlY(y, controls.ROW_H), w = fieldW,
      h = controls.ROW_H - 6, filter = SWITCHES,
      get = function() return tonumber(options.link_switch) or 0 end,
      set = function(value) options.link_switch = tonumber(value) or 0 end }
    y = y + controls.ROW_H
  end
  if only == nil or only == "keys" then
    header("@i18n(theme.page_keys)@")
    -- A key the radio's own Keys page holds is marked and grey: what is stored for it here would have no effect.
    for _, entry in ipairs(Layout.KEYS) do
      local held = ctx.keyHeld(entry.key)
      choice(entry.pref, "@i18n(theme.key)@ " .. KEY_NAMES[entry.key] .. (held and " @i18n(app.pages.settings_dashboard_settings.theme_key_global)@" or ""),
        held and { active = false } or nil)
    end
  end
  if only == nil or only == "telemetry" then
    header("@i18n(theme.page_telemetry)@")
    for i = 1, TILES do choice("tile" .. i, "@i18n(theme.tile)@ " .. i) end
  end
end

function M.onSave(ctx)
  local options, values = ctx.options.load(DEFAULTS), {}
  for key in pairs(DEFAULTS) do values[key] = chosen(options, key) end
  values.link_switch = tonumber(values.link_switch) or 0
  return ctx.options.save(values)
end

return function() return M end
