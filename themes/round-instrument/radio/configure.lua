-- The settings, on three pages: the look with the two marks on the ring, the values under the ring, and
-- the keys in full screen, which are the suite's own page.
local suite = ...
local OPTIONS = suite.load("options.lua")

local LOOKS = {
  { value = "suite", label = "@i18n(theme.look_suite)@" },
  { value = "dark", label = "@i18n(app.pages.settings_general.color_scheme_dark)@" },
  { value = "light", label = "@i18n(app.pages.settings_general.color_scheme_light)@" },
}

-- The names of places.lua, in the order they are offered.
local PLACES = {
  { value = "voltage", label = "@i18n(widgets.dashboard.fields.voltage)@" },
  { value = "cell_voltage", label = "@i18n(widgets.dashboard.fields.cell_voltage)@" },
  { value = "current", label = "@i18n(widgets.dashboard.fields.current)@" },
  { value = "watts", label = "@i18n(widgets.dashboard.fields.watts)@" },
  { value = "throttle", label = "@i18n(widgets.dashboard.fields.throttle)@" },
  { value = "esc_temp", label = "@i18n(widgets.dashboard.fields.esc_temp)@" },
  { value = "esc_load", label = "@i18n(widgets.dashboard.fields.esc_load)@" },
  { value = "mcu_temp", label = "@i18n(widgets.dashboard.fields.mcu_temp)@" },
  { value = "bec_voltage", label = "@i18n(widgets.dashboard.fields.bec_voltage)@" },
  { value = "bec_current", label = "@i18n(widgets.dashboard.fields.bec_current)@" },
  { value = "bec_temp", label = "@i18n(widgets.dashboard.fields.bec_temp)@" },
  { value = "tail_speed", label = "@i18n(widgets.dashboard.fields.tail_speed)@" },
  { value = "altitude", label = "@i18n(widgets.dashboard.fields.altitude)@" },
  { value = "link", label = "@i18n(widgets.dashboard.fields.link)@" },
  { value = "rssi", label = "@i18n(app.pages.setup_blackbox.log_rssi)@" },
  { value = "tx_power", label = "@i18n(widgets.dashboard.fields.tx_power)@" },
  { value = "tq", label = "@i18n(widgets.dashboard.urban_tq)@" },
  { value = "rsnr", label = "@i18n(widgets.dashboard.urban_rsnr)@" },
  { value = "none", label = "@i18n(widgets.dashboard.urban_off)@" },
}

local function known(list, value, standard)
  for i = 1, #list do
    if list[i].value == value then return value end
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

    local function places(prefix, label)
      for i = 1, 4 do
        local key = prefix .. i
        y = y + controls.appendComboSelect(children, x, y, w, label .. " " .. i, PLACES,
          known(PLACES, options[key], OPTIONS[key]), function(value) options[key] = value end)
      end
    end

    if only ~= "rows" then
      header("@i18n(app.pages.settings_dashboard_settings.urban_page_look)@")
      y = y + controls.appendComboSelect(children, x, y, w, "@i18n(app.pages.settings_dashboard_settings.urban_scheme)@",
        LOOKS, known(LOOKS, options.look, OPTIONS.look), function(value) options.look = value end)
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
    end
    if only ~= "look" then
      header("@i18n(app.pages.settings_dashboard_settings.urban_page_rows)@")
      places("row", "@i18n(theme.place)@")
      header("@i18n(theme.small_places)@")
      places("small", "@i18n(theme.small_place)@")
    end
  end

  function M.onSave(at)
    if pages.save() then return true end
    -- Stored is what the pages show, also where something odd stood in the file.
    local options, values = at.options.load(OPTIONS), {}
    for key, standard in pairs(OPTIONS) do values[key] = known(PLACES, options[key], standard) end
    values.look = known(LOOKS, options.look, OPTIONS.look)
    values.fuel_low = percent(options, "fuel_low")
    values.fuel_crit = math.min(percent(options, "fuel_crit"), values.fuel_low)
    return at.options.save(values)
  end

  return M
end
