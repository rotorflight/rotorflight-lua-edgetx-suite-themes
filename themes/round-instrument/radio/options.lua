-- The theme's options with their standard values: the design as it stands, so nobody has to open the
-- settings. `look` "suite" is the colour scheme of the suite; the two marks on the ring are in per cent
-- of the battery; `row` are the four values under the ring, `small` the four under those.
return {
  look = "suite", fuel_low = 25, fuel_crit = 10,
  row1 = "voltage", row2 = "current", row3 = "esc_temp", row4 = "link",
  small1 = "bec_voltage", small2 = "throttle", small3 = "rssi", small4 = "tx_power",
}
