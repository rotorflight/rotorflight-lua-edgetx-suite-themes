-- The dark look: light figures on a nearly black ground. The ground is a colour the screen shows
-- exactly, so that the picture of the ring meets it without an edge.
return {
  name = "dark",
  ground = lcd.RGB(8, 12, 16),
  text = lcd.RGB(247, 251, 255),
  muted = lcd.RGB(173, 182, 189),
  old = lcd.RGB(132, 142, 148),
  rule = lcd.RGB(41, 56, 74),
  track = lcd.RGB(41, 52, 66),
  corner = lcd.RGB(90, 105, 123),
  accent = lcd.RGB(107, 186, 255),
  ok = lcd.RGB(57, 223, 132),
  warning = lcd.RGB(255, 178, 41),
  critical = lcd.RGB(255, 65, 66),
  badge = lcd.RGB(214, 28, 33),
  onBadge = lcd.RGB(255, 255, 255),
}
