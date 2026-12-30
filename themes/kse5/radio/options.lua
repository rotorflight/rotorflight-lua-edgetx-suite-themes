-- The theme's options: their standard values, and where a ring can be full. The settings page and the screen both read a
-- stored value through `ring`, so they never take it for two different things.
local Options = {}

-- `look` names an entry of looks.lua, `voltage` is "cell" or "pack". The ring of the current takes the ESC's limit where the suite
-- has one on file.
Options.STANDARD = { look = "dark", voltage = "cell", rpm_max = 3000, current_max = 150, temp_max = 100 }

Options.RINGS = {
  { key = "rpm_max", label = "@i18n(theme.rpm_max)@", min = 500, max = 6000, step = 50, suffix = " rpm" },
  { key = "current_max", label = "@i18n(theme.current_max)@", min = 10, max = 500, step = 5, suffix = " A" },
  { key = "temp_max", label = "@i18n(theme.temp_max)@", min = 40, max = 150, step = 5, suffix = " °C" },
}

--- Where a ring is full: the stored value within its range and on one of its steps, the standard one where none is stored.
function Options.ring(options, at)
  local ring = Options.RINGS[at]
  local value = tonumber(options and options[ring.key]) or Options.STANDARD[ring.key]
  value = math.max(ring.min, math.min(ring.max, value))
  return ring.min + math.floor((value - ring.min) / ring.step + 0.5) * ring.step
end

--- Whether the tile of the voltage shows that of the pack divided by its cells, or that of the pack.
function Options.voltage(options)
  return options and options.voltage == "pack" and "pack" or "cell"
end

return Options
