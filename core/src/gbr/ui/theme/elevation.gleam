//// GBR: UI UIElevation tema.

import gleam/option.{None}

import gbr/ui/theme

pub fn flat(flat) {
  theme.ElevationFlat(flat)
}

pub fn inner(inner) {
  theme.ElevationInner(inner)
}

pub fn thin(thin) {
  theme.ElevationThin(thin)
}

pub fn low(low) {
  theme.ElevationLow(low)
}

pub fn medium(medium) {
  theme.ElevationMedium(medium)
}

pub fn high(high) {
  theme.ElevationHigh(high)
}
