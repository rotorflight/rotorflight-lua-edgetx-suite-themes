-- What the word at the top right says, and why. Nothing is drawn here: the function reads the state
-- and answers, so the same code can be tried without a radio.
--
-- ALL OK is a promise. It speaks for the battery level, the pack voltage and the link, for the ESC's
-- temperature where it is reported, and for no fault reported by the ESC. Each of these has
-- to have been read and be good; while one is missing the answer is nothing at all.
--
-- The limits are not the theme's own: the ESC temperature and the link take the levels of the
-- pilot's announcements (`state.alerts`), the voltage the flight controller's minimum cell voltage, the battery
-- the levels set for all themes.
local Status = {}

Status.OK, Status.WARNING, Status.CRITICAL = 1, 2, 3

-- The pack at its minimum voltage, or nil while nobody can say. The limit is the flight controller's own, in hundredths
-- of a volt for a cell. `v_min` of the suite is not asked first: it can stay a usual figure from before these settings were
-- read. It stands in where the flight controller sent none, and then has to fit the number of cells.
function Status.lowestVoltage(state)
  local config = state.battery_config
  if type(config) ~= "table" then return nil end
  local cells = tonumber(state.batteryCellCount) or 0
  if cells < 1 then return nil end
  local cell = tonumber(config.vbatmincellvoltage)
  -- Divided last, as the suite's record of the flight does it: the other way round 6 x 3.30 V is a hair under 19.8.
  if cell then return cell >= 100 and cell <= 500 and cell * cells / 100 or nil end
  local lowest = state.themeConfig and tonumber(state.themeConfig.v_min) or 0
  return lowest / cells >= 2 and lowest / cells <= 4.4 and lowest or nil
end

--- The worst there is to say, as a level and the name of the matter; nil where nothing can be said.
--- `derived` is the suite's snapshot of the sources the screen names, `fuel` the battery level as the
--- ring shows it or nil, `warn` and `critical` the marks of the ring. `known` remembers what the ESC has
--- sent: once it did, its silence is no good news.
function Status.judge(state, derived, fuel, warn, critical, known)
  -- Until the dashboard is ready again behind a loss the figures are still the old ones, also with the link back.
  if state.rfConnected ~= true or state.linkLostSeconds ~= nil then return Status.CRITICAL, "link_lost" end
  if state.mainPowerLost == true then return Status.CRITICAL, "no_power" end

  local alerts = state.alerts or {}
  local level, name = Status.OK, "ok"
  local complete = true
  -- The first matter of a level keeps its place, so the order of the calls is the order of weight.
  local function report(at, matter)
    if at > level then level, name = at, matter end
  end

  if fuel then
    if fuel <= critical then report(Status.CRITICAL, "fuel_critical")
    elseif fuel <= warn then report(Status.WARNING, "fuel_warn") end
  else
    complete = false
  end

  local voltage, lowest = tonumber(state.voltage) or 0, Status.lowestVoltage(state)
  if voltage > 1 and lowest then
    if voltage <= lowest then report(Status.CRITICAL, "voltage") end
  else
    complete = false
  end

  -- A receiver without a link quality answers with a signal strength in dBm, which has no limit here.
  -- A 0 with the link up is a reading that is late, as the suite's own alert takes it.
  local limit, source = alerts.lq, state.lqSource
  if type(state.lq) == "number" and source and source ~= "1RSS" and source ~= "2RSS" and state.lq > 0 and state.lq <= 100
      and limit then
    if state.lq <= limit.critical then report(Status.CRITICAL, "link")
    elseif state.lq <= limit.warn then report(Status.WARNING, "link") end
  else
    complete = false
  end

  limit = alerts.escTemp
  local heat = derived.temp_esc
  if type(heat) == "number" then
    known.heat = true
    if not limit then complete = false
    elseif heat >= limit.critical then report(Status.CRITICAL, "esc_temp")
    elseif heat >= limit.warn then report(Status.WARNING, "esc_temp") end
  elseif known.heat then
    complete = false
  end

  local fault = derived.esc_status_live_level
  if fault == 3 then report(Status.CRITICAL, "esc_status")
  elseif fault == 2 then report(Status.WARNING, "esc_status") end
  if fault then known.fault = true elseif known.fault then complete = false end

  if level == Status.OK and not complete then return nil end
  return level, name
end

return Status
