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

pub fn save_to_effect(model, callback) {
  let Model(save:, ..) = model

  fn(data) {
    use dispatch <- effect.from

    save(data) |> callback |> dispatch
  }
}

pub fn load_to_effect(model, callback) {
  let Model(load:, ..) = model
  to_effect(load, callback)
}

pub fn delete_to_effect(model, callback) {
  let Model(delete:, ..) = model
  to_effect(delete, callback)
}

// --- Interno

fn to_effect(func, callback) {
  fn() {
    use dispatch <- effect.from

    func() |> callback |> dispatch
  }
}
