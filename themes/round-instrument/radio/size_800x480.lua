-- Where everything stands on a screen of 800x480. `y` is the top of the line of text.
return {
  name = "800", w = 800, h = 480, margin = 28,
  -- The two buttons of the full screen: their side, the room between them, how far down they take a press.
  box = { size = 34, gap = 8, press = 54 }, corner = 12,
  head = { y = 7, font = STDSIZE, bold = BOLD, line = 27, gap = 31, place = 170, placeH = 48, txGap = 14, txY = 11 },
  ring = { x = 400, y = 214, radius = 156, thick = 26, picture = 372, rim = 181, corner = 86,
    tick = { 160, 172 }, tickText = 191, tickWidth = 3,
    labelY = 119, valueY = 147, noteY = 239, footY = 329, footUnitY = 332,
    unitY = 187, noteUnitY = 254, gap = 6 },
  side = { titleW = 178, w = 190, labelY = 145, valueY = 172, reasonY = 233, wordY = 178, noteY = 247, noteStep = 23, packW = 184 },
  landed = { air = 6, w = 187, y = 62, step = 58, figureY = 22, nowY = 3, dashY = 15, dash = 12, space = 6, timeY = 80, rightY = 178,
    lines = { y = { 390, 445 }, short = { 376, 404 } } },
  row = { ruleY = 368, labelY = 372, valueY = 389, unitY = 404, x = { 28, 226, 424, 622 }, w = 190, lead = 12 },
  foot = { ruleY = 434, y = 445 },
  page = { top = 48, ringX = 214, ringY = 262, colX = 440, colY = 58, step = 50, rowFont = STDSIZE, pairY = { 156, 366 }, pairR = 88, pairThick = 16,
    halfW = 350, reasons = 5, eventW = 350, eventGap = 6 },
  lower = 5, small = SMLSIZE, value = MIDSIZE, big = XLSIZE, hero = XXLSIZE, word = MIDSIZE,
}
