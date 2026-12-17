//// GBR: UI App Framework.

import gbr/ui/app/context
import gbr/ui/app/router
import gbr/ui/app/storage

/// Modelo de dados de um app.
pub opaque type Model(layout, content, security) {
  Model(
    router: router.Model(layout, content),
    storage: storage.Model(context.Model(security)),
  )
}

/// Cria nova app.
pub fn new(storage, router) {
  Model(storage:, router:)
}

/// Usando o contexto a partir da carga no armazenamento local.
pub fn use_context(model, callback) {
  let Model(storage:, ..) = model
  storage.load_to_effect(storage, callback)
}

/// Salva o contexto no armazenamento local.
pub fn save_context(model, callback) {
  let Model(storage:, ..) = model
  storage.save_to_effect(storage, callback)
}

/// Usando a rota atual atribuída a app.
pub fn use_router(model, callback) {
  let Model(router:, ..) = model
  callback(router)
}
