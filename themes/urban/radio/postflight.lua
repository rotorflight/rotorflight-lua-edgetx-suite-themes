-- The screen after a flight: what the last one reached.
local suite = ...
local Layout = suite.load("layout.lua")

return { build = Layout.buildStats, sources = Layout.STATS_SOURCES, renderKey = Layout.renderKey }
