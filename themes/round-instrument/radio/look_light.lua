-- The light look, for full sun: nearly black figures on a light ground, and an accent dark enough to
-- be read there.
return {
  name = "light",
  ground = lcd.RGB(239, 243, 247),
  text = lcd.RGB(8, 12, 16),
  muted = lcd.RGB(66, 77, 90),
  old = lcd.RGB(107, 117, 123),
  rule = lcd.RGB(173, 182, 189),
  track = lcd.RGB(198, 207, 214),
  corner = lcd.RGB(132, 146, 156),
  accent = lcd.RGB(0, 93, 173),
  ok = lcd.RGB(16, 105, 58),
  warning = lcd.RGB(173, 77, 0),
  critical = lcd.RGB(198, 20, 24),
  badge = lcd.RGB(198, 20, 24),
  onBadge = lcd.RGB(255, 255, 255),
}
