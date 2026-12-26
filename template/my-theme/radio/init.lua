-- The theme's manifest for the suite: its name and the file for each phase of a flight.
return {
  name = "My Theme",
  preflight = "preflight.lua",
  inflight = "inflight.lua",
  postflight = "postflight.lua",
  configure = "configure.lua",
}
