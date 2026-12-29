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
  message = { x = 191, y = 234, w = 116, h = 38 },
  mark = 9, press = { battery = { 9, 47, 155, 156 }, link = { 182, 24, 134, 46, 33 }, rows = { 182, 128, 136, 99 }, status = { 188, 231, 120, 44 } },
  -- The page with the figures of the last flight (`flight.lua`): `button` opens it and closes it again.
  flight = { w = 220, column = 38, bar = 6, gap = 2, drop = 5, first = 18, step = 32, line = 18, button = 443,
    lines = {
      { { 122, 30 }, { 158, 30 }, { 200, 30 }, { 468, 30 } },
      { { 12, 202 }, { 226, 202 }, { 243, 173 }, { 468, 173 } },
    },
    left = { x = 12, base = 46 }, right = { x = 248, base = 46 }, pairs = { x = 12, right = 212, base = 224 },
    time = { x = 256, right = 468, base = 192, y = 200 }, used = { right = 436, y = 266, unit = 440 } },
  -- The gaps that make the ring and the two dials ones of blocks, each a line in the colour of the ground: along the outside, 3 px
  -- off the stroke, and in at every gap (ring 15 degrees apart from 135 on, left 18 from 180 on, amp 27 from 135 on). They stand here
  -- as numbers, since working them out took a tenth of what the radio allows in a pass. Another place, radius or stroke needs new ones.
  cuts = {
    ring = { { 22, 159 }, { 32, 153 }, { 22, 159 }, { 17, 151 }, { 15, 141 }, { 26, 138 }, { 15, 141 }, { 12, 132 },
      { 12, 122 }, { 24, 122 }, { 12, 122 }, { 12, 112 }, { 15, 103 }, { 26, 106 }, { 15, 103 }, { 17, 93 }, { 22, 85 },
      { 32, 91 }, { 22, 85 }, { 26, 76 }, { 34, 70 }, { 42, 78 }, { 34, 70 }, { 40, 62 }, { 49, 58 }, { 55, 68 }, { 49, 58 },
      { 57, 53 }, { 67, 51 }, { 70, 62 }, { 67, 51 }, { 76, 48 }, { 86, 48 }, { 86, 60 }, { 86, 48 }, { 96, 48 }, { 105, 51 },
      { 102, 62 }, { 105, 51 }, { 115, 53 }, { 123, 58 }, { 117, 68 }, { 123, 58 }, { 132, 62 }, { 138, 70 }, { 130, 78 },
      { 138, 70 }, { 146, 76 }, { 150, 85 }, { 140, 91 }, { 150, 85 }, { 155, 93 }, { 157, 103 }, { 146, 106 }, { 157, 103 },
      { 160, 112 }, { 160, 122 }, { 148, 122 }, { 160, 122 }, { 160, 132 }, { 157, 141 }, { 146, 138 }, { 157, 141 },
      { 155, 151 }, { 150, 159 }, { 140, 153 }, { 150, 159 } },
    left = { { 19, 258 }, { 30, 262 }, { 19, 258 }, { 21, 250 }, { 26, 243 }, { 36, 250 }, { 26, 243 }, { 31, 237 },
      { 37, 232 }, { 44, 242 }, { 37, 232 }, { 44, 227 }, { 52, 225 }, { 56, 236 }, { 52, 225 } },
    amp = { { 96, 265 }, { 108, 261 }, { 96, 265 }, { 93, 254 }, { 95, 242 }, { 106, 244 }, { 95, 242 }, { 97, 231 },
      { 103, 222 }, { 113, 229 }, { 103, 222 }, { 110, 213 }, { 120, 207 }, { 126, 218 }, { 120, 207 }, { 131, 202 },
      { 142, 202 }, { 142, 214 }, { 142, 202 }, { 153, 202 }, { 164, 207 }, { 158, 218 }, { 164, 207 }, { 174, 213 },
      { 181, 222 }, { 171, 229 }, { 181, 222 }, { 187, 231 }, { 189, 242 }, { 178, 244 }, { 189, 242 }, { 191, 254 },
      { 188, 265 }, { 176, 261 }, { 188, 265 } },
  },
}
