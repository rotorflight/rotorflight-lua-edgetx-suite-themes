-- Where everything stands on a screen of 480x272. The second row of small values has no room here.
return {
  name = "272", w = 480, h = 272, margin = 10,
  -- The two buttons of the full screen: their side, the room between them, how far down they take a press.
  box = { size = 22, gap = 6, press = 40 }, corner = 8,
  head = { y = 1, font = STDSIZE, bold = BOLD, line = 21, gap = 16, place = 100, placeH = 26, txGap = 8, txY = 4 },
  ring = { x = 240, y = 118, radius = 82, thick = 14, picture = 200, rim = 97, corner = 46,
    tick = { 84, 91 }, tickText = 103, tickWidth = 2,
    labelY = 62, valueY = 80, noteY = 125, footY = 173, footUnitY = 176,
    unitY = 97, noteUnitY = 135, gap = 4 },
  side = { titleW = 110, w = 126, labelY = 77, valueY = 93, reasonY = 124, wordY = 101, noteY = 132, noteStep = 17, packW = 124 },
  landed = { air = 4, w = 116, y = 27, step = 37, figureY = 15, nowY = 3, dashY = 11, dash = 7, space = 4, timeY = 41, rightY = 84,
    lines = { y = { 222, 244 }, short = { 222, 244 } } },
  row = { ruleY = 217, labelY = 220, valueY = 237, unitY = 247, x = { 10, 128, 246, 364 }, w = 114, lead = 6 },
  page = { top = 26, ringX = 110, ringY = 148, colX = 236, colY = 30, step = 29, rowFont = STDSIZE, pairY = { 88, 208 }, pairR = 48, pairThick = 10,
    halfW = 214, reasons = 4, eventW = 220, eventGap = 3 },
  lower = 4, small = SMLSIZE, value = MIDSIZE, big = DBLSIZE, hero = XLSIZE, word = BOLD,
}
