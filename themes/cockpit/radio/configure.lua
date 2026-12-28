-- The settings, on three pages: the look with the battery's two marks and the end of the current's dial,
-- the values in the places of the screen, and the keys in full screen, which are the suite's own page.
local suite = ...
local OPTIONS = suite.load("options.lua")
local PLACES = suite.load("places.lua")

local LOOKS = {
  { value = "suite", label = "@i18n(theme.look_suite)@" },
  { value = "dark", label = "@i18n(app.pages.settings_general.color_scheme_dark)@" },
  { value = "light", label = "@i18n(app.pages.settings_general.color_scheme_light)@" },
}

-- The ends of the current's dial.
local SCALES = { { value = 150, label = "150 A" }, { value = 300, label = "300 A" } }

-- The names of places.lua, in the order they are offered.
local ALL = {
  { value = "voltage", label = "@i18n(widgets.dashboard.fields.voltage)@" },
  { value = "cell_voltage", label = "@i18n(widgets.dashboard.fields.cell_voltage)@" },
  { value = "bec_voltage", label = "@i18n(widgets.dashboard.fields.bec_voltage)@" },
  { value = "bec_current", label = "@i18n(widgets.dashboard.fields.bec_current)@" },
  { value = "bec_temp", label = "@i18n(widgets.dashboard.fields.bec_temp)@" },
  { value = "current", label = "@i18n(widgets.dashboard.fields.current)@" },
  { value = "max_current", label = "@i18n(theme.max_current)@" },
  { value = "watts", label = "@i18n(widgets.dashboard.fields.watts)@" },
  { value = "esc_temp", label = "@i18n(widgets.dashboard.fields.esc_temp)@" },
  { value = "esc_load", label = "@i18n(widgets.dashboard.fields.esc_load)@" },
  { value = "mcu_temp", label = "@i18n(widgets.dashboard.fields.mcu_temp)@" },
  { value = "altitude", label = "@i18n(widgets.dashboard.fields.altitude)@" },
  { value = "tail_speed", label = "@i18n(widgets.dashboard.fields.tail_speed)@" },
  { value = "link", label = "@i18n(widgets.dashboard.fields.link)@" },
  { value = "rssi", label = "@i18n(app.pages.setup_blackbox.log_rssi)@" },
  { value = "rsnr", label = "@i18n(widgets.dashboard.urban_rsnr)@" },
  { value = "tq", label = "@i18n(widgets.dashboard.urban_tq)@" },
  { value = "tx_power", label = "@i18n(widgets.dashboard.fields.tx_power)@" },
  { value = "model", label = "@i18n(theme.model_name)@" },
  { value = "flights", label = "@i18n(theme.flights_name)@" },
  { value = "total", label = "@i18n(theme.total_name)@" },
  { value = "battery_profile", label = "@i18n(theme.battery_profile_name)@" },
  { value = "none", label = "@i18n(widgets.dashboard.urban_off)@" },
}

-- A row shows digits, so it takes only what is never longer than a row.
local ROWS = {}
for _, option in ipairs(ALL) do
  local place = PLACES[option.value]
  if not place or place.digits then ROWS[#ROWS + 1] = option end
end

local function known(list, value, standard)
  for i = 1, #list do
    -- A stored number may come back as a text, "150" or "150.0".
    if list[i].value == value or tonumber(value) and tonumber(list[i].value) == tonumber(value) then return list[i].value end
  end
  return standard
end

local function percent(options, key)
  local value = tonumber(options[key]) or OPTIONS[key]
  return math.max(0, math.min(100, math.floor(value + 0.5)))
end

return function(ctx)
  local pages = ctx.phasePages({}, OPTIONS)
  local M = { offlineEdit = true }

  function M.build(at)
    if pages.build(at) then return end
    local options, controls = at.options.load(OPTIONS), at.controls
    local children, x, y, w = at.children, at.x, at.y, at.w
    local only = at.page and at.page.id

    local function header(title)
      controls.appendSectionHeader(children, x, y, w, title, true, function() end)
      y = y + controls.SECTION_H
    end

    local function choice(key, label, list)
      y = y + controls.appendComboSelect(children, x, y, w, label, list, known(list, options[key], OPTIONS[key]),
        function(value) options[key] = value end)
    end

    if only ~= "rows" then
      header("@i18n(app.pages.settings_dashboard_settings.urban_page_look)@")
      choice("look", "@i18n(app.pages.settings_dashboard_settings.urban_scheme)@", LOOKS)
      -- The red mark never stands above the yellow one: moving either holds them in order.
      y = y + controls.appendNumberField(children, x, y, w, "@i18n(app.pages.settings_dashboard_settings.urban_fuel_low)@", {
        min = 0, max = 100, suffix = " %",
        get = function() return percent(options, "fuel_low") end,
        set = function(value)
          options.fuel_low = value
          options.fuel_crit = math.min(percent(options, "fuel_crit"), value)
        end,
      })
      y = y + controls.appendNumberField(children, x, y, w, "@i18n(app.pages.settings_dashboard_settings.urban_fuel_crit)@", {
        min = 0, max = 100, suffix = " %",
        get = function() return math.min(percent(options, "fuel_crit"), percent(options, "fuel_low")) end,
        set = function(value) options.fuel_crit = math.min(value, percent(options, "fuel_low")) end,
      })
      choice("scale", "@i18n(theme.scale)@", SCALES)
    end
    if only ~= "look" then
      header("@i18n(app.pages.settings_dashboard_settings.urban_page_rows)@")
      for i = 1, 3 do choice("row" .. i, "@i18n(theme.row)@ " .. i, ROWS) end
      for i = 1, 2 do choice("info" .. i, "@i18n(theme.info)@ " .. i, ALL) end
      for i = 1, 3 do choice("line" .. i, "@i18n(theme.line)@ " .. i, ALL) end
      choice("top", "@i18n(theme.top)@", ALL)
    end
  end

  function M.onSave(at)
    if pages.save() then return true end
    local options, values = at.options.load(OPTIONS), {}
    for key in pairs(OPTIONS) do values[key] = options[key] end
    return at.options.save(values)
  end

  return M
end
