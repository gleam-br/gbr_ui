//// GBR: UI App Darkmode (estado puro TEA para Light/Dark/System).

/// Dados sobre o modo dark/light mode.
pub opaque type Model {
  Model(preference: Preference)
}

/// Preferencias de esquema de cores.
pub opaque type Preference {
  System
  Selected(ColourScheme)
}

/// Esquema de cores explicito.
pub opaque type ColourScheme {
  Light
  Dark
}

/// Cria modelo inicial seguindo a preferencia do sistema.
pub fn new() -> Model {
  Model(preference: System)
}

/// Cria modelo explicito a partir de booleano `is_dark`.
pub fn from_bool(dark_enabled: Bool) -> Model {
  Model(preference: preference_from_is_dark(dark_enabled))
}

/// Construtor publico para esquema claro.
pub fn light() -> ColourScheme {
  Light
}

/// Construtor publico para esquema escuro.
pub fn dark() -> ColourScheme {
  Dark
}

/// Construtor publico para seguir o sistema operacional.
pub fn system() -> Preference {
  System
}

/// Envolve um esquema explicito como `Preference`.
pub fn with_preference(scheme: ColourScheme) -> Preference {
  Selected(scheme)
}

/// Converte booleano em `Preference` selecionada.
pub fn preference_from_is_dark(dark_enabled: Bool) -> Preference {
  dark_enabled |> color_from_is_dark |> with_preference
}

/// Retorna a preferencia atual do modelo.
pub fn preference(model: Model) -> Preference {
  model.preference
}

/// Atualiza a preferencia do modelo.
pub fn set_preference(_model: Model, pref: Preference) -> Model {
  Model(preference: pref)
}

/// Atualiza diretamente para um esquema explicito (`Light` ou `Dark`).
pub fn set_scheme(_model: Model, scheme: ColourScheme) -> Model {
  Model(preference: Selected(scheme))
}

/// Resolve se o modo escuro esta ativo considerando a preferencia do sistema.
pub fn is_dark(model: Model, system_dark: Bool) -> Bool {
  case model.preference {
    System -> system_dark
    Selected(Dark) -> True
    Selected(Light) -> False
  }
}

/// Alterna entre `Light` e `Dark` tomando o estado efetivo atual como base.
pub fn toggle(model: Model, system_dark: Bool) -> Model {
  case is_dark(model, system_dark) {
    True -> set_scheme(model, Light)
    False -> set_scheme(model, Dark)
  }
}

/// Serializa a preferencia para persistencia (`"light"`, `"dark"` ou
/// `"system"`).
pub fn to_string(pref: Preference) -> String {
  case pref {
    System -> "system"
    Selected(Light) -> "light"
    Selected(Dark) -> "dark"
  }
}

/// Decodifica string persistida para `Preference`.
pub fn from_string(raw: String) -> Preference {
  case raw {
    "light" -> Selected(Light)
    "dark" -> Selected(Dark)
    "true" -> Selected(Dark)
    "false" -> Selected(Light)
    _ -> System
  }
}

// --- Interno

fn color_from_is_dark(dark_enabled: Bool) -> ColourScheme {
  case dark_enabled {
    True -> Dark
    False -> Light
  }
}
