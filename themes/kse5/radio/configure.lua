-- The settings: the look and the ends of the rings, and the suite's own page for the keys in full screen.
local suite = ...
local Options = suite.load("options.lua")
local STANDARD, RINGS = Options.STANDARD, Options.RINGS

-- The names of looks.lua, in the order of the original's list.
local LOOKS = {
  { value = "suite", label = "@i18n(theme.look_suite)@" },
  { value = "dark", label = "@i18n(theme.look_dark)@" },
  { value = "light", label = "@i18n(theme.look_light)@" },
  { value = "arctic_blue", label = "@i18n(theme.look_arctic_blue)@" },
  { value = "midnight_violet", label = "@i18n(theme.look_midnight_violet)@" },
  { value = "orange", label = "@i18n(theme.look_orange)@" },
  { value = "red", label = "@i18n(theme.look_red)@" },
  { value = "blue", label = "@i18n(theme.look_blue)@" },
  { value = "pink", label = "@i18n(theme.look_pink)@" },
  { value = "green", label = "@i18n(theme.look_green)@" },
  { value = "purple", label = "@i18n(theme.look_purple)@" },
  { value = "reef", label = "@i18n(theme.look_reef)@" },
  { value = "royal", label = "@i18n(theme.look_royal)@" },
  { value = "ember", label = "@i18n(theme.look_ember)@" },
  { value = "graphite", label = "@i18n(theme.look_graphite)@" },
  { value = "glacier", label = "@i18n(theme.look_glacier)@" },
  { value = "sunset", label = "@i18n(theme.look_sunset)@" },
  { value = "synthwave", label = "@i18n(theme.look_synthwave)@" },
  { value = "gulf", label = "@i18n(theme.look_gulf)@" },
  { value = "voltage", label = "@i18n(theme.look_voltage)@" },
  { value = "titanium_ember", label = "@i18n(theme.look_titanium_ember)@" },
  { value = "aurora", label = "@i18n(theme.look_aurora)@" },
  { value = "desert_night", label = "@i18n(theme.look_desert_night)@" },
}

local VOLTAGES = {
  { value = "cell", label = "@i18n(theme.voltage_cell)@" },
  { value = "pack", label = "@i18n(theme.voltage_pack)@" },
}

local function look(options)
  for i = 1, #LOOKS do
    if LOOKS[i].value == options.look then return options.look end
  end
  return STANDARD.look
end

return function(ctx)
  local pages = ctx.phasePages({}, STANDARD)
  local M = { offlineEdit = true }

  function M.build(at)
    if pages.build(at) then return end
    local options, controls = at.options.load(STANDARD), at.controls
    local children, x, y, w = at.children, at.x, at.y, at.w
    controls.appendSectionHeader(children, x, y, w, "@i18n(app.pages.settings_dashboard_settings.urban_page_look)@", true, function() end)
    y = y + controls.SECTION_H
    y = y + controls.appendComboSelect(children, x, y, w, "@i18n(app.pages.settings_dashboard_settings.urban_scheme)@", LOOKS, look(options),
      function(value) options.look = value end)
    y = y + controls.appendComboSelect(children, x, y, w, "@i18n(widgets.dashboard.fields.voltage)@", VOLTAGES, Options.voltage(options),
      function(value) options.voltage = value end)
    controls.appendSectionHeader(children, x, y, w, "@i18n(theme.rings)@", true, function() end)
    y = y + controls.SECTION_H
    for i = 1, #RINGS do
      local ring = RINGS[i]
      y = y + controls.appendNumberField(children, x, y, w, ring.label, { min = ring.min, max = ring.max, step = ring.step, suffix = ring.suffix,
        get = function() return Options.ring(options, i) end,
        set = function(value) options[ring.key] = value end })
    end
  end

  function M.onSave(at)
    if pages.save() then return true end
    local options = at.options.load(STANDARD)
    local values = { look = look(options), voltage = Options.voltage(options) }
    for i = 1, #RINGS do values[RINGS[i].key] = Options.ring(options, i) end
    return at.options.save(values)
  end

  return M
end
