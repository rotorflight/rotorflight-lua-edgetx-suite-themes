-- What the word at the top right says, and why. Nothing is drawn here: the function reads the state
-- and answers, so the same code can be tried without a radio.
--
-- ALL OK is a promise. It speaks for the battery level, the pack voltage and the link, for the ESC's
-- temperature where it is reported, and for no fault reported by the ESC. Each of these has
-- to have been read and be good; while one is missing the answer is nothing at all.
--
-- The limits are not the theme's own: the ESC temperature and the link take the levels of the
-- pilot's announcements (`state.alerts`), the voltage the flight controller's minimum cell voltage, and the
-- battery the levels set for every theme.
local Status = {}

Status.OK, Status.WARNING, Status.CRITICAL = 1, 2, 3

-- For so many seconds after the link has come up a figure can still be the one from before.
Status.FRESH = 5

-- The pack at its minimum voltage, or nil while nobody can say. Taken from the flight controller's battery settings
-- themselves, in hundredths of a volt for a cell: the limit the suite works out for a theme (`v_min`) may be a usual
-- figure from before they were read.
local function lowestVoltage(state)
  local config = state.battery_config
  if type(config) ~= "table" then return nil end
  -- The cells set in the flight controller go before the ones counted, as in the suite's own voltage alarm.
  local cells, cell = tonumber(config.batteryCellCount) or 0, tonumber(config.vbatmincellvoltage)
  if cells < 1 then cells = tonumber(state.batteryCellCount) or 0 end
  if cells < 1 or not cell or cell < 100 or cell > 500 then return nil end
  return cells * cell / 100
end

--- The worst there is to say, as a level and the name of the matter; nil where nothing can be said.
--- `derived` is the suite's snapshot of the sources the screen names, `fuel` the battery level as the
--- ring shows it or nil, `warn` and `critical` the marks of the ring. `known` remembers what the ESC has
--- sent, over this link and over the one before: once it did, its silence is no good news.
function Status.judge(state, derived, fuel, warn, critical, known)
  if state.rfConnected ~= true then return Status.CRITICAL, "link_lost" end
  -- What the ESC has sent is noted ahead of everything else there is to say.
  local heat, told = tonumber(derived.temp_esc), derived.esc_status_live_known
  if heat then known.heat = true end
  if told then known.fault = true end
  if state.mainPowerLost == true then return Status.CRITICAL, "no_power" end

  local alerts = state.alerts or {}
  local level, name = Status.OK, "ok"
  local complete = (state.linkSeconds or 0) >= Status.FRESH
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

  local voltage, lowest = tonumber(state.voltage) or 0, lowestVoltage(state)
  if voltage > 1 and lowest then
    if voltage <= lowest then report(Status.CRITICAL, "voltage") end
  else
    complete = false
  end

  -- A receiver without a link quality answers with a signal strength in dBm, which has no limit here.
  -- A 0 with the link up is a reading that is late, as the suite's own alert takes it.
  local limit, source, lq = alerts.lq, state.lqSource, state.lq
  if limit and source and source ~= "1RSS" and source ~= "2RSS" and type(lq) == "number" and lq > 0 and lq <= 100 then
    if lq <= limit.critical then report(Status.CRITICAL, "link")
    elseif lq <= limit.warn then report(Status.WARNING, "link") end
  else
    complete = false
  end

  limit = alerts.escTemp
  if heat then
    if not limit then complete = false
    elseif heat >= limit.critical then report(Status.CRITICAL, "esc_temp")
    elseif heat >= limit.warn then report(Status.WARNING, "esc_temp") end
  elseif known.heat or known.heatBefore then
    complete = false
  end

  -- The level of a good report stands beside "no status" as well: only what says something counts as a report.
  if told then
    local fault = derived.esc_status_live_level
    if fault == 3 then report(Status.CRITICAL, "esc_status")
    elseif fault == 2 then report(Status.WARNING, "esc_status") end
  elseif known.fault or known.faultBefore then
    complete = false
  end

  if level == Status.OK and not complete then return nil end
  return level, name
end

return Status
