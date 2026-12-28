-- The light look, for full sun: the same meanings as in look_dark.lua, dark figures on a light ground.
return {
  name = "light",
  ground = lcd.RGB(239, 243, 247),
  text = lcd.RGB(8, 12, 16),
  muted = lcd.RGB(66, 85, 99),
  old = lcd.RGB(107, 117, 123),
  dim = lcd.RGB(198, 207, 214),
  dimOk = lcd.RGB(181, 211, 198),
  track = lcd.RGB(198, 207, 214),
  accent = lcd.RGB(24, 101, 173),
  line = { lcd.RGB(214, 227, 239), lcd.RGB(173, 203, 222), lcd.RGB(123, 170, 206) },
  rule = lcd.RGB(173, 199, 222),
  ok = lcd.RGB(8, 121, 57),
  warning = lcd.RGB(189, 85, 0),
  critical = lcd.RGB(198, 20, 24),
  badge = lcd.RGB(198, 20, 24),
  onBadge = lcd.RGB(255, 255, 255),
}
