-- Where everything stands on a screen of 800x480. `base` is the line a text stands on, `y` the top of a
-- number, `right` its right edge; a unit stands at `unit` on the same line as its digits, the word MIN or MAX
-- after the flight at `tag`.
return {
  w = 800, h = 480, small = SMLSIZE, ascent = 18, big = 60, little = 34, fade = 16, stroke = 8, gap = 4,
  strip = { base = 30, x = 24, gap = 24, arm = 318, right = 776, room = 525, tx = { 22, 12, 5 } }, buttons = { x = 8, y = 5, side = 38, gap = 6, reach = 56 },
  lines = {
    { { 216, 92 }, { 262, 92 }, { 287, 48 }, { 776, 48 } },
    { { 400, 92 }, { 510, 92 }, { 565, 188 }, { 776, 188 } },
    { { 336, 436 }, { 494, 436 }, { 524, 384 }, { 776, 384 } },
  },
  -- The dials as pictures, x, y, width, height: `<name>-800x480-<look>.png`, exactly this large and without an alpha channel.
  dials = { ring = { 19, 69, 254, 231 }, left = { 33, 329, 97, 97 }, amp = { 158, 300, 160, 139 } },
  ring = { x = 146, y = 196, r = 110 },
  -- The battery profiles in the opening of the ring: their line, the distance from one to the next, the box of the one in use, the
  -- line of the cells and the capacity, and the pack's name with its room.
  selector = { base = 278, pitch = 22, side = 20, tall = 24, spec = 299, name = 166, room = 160 },
  used = { right = 194, y = 138, unit = 200 }, fuel = { right = 194, y = 194, unit = 200 },
  left = { x = 118, y = 414, r = 76, needle = 62, text = 96, figures = { 0, 20, 40, 60, 80, 100 },
    label = 24, right = 138, digits = 430, unit = 144 },
  amp = { x = 238, y = 380, r = 70, needle = 25, text = 46, figures = { [150] = { 0, 30, 60, 90, 120, 150 }, [300] = { 0, 60, 120, 180, 240, 300 } }, right = 274, digits = 430, unit = 280, tag = { 280, 447 } },
  link = { x = 318, base = 76, blocks = 370, pitch = 14, wide = 10 },
  rpm = { right = 492, y = 116, unit = 498, tag = { 318, 108 } },
  rows = { x = 318, right = 492, unit = 498, to = 510, y = 203, step = 48, rule = 196 },
  time = { x = 584, right = 776, base = 76, y = 86 }, info = { x = 584, base = 172 },
  arming = { x = 584, y = 82, font = MIDSIZE, reasons = 124 },
  image = { x = 532, y = 216, w = 244, h = 140 }, picture = "800",
  foot = { x = 548, right = 776, base = 416, step = 24 },
  message = { x = 318, y = 362, w = 176, h = 50 },
  -- What one can press in full screen: x, y, width, height, and where its mark begins if not at the top.
  mark = 14, press = { battery = { 19, 69, 254, 235 }, link = { 312, 38, 202, 52, 52 }, rows = { 312, 195, 202, 146 }, status = { 318, 358, 180, 58 },
    bands = { 312, 96, 232, 176 }, after = { 318, 384, 180, 46 } },
  -- After the flight: the bands of `flight.lua` beside the instruments, in place of the headspeed, the rows
  -- and the picture. `w` is the width of a band, `column` of a figure, `drop` from the line to the blocks.
  flight = { w = 220, column = 50, bar = 7, gap = 3, drop = 7, first = 22, step = 38, line = 24, one = true,
    lines = {
      { { 216, 92 }, { 262, 92 }, { 287, 48 }, { 776, 48 } },
      { { 400, 92 }, { 540, 92 }, { 595, 188 }, { 776, 188 } },
      { { 336, 436 }, { 494, 436 }, { 524, 384 }, { 776, 384 } },
    },
    left = { x = 318, base = 112 }, right = { x = 556, base = 212 }, info = 598, pairs = { x = 318, right = 535, base = 300, rule = 279 },
    message = { x = 318, y = 388, w = 176, h = 38 } },
  -- The gaps that make the lit part of the ring one of blocks, a line in the colour of the ground: along the outside, 3 px off the
  -- stroke, and in at every gap, 15 degrees apart from 135 on. They stand here as numbers, since working them out took a tenth of
  -- what the radio allows in a pass. Another place, radius or stroke needs new ones, and new pictures.
  cuts = {
    ring = { { 45, 255 }, { 57, 248 }, { 45, 255 }, { 37, 241 }, { 33, 226 }, { 47, 223 }, { 33, 226 }, { 29, 211 },
      { 29, 196 }, { 43, 196 }, { 29, 196 }, { 29, 181 }, { 33, 166 }, { 47, 169 }, { 33, 166 }, { 37, 151 }, { 45, 138 },
      { 57, 145 }, { 45, 138 }, { 52, 124 }, { 63, 113 }, { 73, 123 }, { 63, 113 }, { 74, 102 }, { 87, 95 }, { 94, 107 },
      { 87, 95 }, { 101, 87 }, { 116, 83 }, { 119, 97 }, { 116, 83 }, { 131, 79 }, { 146, 79 }, { 146, 93 }, { 146, 79 },
      { 161, 79 }, { 176, 83 }, { 173, 97 }, { 176, 83 }, { 191, 87 }, { 205, 95 }, { 198, 107 }, { 205, 95 }, { 218, 102 },
      { 229, 113 }, { 219, 123 }, { 229, 113 }, { 240, 124 }, { 247, 137 }, { 235, 144 }, { 247, 137 }, { 255, 151 },
      { 259, 166 }, { 245, 169 }, { 259, 166 }, { 263, 181 }, { 263, 196 }, { 249, 196 }, { 263, 196 }, { 263, 211 },
      { 259, 226 }, { 245, 223 }, { 259, 226 }, { 255, 241 }, { 247, 255 }, { 235, 248 }, { 247, 255 } },
  },
}
