-- Where everything stands on a screen of 480x272; the fields are those of size_800x480.lua.
return {
  w = 480, h = 272, small = SMLSIZE, ascent = 13, big = 34, little = 22, fade = 10, stroke = 6, gap = 3,
  strip = { base = 17, x = 12, gap = 12, arm = 186, right = 468, room = 314, tx = { 16, 9, 4 } }, buttons = { x = 4, y = 1, side = 24, gap = 4, reach = 38 },
  lines = {
    { { 122, 50 }, { 160, 50 }, { 173, 27 }, { 468, 27 } },
    { { 240, 50 }, { 316, 50 }, { 347, 104 }, { 468, 104 } },
    { { 206, 250 }, { 296, 250 }, { 317, 214 }, { 468, 214 } },
  },
  -- `inner`: how far the gaps reach into the ring; five places of the used capacity come close to it here.
  ring = { x = 82, y = 104, r = 60, inner = 1 },
  -- `above`: here the cells and the capacity find room only in the ring, before the flight.
  selector = { base = 163, pitch = 14, side = 13, tall = 18, above = 73, name = 90, room = 88 },
  used = { right = 107, y = 72, unit = 110, back = 3 }, fuel = { right = 110, y = 98, unit = 112 },
  left = { x = 62, y = 230, r = 38, needle = 30, text = 51, figures = { 0, 100 },
    label = 8, right = 86, digits = 242, unit = 90 },
  amp = { x = 138, y = 212, r = 36, needle = 20, ends = { 21, 240 }, right = 163, digits = 242, unit = 167, tag = { 167, 250 } },
  link = { x = 186, base = 42, blocks = 220, pitch = 8, wide = 6 },
  rpm = { right = 302, y = 58, unit = 306, tag = { 186, 56 } },
  rows = { x = 186, right = 302, unit = 306, to = 316, y = 102, step = 30, rule = 97 },
  time = { x = 360, right = 468, base = 42, y = 48 }, info = { x = 360, base = 98, one = true },
  arming = { x = 351, y = 44, font = MIDSIZE, reasons = 70 },
  image = { x = 326, y = 110, w = 142, h = 98 }, picture = "480",
  foot = { x = 330, right = 468, base = 230, step = 16 },
  message = { x = 186, y = 194, w = 116, h = 38 },
  mark = 8, press = { battery = { 12, 39, 140, 129 }, link = { 182, 22, 134, 33, 29 }, rows = { 182, 97, 136, 92 }, status = { 182, 193, 124, 42 } },
  flight = { w = 220, column = 38, bar = 5, gap = 2, drop = 4, first = 16, step = 28, line = 16, button = 444,
    lines = {
      { { 122, 27 }, { 158, 27 }, { 200, 27 }, { 468, 27 } },
      { { 12, 176 }, { 226, 176 }, { 241, 150 }, { 468, 150 } },
    },
    left = { x = 12, base = 42 }, right = { x = 248, base = 42 }, pairs = { x = 12, right = 212, base = 195 },
    time = { x = 256, right = 468, base = 168, y = 175 }, used = { right = 436, y = 230, unit = 440 } },
  -- The gaps that make the ring and the two dials ones of blocks, each a line in the colour of the ground: along the outside, 3 px
  -- off the stroke, and in at every gap (ring 15 degrees apart from 135 on, left 18 from 180 on, amp 27 from 135 on). They stand here
  -- as numbers, since working them out took a tenth of what the radio allows in a pass. Another place, radius or stroke needs new ones.
  cuts = {
    ring = { { 25, 137 }, { 34, 132 }, { 25, 137 }, { 20, 130 }, { 18, 121 }, { 28, 118 }, { 18, 121 }, { 16, 113 },
      { 16, 104 }, { 26, 104 }, { 16, 104 }, { 16, 95 }, { 18, 87 }, { 28, 90 }, { 18, 87 }, { 20, 78 }, { 25, 71 }, { 34, 76 },
      { 25, 71 }, { 29, 63 }, { 35, 57 }, { 42, 64 }, { 35, 57 }, { 41, 51 }, { 49, 47 }, { 54, 56 }, { 49, 47 }, { 56, 42 },
      { 65, 40 }, { 68, 50 }, { 65, 40 }, { 73, 38 }, { 82, 38 }, { 82, 48 }, { 82, 38 }, { 91, 38 }, { 99, 40 }, { 96, 50 },
      { 99, 40 }, { 108, 42 }, { 115, 47 }, { 110, 56 }, { 115, 47 }, { 123, 51 }, { 129, 57 }, { 122, 64 }, { 129, 57 },
      { 135, 63 }, { 139, 71 }, { 130, 76 }, { 139, 71 }, { 144, 78 }, { 146, 87 }, { 136, 90 }, { 146, 87 }, { 148, 95 },
      { 148, 104 }, { 138, 104 }, { 148, 104 }, { 148, 113 }, { 146, 121 }, { 136, 118 }, { 146, 121 }, { 144, 130 },
      { 139, 137 }, { 130, 132 }, { 139, 137 } },
    left = { { 20, 216 }, { 32, 220 }, { 20, 216 }, { 22, 210 }, { 26, 204 }, { 36, 211 }, { 26, 204 }, { 30, 198 },
      { 36, 194 }, { 43, 204 }, { 36, 194 }, { 42, 190 }, { 48, 188 }, { 52, 200 }, { 48, 188 } },
    amp = { { 98, 225 }, { 109, 221 }, { 98, 225 }, { 95, 215 }, { 97, 205 }, { 108, 207 }, { 97, 205 }, { 98, 196 },
      { 104, 187 }, { 114, 194 }, { 104, 187 }, { 110, 179 }, { 119, 175 }, { 124, 185 }, { 119, 175 }, { 128, 170 },
      { 138, 170 }, { 138, 182 }, { 138, 170 }, { 148, 170 }, { 157, 175 }, { 152, 185 }, { 157, 175 }, { 166, 179 },
      { 172, 187 }, { 162, 194 }, { 172, 187 }, { 178, 196 }, { 179, 205 }, { 168, 207 }, { 179, 205 }, { 181, 215 },
      { 178, 225 }, { 167, 221 }, { 178, 225 } },
  },
}
