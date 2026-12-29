-- Where everything stands on a screen of 480x320. The second row of small values has no room here.
return {
  name = "480", w = 480, h = 320, margin = 10,
  -- The two buttons of the full screen: their side, the room between them, how far down they take a press.
  box = { size = 24, gap = 6, press = 40 }, corner = 8,
  head = { y = 4, font = STDSIZE, bold = BOLD, line = 21, gap = 16, place = 100, placeH = 32, txGap = 8, txY = 7 },
  ring = { x = 240, y = 140, radius = 96, thick = 16, picture = 232, rim = 113, corner = 54,
    tick = { 98, 106 }, tickText = 119, tickWidth = 2,
    labelY = 76, valueY = 91, noteY = 153, footY = 208, footUnitY = 211,
    unitY = 122, noteUnitY = 163, gap = 4 },
  side = { titleW = 100, w = 120, labelY = 97, valueY = 113, reasonY = 144, wordY = 121, noteY = 152, noteStep = 18, packW = 108 },
  landed = { air = 4, w = 116, y = 34, step = 44, figureY = 16, nowY = 3, dashY = 11, dash = 7, space = 4, timeY = 49, rightY = 100,
    lines = { y = { 265, 290 }, short = { 265, 290 } } },
  row = { ruleY = 259, labelY = 263, valueY = 281, unitY = 291, x = { 10, 128, 246, 364 }, w = 114, lead = 6 },
  page = { top = 30, ringX = 126, ringY = 172, colX = 262, colY = 36, step = 34, rowFont = STDSIZE, pairY = { 102, 242 }, pairR = 56, pairThick = 11,
    halfW = 214, reasons = 4, eventW = 220, eventGap = 4 },
  lower = 4, small = SMLSIZE, value = MIDSIZE, big = DBLSIZE, hero = XXLSIZE, word = BOLD,
}
