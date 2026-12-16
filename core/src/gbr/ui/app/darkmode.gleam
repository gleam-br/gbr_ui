//// GBR: UI App Darkmode.

/// Dados sobre o modo dark/light mode
pub opaque type Model {
  Model(preference: Preference)
}

/// Preferencias
pub opaque type Preference {
  System
  Selected(ColourScheme)
}

/// Esquema de cores
pub opaque type ColourScheme {
  Light
  Dark
}

/// Criar novo.
pub fn new() {
  Model(preference: System)
}

///
pub fn with_preference(scheme) {
  Selected(scheme)
}

///
pub fn preference_from_is_dark(preference) {
  preference |> color_from_is_dark |> with_preference
}

// --- Interno

fn color_from_is_dark(is_dark) {
  case is_dark {
    True -> Dark
    False -> Light
  }
}
