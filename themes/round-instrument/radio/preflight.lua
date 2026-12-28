-- The ground: the screen before the flight, and the flight screen as soon as the model is armed.
local suite = ...
local phase = suite.load("screen.lua").phase
local ground, flight = phase("preflight"), phase("inflight", true)

local function of(state)
  return state.armed == true and flight or ground
end

return {
  sources = ground.sources,
  renderKey = function(zone, state) return of(state).renderKey(zone, state) end,
  build = function(zone, state, ctx) return of(state).build(zone, state, ctx) end,
}
