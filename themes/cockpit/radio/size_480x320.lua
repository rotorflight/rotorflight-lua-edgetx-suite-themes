-- Where everything stands on a screen of 480x320; the fields are those of size_800x480.lua.
return {
  w = 480, h = 320, small = SMLSIZE, ascent = 13, big = 40, little = 24, fade = 10, stroke = 6, gap = 3,
  strip = { base = 18, x = 12, gap = 12, arm = 186, right = 468, room = 314, tx = { 16, 9, 4 } }, buttons = { x = 4, y = 2, side = 25, gap = 4, reach = 44 },
  lines = {
    { { 122, 56 }, { 158, 56 }, { 173, 30 }, { 468, 30 } },
    { { 240, 62 }, { 310, 62 }, { 345, 122 }, { 468, 122 } },
    { { 206, 292 }, { 296, 292 }, { 317, 256 }, { 468, 256 } },
  },
  ring = { x = 86, y = 122, r = 68 },
  selector = { base = 180, pitch = 14, side = 13, tall = 18, spec = 196, name = 104, room = 100 },
  used = { right = 117, y = 84, unit = 120, back = 2 }, fuel = { right = 119, y = 113, unit = 122 },
  left = { x = 68, y = 274, r = 46, needle = 36, text = 60, figures = { 0, 50, 100 },
    label = 8, right = 90, digits = 286, unit = 94 },
  amp = { x = 142, y = 250, r = 42, needle = 24, ends = { 23, 280 }, right = 167, digits = 286, unit = 171, tag = { 171, 294 } },
  link = { x = 186, base = 48, blocks = 220, pitch = 8, wide = 6 },
  rpm = { right = 302, y = 74, unit = 306, tag = { 186, 68 } },
  rows = { x = 186, right = 302, unit = 306, to = 316, y = 132, step = 33, rule = 128 },
  time = { x = 339, right = 468, base = 48, y = 54 }, info = { x = 350, base = 114, one = true },
  arming = { x = 350, y = 52, font = MIDSIZE, reasons = 82 },
  image = { x = 326, y = 130, w = 142, h = 118 }, picture = "480",
  foot = { x = 330, right = 468, base = 274, step = 18 },
  message = { x = 186, y = 234, w = 116, h = 38 },
  mark = 9, press = { battery = { 9, 47, 155, 156 }, link = { 182, 24, 134, 46, 33 }, rows = { 182, 128, 136, 99 }, status = { 182, 231, 124, 44 } },
  -- The page with the figures of the last flight (`flight.lua`): `button` opens it and closes it again.
  flight = { w = 220, column = 38, bar = 6, gap = 2, drop = 5, first = 18, step = 32, line = 18, button = 443,
    lines = {
      { { 122, 30 }, { 158, 30 }, { 200, 30 }, { 468, 30 } },
      { { 12, 202 }, { 226, 202 }, { 243, 173 }, { 468, 173 } },
    },
    left = { x = 12, base = 46 }, right = { x = 248, base = 46 }, pairs = { x = 12, right = 212, base = 224 },
    time = { x = 256, right = 468, base = 192, y = 200 }, used = { right = 436, y = 266, unit = 440 } },
}
