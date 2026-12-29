-- The theme's options with their standard values: the design as it stands, so nobody has to open the
-- settings. `look` "suite" is the colour scheme of the suite; `scale` is the end of the current's dial in ampere, 150
-- or 300; `marks` says whether the places one can press in full screen are marked; `row` are the three values with digits,
-- `info` the two under the flight time, `line` the three at the lower right, `top` the one at the top right.
return {
  look = "suite", scale = 300, marks = "on",
  row1 = "voltage", row2 = "cell_voltage", row3 = "bec_voltage",
  info1 = "esc_temp", info2 = "max_current",
  line1 = "model", line2 = "flights", line3 = "total", top = "rssi",
}
