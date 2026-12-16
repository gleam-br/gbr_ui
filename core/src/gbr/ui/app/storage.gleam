//// GBR: UI App Storage.

import lustre/effect

/// Porta (adapter) do armazenamento, e.g. `localStorage`.
pub type Model(data) {
  Model(
    save: fn(data) -> Result(Nil, String),
    load: fn() -> Result(data, String),
    delete: fn() -> Result(Nil, String),
  )
}

/// Criar novo armazenamento genérico.
pub fn new(load, save, delete) {
  Model(load, save, delete)
}

pub fn save_to_effect(model, on_success, on_error) {
  let Model(save:, ..) = model

  fn(data) {
    use dispatch <- effect.from

    case save(data) {
      Ok(res) -> res |> on_success |> dispatch
      Error(err) -> err |> on_error |> dispatch
    }
  }
}

pub fn load_to_effect(model, on_success, on_error) {
  let Model(load:, ..) = model
  to_effect(load, on_success, on_error)
}

pub fn delete_to_effect(model, on_success, on_error) {
  let Model(delete:, ..) = model
  to_effect(delete, on_success, on_error)
}

// --- Interno

fn to_effect(func, on_success, on_error) {
  fn() {
    use dispatch <- effect.from

    case func() {
      Ok(res) -> res |> on_success |> dispatch
      Error(err) -> err |> on_error |> dispatch
    }
  }
}
