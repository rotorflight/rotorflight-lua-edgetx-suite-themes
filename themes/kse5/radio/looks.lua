-- The looks by the name that is stored. Each has a file of its own, so only the one that is chosen is read from the card.
-- "suite" and its two files are this theme's own; the others are Kyle Stacy's colour themes of KSE5, under his names, with
-- the colours measured from his published pictures.
local suite = ...

local LOAD = {
  suite_dark = function() return suite.load("look_suite_dark.lua") end,
  suite_light = function() return suite.load("look_suite_light.lua") end,
  dark = function() return suite.load("look_dark.lua") end,
  light = function() return suite.load("look_light.lua") end,
  arctic_blue = function() return suite.load("look_arctic_blue.lua") end,
  midnight_violet = function() return suite.load("look_midnight_violet.lua") end,
  orange = function() return suite.load("look_orange.lua") end,
  red = function() return suite.load("look_red.lua") end,
  blue = function() return suite.load("look_blue.lua") end,
  pink = function() return suite.load("look_pink.lua") end,
  green = function() return suite.load("look_green.lua") end,
  purple = function() return suite.load("look_purple.lua") end,
  reef = function() return suite.load("look_reef.lua") end,
  royal = function() return suite.load("look_royal.lua") end,
  ember = function() return suite.load("look_ember.lua") end,
  graphite = function() return suite.load("look_graphite.lua") end,
  glacier = function() return suite.load("look_glacier.lua") end,
  sunset = function() return suite.load("look_sunset.lua") end,
  synthwave = function() return suite.load("look_synthwave.lua") end,
  gulf = function() return suite.load("look_gulf.lua") end,
  voltage = function() return suite.load("look_voltage.lua") end,
  titanium_ember = function() return suite.load("look_titanium_ember.lua") end,
  aurora = function() return suite.load("look_aurora.lua") end,
  desert_night = function() return suite.load("look_desert_night.lua") end,
}

--- The look the pilot has chosen, for this model or for all; an unknown name is the standard one.
return function(state)
  local standard = suite.load("options.lua").look
  local name = state.themeConfig and state.themeConfig.look or standard
  if name == "suite" then name = state.scheme == "dark" and "suite_dark" or "suite_light" end
  return (LOAD[name] or LOAD[standard])()
end
