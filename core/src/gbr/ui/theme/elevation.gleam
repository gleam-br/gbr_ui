//// GBR: UI UIElevation tema.

import gleam/option.{type Option}

import gbr/ui/theme

/// Elevacao plana sem sombra.
pub fn flat(border: Option(theme.UISizeLayout)) -> theme.UIElevation {
  theme.ElevationFlat(border)
}

/// Elevacao interna.
pub fn inner(border: Option(theme.UISizeLayout)) -> theme.UIElevation {
  theme.ElevationInner(border)
}

/// Elevacao fina (`shadow-sm`).
pub fn thin(border: Option(theme.UISizeLayout)) -> theme.UIElevation {
  theme.ElevationThin(border)
}

/// Elevacao baixa (`shadow-md`).
pub fn low(border: Option(theme.UISizeLayout)) -> theme.UIElevation {
  theme.ElevationLow(border)
}

/// Elevacao media (`shadow-lg`).
pub fn medium(border: Option(theme.UISizeLayout)) -> theme.UIElevation {
  theme.ElevationMedium(border)
}

/// Elevacao alta (`shadow-xl`).
pub fn high(border: Option(theme.UISizeLayout)) -> theme.UIElevation {
  theme.ElevationHigh(border)
}
