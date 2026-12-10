//// GBR: UI Web Darkmode color scheme

import gleam/result

import lustre/effect

import gbr/ui/javascript

pub opaque type Model {
  Model(key: String, preference: Preference)
}

pub opaque type Preference {
  System
  Selected(ColourScheme)
}

pub opaque type ColourScheme {
  Light
  Dark
}

pub fn new() {
  Model(key: default_storage_key, preference: System)
}

pub fn preference(scheme) {
  Selected(scheme)
}

pub fn with_key(model, key) {
  Model(..model, key:)
}

pub fn scheme_from_bool(b) {
  case b {
    True -> Dark
    False -> Light
  }
}

pub fn preference_from_bool(preference) {
  preference |> scheme_from_bool |> Selected
}

pub fn preference_from_string(preference) {
  case preference {
    "light" -> Selected(Light)
    "dark" -> Selected(Dark)
    _ -> System
  }
}

fn preference_to_string(preference: Preference) -> String {
  case preference {
    System -> "light dark"
    Selected(Light) -> "light"
    Selected(Dark) -> "dark"
  }
}

pub fn save(model) -> Result(Model, String) {
  let Model(key:, preference:) = model
  use storage <- result.try(javascript.local_storage())
  use Nil <- result.try(javascript.storage_set_item(
    storage,
    key,
    preference_to_string(preference),
  ))

  model |> Ok
}

pub fn load(model) -> Result(Model, String) {
  let Model(key:, ..) = model
  use storage <- result.try(javascript.local_storage())
  use preference <- result.try(javascript.storage_get_item(storage, key))

  Model(..model, preference: preference |> preference_from_string) |> Ok()
}

pub fn on_load(
  model,
  on_load: fn(Result(Model, String)) -> message,
) -> effect.Effect(message) {
  use dispatch <- effect.from()

  model |> load |> on_load |> dispatch
}

pub fn on_media_prefers(on_system_change) {
  use dispatch <- effect.from()
  use dark <- javascript.darkmode_on_prefers_dark()

  dark |> scheme_from_bool |> on_system_change |> dispatch
}

// --- Internal

const default_storage_key = "gbruiw:color-scheme"
