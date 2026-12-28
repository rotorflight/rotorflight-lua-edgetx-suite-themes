-- The dark look. One meaning for each colour: `text` a value, `muted` a name or a unit, `dim` what is
-- not lit, `accent` lines and needles, `ok` good and the flight time; the others are warnings. The ground
-- is plain and a colour the screen shows exactly, so that the cuts of the digits cannot be seen.
return {
  name = "dark",
  ground = lcd.RGB(8, 12, 16),
  text = lcd.RGB(247, 247, 255),
  muted = lcd.RGB(156, 178, 189),
  old = lcd.RGB(132, 142, 148),
  dim = lcd.RGB(49, 65, 74),
  dimOk = lcd.RGB(24, 73, 49),
  track = lcd.RGB(49, 65, 74),
  accent = lcd.RGB(107, 186, 255),
  line = { lcd.RGB(24, 40, 57), lcd.RGB(41, 77, 107), lcd.RGB(74, 130, 181) },
  rule = lcd.RGB(41, 73, 99),
  ok = lcd.RGB(57, 223, 132),
  warning = lcd.RGB(255, 178, 41),
  critical = lcd.RGB(255, 65, 66),
  badge = lcd.RGB(214, 28, 33),
  onBadge = lcd.RGB(255, 255, 255),
}
