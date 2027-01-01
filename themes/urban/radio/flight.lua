-- The screen before and during a flight.
local suite = ...
local Layout = suite.load("layout.lua")

return { build = Layout.buildFlight, sources = function(_, state) return Layout.sources(state) end, renderKey = Layout.renderKey }
