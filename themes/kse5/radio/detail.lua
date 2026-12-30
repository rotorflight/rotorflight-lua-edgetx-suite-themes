-- The colours of the suite's pages in detail: battery, link, status and telemetry in the look of the theme.
local suite = ...

return function(state)
  local look = suite.load("looks.lua")(state)
  return { colors = { page = look.page, text = look.text, label = look.title, line = look.title, track = look.track, mark = look.title,
    ok = look.okText, warning = look.warning, error = look.errorText } }
end
